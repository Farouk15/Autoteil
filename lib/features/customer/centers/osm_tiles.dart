import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';

/// OpenStreetMap standard tiles (https://operations.osmfoundation.org/policies/tiles/):
/// single host (no a/b/c subdomains), identifying user agent on native,
/// tiles cached on the device, attribution shown on the map.
abstract final class OsmTiles {
  static const urlTemplate = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Identifies the app to the tile server (sent on native platforms; the
  /// browser sets its own user agent on the web).
  static const userAgentPackageName = 'app.autoteil.demo';

  /// OSM serves zoom levels 0–19.
  static const maxNativeZoom = 19;

  /// One provider per map screen: reused across rebuilds so in-flight
  /// requests and the HTTP client are not thrown away.
  static TileProvider createProvider() => NetworkTileProvider(
    cachingProvider: GuardedTileCache(
      BuiltInMapCachingProvider.getOrCreateInstance(),
    ),
  );
}

/// Wraps flutter_map's built-in tile cache so a cache that cannot start
/// never blocks the map.
///
/// On native platforms the built-in cache waits for the app cache folder
/// (`path_provider`) before answering any lookup. If that folder never
/// becomes available, every tile lookup waits forever and the map stays
/// blank. Here a slow or failing lookup counts as a cache miss, so the tile
/// is fetched from the network instead; writes are best-effort.
@visibleForTesting
class GuardedTileCache implements MapCachingProvider {
  GuardedTileCache(
    this._inner, {
    this.readTimeout = const Duration(seconds: 2),
  });

  final MapCachingProvider _inner;
  final Duration readTimeout;

  /// Set after the first failed or timed-out lookup: stop asking a cache
  /// that is not working.
  bool _broken = false;

  @override
  bool get isSupported => !_broken && _inner.isSupported;

  @override
  Future<CachedMapTile?> getTile(String url) async {
    try {
      return await _inner.getTile(url).timeout(readTimeout);
    } on CachedMapTileReadFailure {
      rethrow; // flutter_map handles this: refetch and overwrite the tile.
    } on Object {
      _broken = true;
      return null;
    }
  }

  @override
  Future<void> putTile({
    required String url,
    required CachedMapTileMetadata metadata,
    Uint8List? bytes,
  }) async {
    if (_broken) return;
    try {
      await _inner.putTile(url: url, metadata: metadata, bytes: bytes);
    } on Object {
      _broken = true;
    }
  }
}
