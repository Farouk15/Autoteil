import 'dart:async';
import 'dart:typed_data';

import 'package:autoteil/features/customer/centers/osm_tiles.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

/// A cache whose storage never becomes ready: every lookup waits forever,
/// as flutter_map's built-in cache does when the app cache folder is
/// unavailable. Unguarded, this leaves the map blank.
class _StuckCache implements MapCachingProvider {
  int puts = 0;

  @override
  bool get isSupported => true;

  @override
  Future<CachedMapTile?> getTile(String url) =>
      Completer<CachedMapTile?>().future;

  @override
  Future<void> putTile({
    required String url,
    required CachedMapTileMetadata metadata,
    Uint8List? bytes,
  }) async => puts++;
}

class _FailingCache extends _StuckCache {
  @override
  Future<CachedMapTile?> getTile(String url) =>
      Future.error(StateError('no cache folder'));
}

class _WorkingCache extends _StuckCache {
  @override
  Future<CachedMapTile?> getTile(String url) async => null; // a miss
}

const _url = 'https://tile.openstreetmap.org/10/609/426.png';

void main() {
  test('OSM policy: single host, identifying app, OSM zoom range', () {
    expect(
      OsmTiles.urlTemplate,
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    );
    expect(OsmTiles.urlTemplate, isNot(contains('{s}')));
    expect(OsmTiles.userAgentPackageName, isNotEmpty);
    expect(OsmTiles.maxNativeZoom, 19);
  });

  test(
    'a stuck cache times out as a miss, so the tile is downloaded',
    () async {
      final cache = GuardedTileCache(
        _StuckCache(),
        readTimeout: const Duration(milliseconds: 50),
      );
      // Completes (as a miss → network fetch) instead of waiting forever.
      expect(await cache.getTile(_url), isNull);
      // The broken cache is skipped from now on.
      expect(cache.isSupported, isFalse);
    },
  );

  test('default read timeout is short enough not to stall the map', () {
    expect(
      GuardedTileCache(_StuckCache()).readTimeout,
      lessThanOrEqualTo(const Duration(seconds: 2)),
    );
  });

  test('a failing cache is a miss and is then bypassed', () async {
    final inner = _FailingCache();
    final cache = GuardedTileCache(inner);
    expect(await cache.getTile(_url), isNull);
    expect(cache.isSupported, isFalse);
    await cache.putTile(
      url: _url,
      metadata: CachedMapTileMetadata(
        staleAt: DateTime(2030),
        lastModified: null,
        etag: null,
      ),
    );
    expect(inner.puts, 0);
  });

  test('a working cache is used normally', () async {
    final inner = _WorkingCache();
    final cache = GuardedTileCache(inner);
    expect(await cache.getTile(_url), isNull);
    expect(cache.isSupported, isTrue);
    await cache.putTile(
      url: _url,
      metadata: CachedMapTileMetadata(
        staleAt: DateTime(2030),
        lastModified: null,
        etag: null,
      ),
    );
    expect(inner.puts, 1);
  });
}
