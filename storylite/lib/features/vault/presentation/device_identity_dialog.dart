import 'package:material_ui/material_ui.dart';

import '../../../core/services/vault_service.dart';
import '../../../l10n/app_localizations.dart';

/// The outcome of the device-identity step: keep the incoming identity
/// ([newDeviceId] is null) or renumber it.
class DeviceIdentityResult {
  final int? newDeviceId;

  const DeviceIdentityResult({this.newDeviceId});
}

/// Confirm-or-renumber the incoming device identity (ADR-0016), shared by both
/// Import doors. Also carries the import confirmation the spec requires —
/// store name and user count — so a renumber can never hide what is being
/// adopted. Returns null when cancelled, a keep result when the incoming id is
/// accepted, or a renumbered id. A renumber must be unused in the incoming
/// data; the dialog suggests `max + 1`.
Future<DeviceIdentityResult?> showDeviceIdentityDialog(
  BuildContext context,
  VaultImportInspection inspection,
) {
  final l10n = AppLocalizations.of(context);
  final incomingId = int.tryParse(inspection.deviceId ?? '');
  final taken = inspection.takenDeviceIds.toSet();
  final controller = TextEditingController(text: inspection.deviceId ?? '');

  return showDialog<DeviceIdentityResult>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          String? error;
          final value = controller.text.trim();
          final parsed = int.tryParse(value);
          if (value.isNotEmpty && (parsed == null || parsed < 1)) {
            error = l10n.mustBePositiveNumber;
          } else if (parsed != null && parsed != incomingId && taken.contains(parsed)) {
            error = l10n.vaultDeviceIdInUse;
          }

          return AlertDialog(
            title: Text(l10n.deviceIdentity),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.deviceIdentityStore(
                    inspection.storeName ?? '',
                    '${inspection.userCount ?? 0}',
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  inspection.deviceId == null
                      ? l10n.deviceIdentityUnnumbered
                      : l10n.deviceIdentityDescription(inspection.deviceId!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.deviceId,
                    hintText:
                        l10n.deviceIdentitySuggestion('${inspection.suggestedDeviceId}'),
                    errorText: error,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.deviceIdentityRenumberNote,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: error == null
                    ? () {
                        final id = int.tryParse(controller.text.trim());
                        Navigator.of(dialogContext).pop(
                          DeviceIdentityResult(
                            newDeviceId:
                                id == null || id == incomingId ? null : id,
                          ),
                        );
                      }
                    : null,
                child: Text(l10n.continueText),
              ),
            ],
          );
        },
      );
    },
  );
}