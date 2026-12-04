import 'package:autoteil/core/brand_logos/brand_logo_resolver.dart';
import 'package:autoteil/core/brand_logos/vehicle_showcase.dart';
import 'package:autoteil/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _dir = BrandLogoResolver.directory;

void main() {
  test('file keys normalise makes and aliases', () {
    expect(BrandLogoResolver.fileKey('BMW'), 'bmw');
    expect(BrandLogoResolver.fileKey('Mercedes-Benz'), 'mercedes_benz');
    expect(BrandLogoResolver.fileKey('Mercedes'), 'mercedes_benz');
    expect(BrandLogoResolver.fileKey('VW'), 'volkswagen');
    expect(BrandLogoResolver.fileKey('Land Rover'), 'land_rover');
    expect(BrandLogoResolver.fileKey('Hyundai'), 'hyundai');
  });

  test('resolves the bundled logo, webp before png', () {
    const r = BrandLogoResolver({
      '${_dir}bmw.png',
      '${_dir}mercedes_benz.webp',
      '${_dir}mercedes_benz.png',
    });
    expect(r.resolve('BMW'), '${_dir}bmw.png');
    expect(r.resolve('Mercedes-Benz'), '${_dir}mercedes_benz.webp');
    expect(r.resolve('Audi'), isNull);
    expect(r.resolve(''), isNull);
  });

  test('monograms', () {
    expect(BrandLogoResolver.monogram('BMW'), 'BMW');
    expect(BrandLogoResolver.monogram('Mercedes-Benz'), 'MB');
    expect(BrandLogoResolver.monogram('Volkswagen'), 'VW');
    expect(BrandLogoResolver.monogram('Hyundai'), 'H');
    expect(BrandLogoResolver.monogram('Land Rover'), 'LR');
  });

  group('VehicleShowcase', () {
    setUp(BrandLogos.reset);
    tearDown(BrandLogos.reset);

    Future<void> pump(WidgetTester tester, Set<String> assets) async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _FakeBundle(assets),
          child: MaterialApp(
            theme: AppTheme.light(const Locale('en')),
            home: const Scaffold(
              body: SizedBox(
                width: 360,
                child: VehicleShowcase(make: 'BMW', displayName: 'BMW 340i'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the brand logo with the vehicle name under it', (
      tester,
    ) async {
      await pump(tester, {'${_dir}bmw.png'});
      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, '${_dir}bmw.png');
      final logo = tester.getRect(find.byType(BrandLogo));
      final name = tester.getRect(find.text('BMW 340i'));
      expect(name.top, greaterThanOrEqualTo(logo.bottom));
      expect(find.bySemanticsLabel('BMW'), findsOneWidget);
    });

    testWidgets('falls back to a monogram badge without a logo', (
      tester,
    ) async {
      await pump(tester, const {});
      expect(find.byType(Image), findsNothing);
      expect(find.text('BMW'), findsOneWidget); // monogram
      expect(find.text('BMW 340i'), findsOneWidget);
    });
  });
}

/// Serves an asset manifest listing [assets]; image bytes are a 1x1 PNG.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.assets);

  final Set<String> assets;

  static final _png = Uint8List.fromList(const [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      final manifest = {
        for (final a in assets)
          a: [
            {'asset': a},
          ],
      };
      return const StandardMessageCodec().encodeMessage(manifest)!;
    }
    return ByteData.sublistView(_png);
  }
}
