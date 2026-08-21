import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../application/csv_import_parser.dart';

/// Downloads the item import template as a header-only CSV.
Future<void> downloadItemTemplate(BuildContext context) async {
  final bytes = utf8.encode(Csv().encode([csvTemplateHeaders]));
  final messenger = ScaffoldMessenger.of(context);

  try {
    await FilePicker.saveFile(
      fileName: 'item-template.csv',
      bytes: bytes,
      mimeType: 'text/csv',
      dialogTitle: 'Save item import template',
    );
  } on PlatformException {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not save the template file')),
    );
  } on MissingPluginException {
    messenger.showSnackBar(
      const SnackBar(content: Text('File saving is not available here')),
    );
  }
}

/// Lets the user pick a `.csv`, parses it, and returns the result. Returns
/// `null` when the picker was cancelled. When the file could not be parsed at
/// all, shows the errors in a dialog and returns the result so the caller can
/// decide.
Future<CsvParseResult?> pickAndParseItemCsv() async {
  final picked = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['csv'],
    dialogTitle: 'Choose items CSV',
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
      title: const Text('Nothing to import'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            const Text('The file could not be used. Fix these rows and try '
                'again:'),
            for (final error in result.errors)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.error_outline, color: Colors.red),
                title: Text(
                  error.rowNumber == 0
                      ? error.reason
                      : 'Row ${error.rowNumber}: ${error.reason}',
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}