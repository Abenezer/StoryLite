import '../../../core/services/vault_service.dart';

/// Shared display helpers for the vault screens.

String vaultKindTitle(VaultSnapshot s) {
  if (s.isAuto) return 'Auto Snapshot';
  if (s.isManual) return 'Manual Backup';
  return 'Snapshot';
}

String formatVaultBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
}
