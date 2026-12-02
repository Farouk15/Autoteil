import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Standard search input; calls [onChanged] on every keystroke so lists can
/// filter local demo data immediately.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.hintText,
    required this.onChanged,
    this.clearTooltip,
  });

  final String hintText;
  final ValueChanged<String> onChanged;
  final String? clearTooltip;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.searchHeight,
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: (value) {
          widget.onChanged(value);
          setState(() {});
        },
        decoration: InputDecoration(
          hintText: widget.hintText,
          prefixIcon: const Icon(Icons.search),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip:
                      widget.clearTooltip ??
                      MaterialLocalizations.of(context).deleteButtonTooltip,
                  onPressed: _clear,
                ),
        ),
      ),
    );
  }
}
