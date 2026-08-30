import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/locale_provider.dart';
import '../../l10n/app_localizations.dart';

/// Big, tappable English / አማርኛ picker for the onboarding screen. The active
/// language is filled; tapping switches it and persists the choice (the
/// [LocaleProvider] writes it to settings).
class LanguageSwitchButtons extends StatelessWidget {
  const LanguageSwitchButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Consumer<LocaleProvider>(
      builder: (context, lp, _) {
        final active = lp.locale.languageCode;
        return Row(
          children: [
            Expanded(
              child: _LanguageButton(
                label: l10n.english,
                selected: active == 'en',
                onPressed: () => lp.setLocale(const Locale('en')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LanguageButton(
                label: l10n.amharic,
                selected: active == 'am',
                onPressed: () => lp.setLocale(const Locale('am')),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return FilledButton(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontSize: 16)),
      );
    }
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      onPressed: onPressed,
      child: Text(label, style: const TextStyle(fontSize: 16)),
    );
  }
}