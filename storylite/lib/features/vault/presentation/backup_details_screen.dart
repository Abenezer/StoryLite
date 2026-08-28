import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/services/active_database.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/services/vault_service.dart';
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
                Text(snapshot.note ?? vaultKindTitle(snapshot),
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                _row(context, 'Business', snapshot.storeName, label),
                _row(context, 'Created', created, label),
                _row(context, 'Device',
                    snapshot.deviceId == null ? null : 'Device ${snapshot.deviceId}', label),
                _row(context, 'App Version',
                    snapshot.appVersion == null ? null : 'v${snapshot.appVersion}', label),
                _row(context, 'Schema',
                    snapshot.schemaVersion?.toString(), label),
                _row(context, 'Kind', vaultKindTitle(snapshot), label),
                _row(context, 'Note', snapshot.note, label),
                _row(context, 'Size', formatVaultBytes(snapshot.sizeBytes), label),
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
              label: const Text('Restore'),
            ),
            OutlinedButton.icon(
              onPressed: () => _export(context),
              icon: const Icon(Icons.ios_share),
              label: const Text('Export'),
            ),
            OutlinedButton.icon(
              onPressed: () => _delete(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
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
    final vault = context.read<VaultService>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await vault.readSnapshotBytes(snapshot.fileName);
      await FilePicker.saveFile(
        fileName: snapshot.fileName,
        bytes: bytes,
        dialogTitle: 'Export snapshot',
      );
    } on PlatformException {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not export the snapshot')),
      );
    } on MissingPluginException {
      messenger.showSnackBar(
        const SnackBar(content: Text('Exporting is not available here')),
      );
    } on UnimplementedError {
      messenger.showSnackBar(
        const SnackBar(content: Text('Exporting is not available here')),
      );
    } on VaultException {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not export the snapshot')),
      );
    }
  }

  /// Removes the snapshot file from the vault. Only the owner reaches this
  /// screen, and nothing deletes manual snapshots automatically — this is the
  /// deliberate prune.
  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this snapshot?'),
        content: const Text(
          'The snapshot file will be removed from the vault. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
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
        const SnackBar(content: Text('Snapshot deleted')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not delete the snapshot')),
      );
    }
  }

  Future<void> _restore(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Restore this backup?'),
        content: const Text(
          'Current data will be replaced.\n\n'
          'A safety snapshot of the current state will be created '
          'automatically.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Restore'),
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
        const SnackBar(content: Text('Snapshot restored')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
            content: Text('Could not restore this snapshot')),
      );
    }
  }
}
