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

/// Maps a [VaultException] import message (stored in English) to localized
/// text for both Import doors. Unknown messages pass through untouched.
String vaultImportErrorText(AppLocalizations l10n, String message) {
  switch (message) {
    case 'This file is not a valid backup file':
      return l10n.vaultNotValidBackup;
    case 'This file is not a StoryLite backup':
      return l10n.vaultNotStoryLite;
    case String m
        when m.startsWith('This backup was created by a newer version'):
      return l10n.vaultNewerVersion;
    case String m
        when m.startsWith('This backup was created by an older version'):
      return l10n.vaultOlderVersion;
    case String m when m.startsWith('Device ID '):
      return l10n.vaultDeviceIdInUse;
    default:
      return message;
  }
}
