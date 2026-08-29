import '../../../core/services/vault_service.dart';
import '../../../l10n/app_localizations.dart';

/// Shared display helpers for the vault screens.

String vaultKindTitle(AppLocalizations l10n, VaultSnapshot s) {
  if (s.isAuto) return l10n.autoSnapshot;
  if (s.isManual) return l10n.manualBackup;
  return l10n.snapshot;
}

String formatVaultBytes(AppLocalizations l10n, int bytes) {
  if (bytes < 1024) return l10n.bytesLabel(bytes);
  if (bytes < 1024 * 1024) return l10n.kilobytesLabel((bytes / 1024).toStringAsFixed(1));
  return l10n.megabytesLabel((bytes / 1024 / 1024).toStringAsFixed(1));
}

/// Maps auto-generated snapshot notes (stored in English at capture time) to
/// their localized display text. User-authored notes pass through untouched.
String localizeVaultNote(AppLocalizations l10n, String note) {
  switch (note) {
    case 'Auto Snapshot — Before Restore':
      return l10n.vaultNoteBeforeRestore;
    case 'Auto Snapshot — Before Import':
      return l10n.vaultNoteBeforeImport;
    case 'Auto Snapshot — Before Update':
      return l10n.vaultNoteBeforeUpdate;
    case 'Auto Snapshot — Before Item Import':
      return l10n.vaultNoteBeforeItemImport;
    default:
      final imported = RegExp(r'^Imported from (.+)$').firstMatch(note);
      if (imported != null) return l10n.vaultNoteImportedFrom(imported.group(1)!);
      return note;
  }
}
