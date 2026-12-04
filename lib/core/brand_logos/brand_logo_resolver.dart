/// Finds the bundled logo for a vehicle make.
///
/// Logos live in [BrandLogoResolver.directory], one file per make, named in
/// lower-case snake case: `bmw.png`, `mercedes_benz.png`, `audi.png`,
/// `volkswagen.png`, `hyundai.png`, ... Common aliases map to one file
/// ("Mercedes", "Mercedes-Benz" -> mercedes_benz; "VW" -> volkswagen).
///
/// Returns `null` when no logo is bundled; the UI then shows a monogram
/// badge ([monogram]) instead of a generic icon.
class BrandLogoResolver {
  const BrandLogoResolver(this.availableAssets);

  /// Bundled asset paths (from the asset manifest).
  final Set<String> availableAssets;

  static const directory = 'assets/brands/';

  /// Preferred format first.
  static const extensions = ['webp', 'png'];

  static const _aliases = {
    'mercedes': 'mercedes_benz',
    'mercedesbenz': 'mercedes_benz',
    'benz': 'mercedes_benz',
    'vw': 'volkswagen',
    'landrover': 'land_rover',
    'alfaromeo': 'alfa_romeo',
  };

  /// The logo asset path for [make], or `null`.
  String? resolve(String make) {
    final key = fileKey(make);
    if (key.isEmpty) return null;
    for (final ext in extensions) {
      final path = '$directory$key.$ext';
      if (availableAssets.contains(path)) return path;
    }
    return null;
  }

  /// File name (without extension) for [make].
  static String fileKey(String make) {
    final squashed = make.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return _aliases[squashed] ??
        make
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
            .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  /// Short brand mark for the fallback badge: short all-caps names stay
  /// whole (BMW, MG), multi-word names use initials (Mercedes-Benz -> MB),
  /// otherwise the first letter (Hyundai -> H). Known short forms win
  /// (Volkswagen -> VW).
  static String monogram(String make) {
    const known = {'volkswagen': 'VW', 'vw': 'VW'};
    final trimmed = make.trim();
    final hit = known[trimmed.toLowerCase()];
    if (hit != null) return hit;
    if (trimmed.length <= 3 && trimmed == trimmed.toUpperCase()) {
      return trimmed;
    }
    final words = trimmed
        .split(RegExp(r'[\s\-]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length > 1) {
      return words.take(2).map((w) => w[0].toUpperCase()).join();
    }
    return words.first[0].toUpperCase();
  }
}
