import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/services/active_database.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/services/vault_service.dart';
import '../../../l10n/app_localizations.dart';
import 'vault_format.dart';

/// Backup Details: one snapshot's stamp plus its actions. Restore replaces
/// the active database with this snapshot — after an automatic safety
/// snapshot of the current state — adopts the snapshot's identity wholesale,
/// and forces a fresh login (ADR-0014).
class BackupDetailsScreen extends StatelessWidget {
  final VaultSnapshot snapshot;

  const BackupDetailsScreen({super.key, required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final label = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    String? created;
    final at = snapshot.capturedAt;
    if (at != null) {
      created = DateFormat('EEE, MMM d yyyy · HH:mm').format(at);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(snapshot.note == null
                    ? vaultKindTitle(l10n, snapshot)
                    : localizeVaultNote(l10n, snapshot.note!),
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                _row(context, l10n.business, snapshot.storeName, label),
                _row(context, l10n.created, created, label),
                _row(context, l10n.device,
                    snapshot.deviceId == null
                        ? null
                        : l10n.deviceLabel(int.tryParse(snapshot.deviceId!) ?? 0),
                    label),
                _row(context, l10n.appVersion,
                    snapshot.appVersion == null
                        ? null
                        : l10n.versionPrefix(snapshot.appVersion!),
                    label),
                _row(context, l10n.schema,
                    snapshot.schemaVersion?.toString(), label),
                _row(context, l10n.kind, vaultKindTitle(l10n, snapshot), label),
                _row(context, l10n.note,
                    snapshot.note == null
                        ? null
                        : localizeVaultNote(l10n, snapshot.note!),
                    label),
                _row(context, l10n.size,
                    formatVaultBytes(l10n, snapshot.sizeBytes), label),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: () => _restore(context),
              icon: const Icon(Icons.restore),
              label: Text(l10n.restore),
            ),
            OutlinedButton.icon(
              onPressed: () => _export(context),
              icon: const Icon(Icons.ios_share),
              label: Text(l10n.export),
            ),
            OutlinedButton.icon(
              onPressed: () => _delete(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.delete),
            ),
          ],
        ),
      ],
    );
  }


  Widget _row(BuildContext context, String label, String? value,
      TextStyle? labelStyle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: labelStyle),
          ),
          Expanded(
            child: Text(
              value ?? '—',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }

  /// Shares the snapshot's file out of the vault as a backup file — the
  /// out-half of device transfer.
  Future<void> _export(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final vault = context.read<VaultService>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await vault.readSnapshotBytes(snapshot.fileName);
      await FilePicker.saveFile(
        fileName: snapshot.fileName,
        bytes: bytes,
        dialogTitle: l10n.exportSnapshot,
      );
    } on PlatformException {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportSnapshotFailed)),
      );
    } on MissingPluginException {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportingUnavailable)),
      );
    } on UnimplementedError {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportingUnavailable)),
      );
    } on VaultException {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportSnapshotFailed)),
      );
    }
  }

  /// Removes the snapshot file from the vault. Only the owner reaches this
  /// screen, and nothing deletes manual snapshots automatically — this is the
  /// deliberate prune.
  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteSnapshotConfirm),
        content: Text(l10n.deleteSnapshotDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final vault = context.read<VaultService>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await vault.delete(snapshot.fileName);
      router.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.snapshotDeleted)),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.deleteSnapshotFailed)),
      );
    }
  }

  Future<void> _restore(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.restoreBackupConfirm),
        content: Text(l10n.restoreBackupDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.restore),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    // Capture everything before the awaits: after the swap the old tree is
    // gone.
    final vault = context.read<VaultService>();
    final active = context.read<ActiveDatabase>();
    final session = context.read<SessionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    try {
      final newDb = await vault.restoreFrom(snapshot.fileName);
      active.replace(newDb);
      session.logout();
      router.go('/login');
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.snapshotRestored)),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
            content: Text(l10n.restoreSnapshotFailed)),
      );
    }
  }
}
