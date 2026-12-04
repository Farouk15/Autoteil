import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/motion/app_motion.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/location/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/models/demo_business.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import 'center_detail_screen.dart';
import 'osm_tiles.dart';

/// Opens the map from the Centers list ("Map view").
void openCentersMap(BuildContext context) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const CentersMapScreen()));
}

/// OpenStreetMap view of the demo service centers plus the user's own
/// position when location is available. No routing, directions or
/// distances (DEMO_SCOPE.md §4.4); centers use fictional coordinates.
class CentersMapScreen extends StatefulWidget {
  const CentersMapScreen({super.key});

  /// Central Cairo; used only if no center has a position.
  static const fallbackCenter = LatLng(30.0444, 31.2357);

  @override
  State<CentersMapScreen> createState() => _CentersMapScreenState();
}

class _CentersMapScreenState extends State<CentersMapScreen> {
  static const _minZoom = 5.0;
  static const _maxZoom = 18.0;
  static const _focusZoom = 14.0;
  // Extra room on the end side keeps pins clear of the zoom controls
  // (which sit on the left in RTL) and at the top for the location notice.
  static const _fitPadding = EdgeInsetsDirectional.fromSTEB(48, 132, 96, 72);

  final _controller = MapController();

  /// Created on first use and kept for the screen's lifetime (TileLayer
  /// disposes it). Never created when tiles are off (widget tests).
  TileProvider? _tileProvider;
  Future<LocationResult>? _request;
  LocationResult? _location;
  String? _selectedId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The session memo asks the OS at most once per app run.
    _request ??= MapEnvironment.of(context).location.result
      ..then((result) {
        if (mounted) setState(() => _location = result);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static LatLng _latLng(GeoPoint p) => LatLng(p.latitude, p.longitude);

  CameraFit? _fitAll(List<DemoBusiness> centers, TextDirection direction) =>
      centers.isEmpty
      ? null
      : CameraFit.coordinates(
          coordinates: [for (final c in centers) _latLng(c.location!)],
          padding: _fitPadding.resolve(direction),
          maxZoom: 13,
        );

  void _zoomBy(double delta) {
    final camera = _controller.camera;
    _controller.move(
      camera.center,
      (camera.zoom + delta).clamp(_minZoom, _maxZoom),
    );
  }

  void _select(DemoBusiness center) {
    setState(() => _selectedId = center.id);
    final zoom = _controller.camera.zoom;
    _controller.move(_latLng(center.location!), zoom < 12 ? 12 : zoom);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AutoTeilColors.of(context);
    final env = MapEnvironment.of(context);
    final data = DemoScope.of(context).data;
    final centers = data
        .businesses(type: BusinessType.serviceCenter)
        .where((c) => c.location != null)
        .toList();
    final selected = centers.where((c) => c.id == _selectedId).firstOrNull;
    final user = _location?.position;
    final fitAll = _fitAll(centers, Directionality.of(context));
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mapTitle),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.view_list_outlined),
            label: Text(l10n.mapListView),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: CentersMapScreen.fallbackCenter,
              initialZoom: 10,
              initialCameraFit: fitAll,
              minZoom: _minZoom,
              maxZoom: _maxZoom,
              backgroundColor: colors.surfaceNested,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onTap: (_, _) => setState(() => _selectedId = null),
            ),
            children: [
              if (env.networkTiles)
                TileLayer(
                  urlTemplate: OsmTiles.urlTemplate,
                  userAgentPackageName: OsmTiles.userAgentPackageName,
                  maxNativeZoom: OsmTiles.maxNativeZoom,
                  tileProvider: _tileProvider ??= OsmTiles.createProvider(),
                  tileBuilder: dark ? darkModeTileBuilder : null,
                ),
              MarkerLayer(
                markers: [
                  if (user != null)
                    Marker(
                      point: _latLng(user),
                      width: 44,
                      height: 44,
                      child: _UserMarker(
                        key: const ValueKey('map-user-marker'),
                        label: l10n.mapYourLocation,
                      ),
                    ),
                  // Selected last so it draws on top.
                  for (final c in [
                    ...centers.where((c) => c.id != _selectedId),
                    ?selected,
                  ])
                    Marker(
                      point: _latLng(c.location!),
                      width: 48,
                      height: 48,
                      child: _CenterMarker(
                        key: ValueKey('map-marker-${c.id}'),
                        label: l10n.mapCenterMarker(c.name, c.area.of(context)),
                        selected: c.id == _selectedId,
                        onTap: () => _select(c),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (env.networkTiles)
            PositionedDirectional(
              start: AppSpacing.sm,
              bottom: AppSpacing.xs,
              child: _Attribution(text: l10n.mapAttribution),
            ),
          // Overlays share one column so they never cover each other, even
          // with large text. Empty space passes touches through to the map.
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xxl, // keeps the attribution visible
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _LocationNotice(location: _location),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: SingleChildScrollView(
                      child: _MapControls(
                        onZoomIn: () => _zoomBy(1),
                        onZoomOut: () => _zoomBy(-1),
                        onShowAll: fitAll == null
                            ? null
                            : () {
                                // Overview: close the card so no pin hides.
                                setState(() => _selectedId = null);
                                _controller.fitCamera(fitAll);
                              },
                        onMyLocation: user == null
                            ? null
                            : () => _controller.move(_latLng(user), _focusZoom),
                      ),
                    ),
                  ),
                ),
                if (selected != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _CenterInfoCard(
                    center: selected,
                    onClose: () => setState(() => _selectedId = null),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationNotice extends StatelessWidget {
  const _LocationNotice({required this.location});

  /// Null while the location is still being requested.
  final LocationResult? location;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final status = location?.status;
    final Widget line = switch (status) {
      null => Row(
        children: [
          const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(l10n.mapLocating, style: text.bodySmall)),
        ],
      ),
      LocationStatus.available => InlineNotice(
        message: l10n.mapLocationShown,
        tone: StatusTone.info,
      ),
      LocationStatus.denied => InlineNotice(message: l10n.mapLocationDenied),
      LocationStatus.unavailable => InlineNotice(
        message: l10n.mapLocationUnavailable,
      ),
    };
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // "Locating…" gives way to the result with a cross-fade.
              AnimatedSize(
                duration: AppMotion.of(context, AppMotion.short),
                curve: AppMotion.ease,
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.short),
                  child: KeyedSubtree(key: ValueKey(status), child: line),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              InlineNotice(
                message: l10n.mapDemoLocationsNote,
                tone: StatusTone.neutral,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapControls extends StatelessWidget {
  const _MapControls({
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onShowAll,
    required this.onMyLocation,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback? onShowAll;

  /// Null hides the button (no position to go to).
  final VoidCallback? onMyLocation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.mapZoomIn,
            onPressed: onZoomIn,
            icon: const Icon(Icons.add),
          ),
          IconButton(
            tooltip: l10n.mapZoomOut,
            onPressed: onZoomOut,
            icon: const Icon(Icons.remove),
          ),
          if (onShowAll != null)
            IconButton(
              tooltip: l10n.mapShowAllCenters,
              onPressed: onShowAll,
              icon: const Icon(Icons.zoom_out_map),
            ),
          if (onMyLocation != null)
            IconButton(
              tooltip: l10n.mapGoToMyLocation,
              onPressed: onMyLocation,
              icon: const Icon(Icons.my_location),
            ),
        ],
      ),
    );
  }
}

/// A service center pin: neutral when idle, brand red when selected.
/// The 48dp marker box is the touch target; the dot inside stays small.
class _CenterMarker extends StatelessWidget {
  const _CenterMarker({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    final size = selected ? 40.0 : 32.0;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? colors.accent : colors.emphasis,
              border: Border.all(color: colors.surface, width: 2),
              boxShadow: [
                BoxShadow(
                  color: colors.glassShadow,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.car_repair,
              size: selected ? 22 : 18,
              color: selected ? colors.onAccent : colors.surface,
            ),
          ),
        ),
      ),
    );
  }
}

/// The user's position: a blue dot with a soft halo, distinct from pins.
class _UserMarker extends StatelessWidget {
  const _UserMarker({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.info.withValues(alpha: 0.18),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.info,
            border: Border.all(color: Colors.white, width: 3),
          ),
        ),
      ),
    );
  }
}

class _CenterInfoCard extends StatelessWidget {
  const _CenterInfoCard({required this.center, required this.onClose});

  final DemoBusiness center;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return GlassCard(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    center.name,
                    style: text.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: l10n.mapCloseCard,
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      StatusBadge(
                        label: center.area.of(context),
                        icon: Icons.place_outlined,
                      ),
                      StatusBadge(
                        label: l10n.demoRating(
                          center.rating.toStringAsFixed(1),
                        ),
                        tone: StatusTone.info,
                        icon: Icons.star_outline,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    center.specialties.map((s) => s.of(context)).join(' · '),
                    style: text.bodyMedium,
                  ),
                  Text(
                    center.supportedMakes.join(' · '),
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CenterDetailScreen(businessId: center.id),
                      ),
                    ),
                    icon: const Icon(Icons.storefront_outlined),
                    label: Text(l10n.mapViewCenterDetails),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// OpenStreetMap's required attribution, always visible over the tiles.
class _Attribution extends StatelessWidget {
  const _Attribution({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(text, style: Theme.of(context).textTheme.labelSmall),
      ),
    );
  }
}
