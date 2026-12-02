import 'package:flutter/widgets.dart';

/// Demo seed text available in English and Arabic.
///
/// Brand and business names stay Latin in both languages (they are proper
/// names); descriptive fields such as areas, services and categories are
/// translated so the Arabic/RTL demo reads naturally.
@immutable
class LocalizedText {
  const LocalizedText(this.en, this.ar);

  /// Same text in both languages (e.g. "5W-40").
  const LocalizedText.same(String text) : en = text, ar = text;

  final String en;
  final String ar;

  String resolve(Locale locale) => locale.languageCode == 'ar' ? ar : en;

  /// Case-insensitive match against either language (used by local search).
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return en.toLowerCase().contains(q) || ar.contains(q);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalizedText && other.en == en && other.ar == ar;

  @override
  int get hashCode => Object.hash(en, ar);

  @override
  String toString() => en;
}

extension LocalizedTextContext on LocalizedText {
  String of(BuildContext context) => resolve(Localizations.localeOf(context));
}
