import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../application/csv_import_parser.dart';

/// Downloads the item import template as a header-only CSV.
Future<void> downloadItemTemplate(BuildContext context) async {
  final bytes = utf8.encode(Csv().encode([csvTemplateHeaders]));
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);

  try {
    await FilePicker.saveFile(
      fileName: 'item-template.csv',
      bytes: bytes,
      mimeType: 'text/csv',
      dialogTitle: l10n.saveImportTemplate,
    );
  } on PlatformException {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.saveTemplateFailed)),
    );
  } on MissingPluginException {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.fileSavingUnavailable)),
    );
  }
}

/// Lets the user pick a `.csv`, parses it, and returns the result. Returns
/// `null` when the picker was cancelled. When the file could not be parsed at
/// all, shows the errors in a dialog and returns the result so the caller can
/// decide.
Future<CsvParseResult?> pickAndParseItemCsv(BuildContext context) async {
  final picked = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['csv'],
    dialogTitle: AppLocalizations.of(context).chooseCsv,
  );
  if (picked.isEmpty) return null;

  final file = picked.single;
  final bytes = await file.readAsBytes();

  final text = utf8.decode(bytes, allowMalformed: true);
  return const CsvImportParser().parse(text);
}

/// Shows a dialog listing validation errors when a file produced no importable
/// rows. Returns true when the dialog was dismissed with a retry intent.
Future<void> showParseErrorsDialog(
  BuildContext context,
  CsvParseResult result,
) async {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(AppLocalizations.of(context).nothingToImport),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(AppLocalizations.of(context).fileCouldNotBeUsed),
            for (final error in result.errors)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.error_outline, color: Colors.red),
                title: Text(
                  error.rowNumber == 0
                      ? csvImportReasonLabel(
                          AppLocalizations.of(context), error.reason)
                      : AppLocalizations.of(context).rowError(
                          error.rowNumber,
                          csvImportReasonLabel(
                              AppLocalizations.of(context), error.reason)),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context).close),
        ),
      ],
    ),
  );
}