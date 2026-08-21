import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// Text field with read-only autocomplete suggestions for supplier/customer
/// names. Typing runs [loadSuggestions]; tapping a suggestion fills [controller].
///
/// This is deliberately read-only lookup: there are no management screens for
/// suppliers or customers (ADR-0008), so the only way to record one is to type
/// its name here.
class CounterpartyField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final IconData prefixIcon;
  final Future<List<String>> Function(String query) loadSuggestions;
  final String? errorText;

  const CounterpartyField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    required this.loadSuggestions,
    this.errorText,
  });

  @override
  State<CounterpartyField> createState() => _CounterpartyFieldState();
}

class _CounterpartyFieldState extends State<CounterpartyField> {
  Timer? _debounce;
  List<String> _suggestions = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () async {
      final suggestions = await widget.loadSuggestions(value);
      if (!mounted) return;
      setState(() => _suggestions = suggestions);
    });
  }

  void _pick(String name) {
    widget.controller.text = name;
    widget.controller.selection =
        TextSelection.collapsed(offset: name.length);
    setState(() => _suggestions = const []);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: widget.controller,
          onChanged: _onChanged,
          decoration: InputDecoration(
            labelText: widget.labelText,
            prefixIcon: Icon(widget.prefixIcon),
            errorText: widget.errorText,
          ),
        ),
        if (_suggestions.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(top: 4),
            elevation: 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final name in _suggestions)
                  ListTile(
                    dense: true,
                    title: Text(name),
                    onTap: () => _pick(name),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
