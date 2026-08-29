import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/services/vault_service.dart';
import '../../../l10n/app_localizations.dart';
import 'import_backup_flow.dart';
import 'vault_format.dart';

/// Version History: every snapshot in the vault, newest first, with the total
/// vault size. Create Backup captures a manual snapshot with an optional
/// note. Owner-only and native-only (ADR-0014).
class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  late Future<List<VaultSnapshot>> _snapshots;
  TextEditingController? _noteController;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _noteController?.dispose();
    super.dispose();
  }

  void _reload() {
    _snapshots = context.read<VaultService>().listSnapshots();
  }

  Future<void> _createBackup() async {
    final l10n = AppLocalizations.of(context);
    final vault = context.read<VaultService>();
    final messenger = ScaffoldMessenger.of(context);
    final note = await _promptForNote();
    if (note == null) return;

    try {
      final trimmed = note.trim();
      await vault.capture(
        note: trimmed.isEmpty ? null : trimmed,
        kind: vaultManualKind,
      );
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.snapshotCreated)),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.snapshotCreateFailed)),
      );
    }
    if (mounted) setState(_reload);
  }

  Future<String?> _promptForNote() {
    _noteController?.dispose();
    _noteController = TextEditingController();
    final l10n = AppLocalizations.of(context);
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.createBackup),
        content: TextField(
          controller: _noteController,
          decoration: InputDecoration(
            labelText: l10n.noteOptional,
            hintText: l10n.noteHint,
          ),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_noteController?.text ?? ''),
            child: Text(l10n.saveBackup),
          ),
        ],
      ),
    );
  }

  /// Device transfer, in-half: pick a backup file, confirm-or-renumber the
  /// device identity, adopt it, and force a fresh login. Runs the shared flow
  /// (vault door — owner session already exists, so no PIN challenge).
  Future<void> _importBackup() =>
      runImportBackupFlow(context, requireOwnerPin: false);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<VaultSnapshot>>(
      future: _snapshots,
      builder: (context, snapshot) {
        final l10n = AppLocalizations.of(context);
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.vaultLoadFailed),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => setState(_reload),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ],
            ),
          );
        }

        final snapshots = snapshot.data ?? const <VaultSnapshot>[];
        if (snapshots.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.security_outlined,
                  size: 48,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 12),
                Text(l10n.noSnapshotsYet),
                const SizedBox(height: 4),
                Text(
                  l10n.createFirstBackup,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _createBackup,
                  icon: const Icon(Icons.backup_outlined),
                  label: Text(l10n.createBackup),
                ),
              ],
            ),
          );
        }

        final totalBytes =
            snapshots.fold<int>(0, (sum, s) => sum + s.sizeBytes);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.totalVaultSize(formatVaultBytes(l10n, totalBytes)),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _importBackup,
                  icon: const Icon(Icons.file_upload),
                  label: Text(l10n.importBackup),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _createBackup,
                  icon: const Icon(Icons.backup_outlined),
                  label: Text(l10n.createBackup),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final s in snapshots)
              Card(
                child: ListTile(
                  leading: Icon(
                    s.isAuto ? Icons.history : Icons.backup_outlined,
                  ),
                  title: Text(
                    s.note == null
                        ? _defaultTitle(s)
                        : localizeVaultNote(l10n, s.note!),
                  ),
                  subtitle: Text(_subtitle(s)),
                  trailing: Text(
                    formatVaultBytes(l10n, s.sizeBytes),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  // Await the push and reload on return (repo convention):
                  // deleting a snapshot in the details screen must not leave
                  // it listed here.
                  onTap: () async {
                    await context.push('/vault/details', extra: s);
                    if (mounted) setState(_reload);
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  String _defaultTitle(VaultSnapshot s) =>
      vaultKindTitle(AppLocalizations.of(context), s);

  String _subtitle(VaultSnapshot s) {
    final l10n = AppLocalizations.of(context);
    final at = s.capturedAt;
    final date =
        at == null ? l10n.unknownDate : DateFormat('MMM d, HH:mm').format(at);
    final device = s.deviceId == null
        ? null
        : l10n.deviceLabel(int.tryParse(s.deviceId!) ?? 0);
    final version =
        s.appVersion == null ? null : l10n.versionPrefix(s.appVersion!);
    return [
      date,
      ?device,
      ?version,
    ].join(' · ');
  }
}
