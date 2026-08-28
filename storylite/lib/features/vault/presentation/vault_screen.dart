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
        const SnackBar(content: Text('Snapshot created')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not create the snapshot')),
      );
    }
    if (mounted) setState(_reload);
  }

  Future<String?> _promptForNote() {
    _noteController?.dispose();
    _noteController = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create Backup'),
        content: TextField(
          controller: _noteController,
          decoration: const InputDecoration(
            labelText: 'Note (optional)',
            hintText: 'e.g. Before Stock Count',
          ),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_noteController?.text ?? ''),
            child: const Text('Save Backup'),
          ),
        ],
      ),
    );
  }

  /// Device transfer, in-half: validate the picked backup file (nothing
  /// changes on failure), capture it into the vault as a manual snapshot,
  /// then restore from it and force a fresh login.
  Future<void> _importBackup() async {
    final vault = context.read<VaultService>();
    final active = context.read<ActiveDatabase>();
    final session = context.read<SessionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final List<PlatformFile> picked;
    try {
      picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['storylite'],
        dialogTitle: 'Choose a backup file',
      );
    } on MissingPluginException {
      messenger.showSnackBar(
        const SnackBar(content: Text('Importing is not available here')),
      );
      return;
    } on UnimplementedError {
      messenger.showSnackBar(
        const SnackBar(content: Text('Importing is not available here')),
      );
      return;
    }
    if (picked.isEmpty) return;

    final file = picked.single;
    try {
      final newDb = await vault.importAndRestore(
        file.path!,
        originalFileName: file.name,
      );
      active.replace(newDb);
      session.logout();
      router.go('/login');
      messenger.showSnackBar(
        SnackBar(content: Text('Imported ${file.name}')),
      );
    } on VaultException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not import this backup file')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<VaultSnapshot>>(
      future: _snapshots,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load the vault'),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => setState(_reload),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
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
                const Text('No snapshots yet'),
                const SizedBox(height: 4),
                Text(
                  'Create your first backup to protect your store data.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _createBackup,
                  icon: const Icon(Icons.backup_outlined),
                  label: const Text('Create Backup'),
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
                    'Total vault size: ${formatVaultBytes(totalBytes)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _importBackup,
                  icon: const Icon(Icons.file_upload),
                  label: const Text('Import Backup'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _createBackup,
                  icon: const Icon(Icons.backup_outlined),
                  label: const Text('Create Backup'),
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
                  title: Text(s.note ?? _defaultTitle(s)),
                  subtitle: Text(_subtitle(s)),
                  trailing: Text(
                    formatVaultBytes(s.sizeBytes),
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

  String _defaultTitle(VaultSnapshot s) => vaultKindTitle(s);

  String _subtitle(VaultSnapshot s) {
    final at = s.capturedAt;
    final date =
        at == null ? 'Unknown date' : DateFormat('MMM d, HH:mm').format(at);
    final device = s.deviceId == null ? null : 'Device ${s.deviceId}';
    final version = s.appVersion == null ? null : 'v${s.appVersion}';
    return [
      date,
      ?device,
      ?version,
    ].join(' · ');
  }
}
