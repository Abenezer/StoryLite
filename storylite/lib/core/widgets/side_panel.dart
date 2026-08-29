import 'package:material_ui/material_ui.dart';

/// Fixed width of the right-hand staging panel shown beside the item browser
/// on desktop (sale cart, receiving session).
const double kSidePanelWidth = 500.0;

/// Right-hand staging panel for the desktop two-pane point-of-sale flows.
/// The panel is always visible on wide screens and hosts the full checkout
/// (or post) action, replacing the mobile bottom-sheet flow. Narrow screens
/// never build this widget.
class SidePanel extends StatelessWidget {
  final Widget child;

  const SidePanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: kSidePanelWidth,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        border: Border(
          left: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: child,
    );
  }
}

/// Square compact icon button used in panel line steppers.
class PanelIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const PanelIconButton({super.key, required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        icon: Icon(icon, size: 20),
        onPressed: onPressed,
        visualDensity: VisualDensity.compact,
        color: theme.colorScheme.onSurface,
        style: IconButton.styleFrom(
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}

/// Compact inline numeric field for panel lines. Commits on Enter and on
/// focus loss; [onCommit] validates the raw text and returns the canonical
/// text to keep, so rejected or clamped input snaps back to a sane value.
class PanelNumberField extends StatefulWidget {
  /// The canonical display value (formatted by the parent from the model).
  final String value;

  /// Validates the raw input and returns the canonical text to display.
  final String Function(String raw) onCommit;

  final double width;
  final bool decimal;

  /// Stable key hint for tests, e.g. `panel-qty-p1`. Also used as the
  /// widget key.
  final Key? fieldKey;

  const PanelNumberField({
    super.key,
    required this.value,
    required this.onCommit,
    this.width = 64,
    this.decimal = false,
    this.fieldKey,
  });

  @override
  State<PanelNumberField> createState() => _PanelNumberFieldState();
}

class _PanelNumberFieldState extends State<PanelNumberField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  late String _lastCommitted;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _lastCommitted = widget.value;
    _focus = FocusNode();
    _focus.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant PanelNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _lastCommitted = widget.value;
      // Never yank the text out from under an active editor.
      if (!_focus.hasFocus) _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_focus.hasFocus) _commit();
  }

  void _commit() {
    if (_controller.text == _lastCommitted) return;
    final canonical = widget.onCommit(_controller.text);
    _controller.text = canonical;
    _controller.selection =
        TextSelection.collapsed(offset: canonical.length);
    _lastCommitted = canonical;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: widget.width,
      child: TextField(
        key: widget.fieldKey,
        controller: _controller,
        focusNode: _focus,
        textAlign: TextAlign.center,
        keyboardType:
            TextInputType.numberWithOptions(decimal: widget.decimal),
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        decoration: const InputDecoration(
          isDense: true,
          hintText: '0',
          contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          border: OutlineInputBorder(),
        ),
        onSubmitted: (_) {
          _commit();
          _focus.unfocus();
        },
      ),
    );
  }
}
