import 'package:material_ui/material_ui.dart';

/// Renders a reference number as a tappable, link-styled label. Used anywhere
/// a visible `SALE-…` / `CASH-…` should navigate to the record it names.
class RefNoLink extends StatelessWidget {
  final String refNo;
  final VoidCallback onTap;
  final TextStyle? style;

  const RefNoLink({
    super.key,
    required this.refNo,
    required this.onTap,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveStyle = style ??
        theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.primary,
          decoration: TextDecoration.underline,
          fontWeight: FontWeight.w600,
        );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        child: Text(refNo, style: effectiveStyle),
      ),
    );
  }
}
