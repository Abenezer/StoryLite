import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/services/active_database.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/services/vault_service.dart';
import '../../../l10n/app_localizations.dart';
import 'device_identity_dialog.dart';
import 'vault_format.dart';

/// Runs the Import flow shared by both doors (ADR-0015/0016): pick a
/// `.storylite` file, inspect it (nothing changes on failure), optionally
/// challenge the owner PIN (onboarding door — no session can exist there),
/// confirm or renumber the device identity, then adopt the file and land on
/// the login screen.
///
/// The wizard is fully discarded when this runs from the onboarding screen —
/// it is a fork, not a parallel flow.
Future<void> runImportBackupFlow(
  BuildContext context, {
  required bool requireOwnerPin,
}) async {
  final l10n = AppLocalizations.of(context);
  final vault = context.read<VaultService>();
  final messenger = ScaffoldMessenger.of(context);
  final active = context.read<ActiveDatabase>();
  final session = context.read<SessionProvider>();
  final router = GoRouter.of(context);

  final List<PlatformFile> picked;
  try {
    picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['storylite'],
      dialogTitle: l10n.chooseBackupFile,
    );
  } on MissingPluginException {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.importingUnavailable)),
    );
    return;
  } on UnimplementedError {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.importingUnavailable)),
    );
    return;
  }
  if (picked.isEmpty) return;

  final file = picked.single;

  VaultImportInspection inspection;
  try {
    inspection = await vault.inspectImport(file.path!);
  } catch (_) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.importBackupFailed)),
    );
    return;
  }
  if (!inspection.ok) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(vaultImportErrorText(
          l10n,
          VaultService.importMessage(inspection.check.problem!),
        )),
      ),
    );
    return;
  }
  if (!context.mounted) return;

  if (requireOwnerPin) {
    final ok = await _showOwnerPinChallenge(
        context, vault, file.path!, inspection);
    if (!ok || !context.mounted) return;
  }

  final identity = await showDeviceIdentityDialog(context, inspection);
  if (!context.mounted || identity == null) return;

  try {
    final newDb = await vault.importAndRestore(
      file.path!,
      originalFileName: file.name,
      newDeviceId: identity.newDeviceId,
    );
    active.replace(newDb);
    session.logout();
    router.go('/login');
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.importedFile(file.name))),
    );
  } on VaultException catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(vaultImportErrorText(l10n, e.message))),
    );
  } catch (_) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.importBackupFailed)),
    );
  }
}

/// The onboarding-door gate (ADR-0015): possession of the file alone is not
/// the credential — the owner PIN is verified against the file itself before
/// anything is adopted. A gate, not a login.
Future<bool> _showOwnerPinChallenge(
  BuildContext context,
  VaultService vault,
  String filePath,
  VaultImportInspection inspection,
) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController();
  var accepted = false;

  await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      var error = '';
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(l10n.verifyOwnerPinTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.verifyOwnerPinDescription(inspection.storeName ?? ''),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.pin,
                    errorText: error.isEmpty ? null : error,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () async {
                  final ok = await vault.verifyImportOwnerPin(
                      filePath, controller.text.trim());
                  if (ok) {
                    accepted = true;
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop(true);
                    }
                  } else {
                    setState(() => error = l10n.invalidPin);
                  }
                },
                child: Text(l10n.continueText),
              ),
            ],
          );
        },
      );
    },
  );

  return accepted;
}