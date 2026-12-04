import 'package:autoteil/core/icons/app_icon.dart';
import 'package:flutter_test/flutter_test.dart';

/// Finds [AppIconView]s showing [icon] (the AppIcon version of
/// `find.byIcon`).
Finder findAppIcon(AppIcon icon) => find.byWidgetPredicate(
  (widget) => widget is AppIconView && widget.icon == icon,
  description: 'AppIconView(${icon.name})',
);
