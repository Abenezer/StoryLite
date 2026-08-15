import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// One column of a printable table. [flex] is the relative column width and
/// [align] controls how the cell text sits in the column (right-align money).
class PdfColumn {
  const PdfColumn({
    required this.header,
    this.flex = 1,
    this.align = pw.Alignment.centerLeft,
  });

  final String header;
  final double flex;
  final pw.Alignment align;
}

/// A simple printable document: a title, header/key-value lines, an optional
/// table of line items, and footer lines (totals, closing balance). Generic
/// enough to render both a customer statement and a sale receipt.
class PdfDocument {
  PdfDocument({
    required this.title,
    this.headerLines = const [],
    this.columns = const [],
    this.rows = const [],
    this.footerLines = const [],
  });

  final String title;
  final List<String> headerLines;

  /// Column definitions. Empty means no table is rendered.
  final List<PdfColumn> columns;

  /// One list of cells per row; each row must match [columns] in length.
  final List<List<String>> rows;
  final List<String> footerLines;
}

/// Right alignment for money columns in generated PDFs.
const pdfAlignRight = pw.Alignment.centerRight;

// Bundled fonts (Apache-2.0 Droid Sans): a Latin face for the base text and an
// Ethiopic face in the fallback list so Amharic product/customer names render
// instead of throwing on characters the base-14 Helvetica cannot encode.
const _latinFontPath = 'assets/fonts/DroidSans.ttf';
const _latinBoldFontPath = 'assets/fonts/DroidSans-Bold.ttf';
const _ethiopicFontPath = 'assets/fonts/DroidSansEthiopic-Regular.ttf';

pw.Font? _latinFont;
pw.Font? _latinBoldFont;
pw.Font? _ethiopicFont;

Future<void> _ensureFonts() async {
  if (_latinFont != null) return;
  _latinFont = pw.Font.ttf(await rootBundle.load(_latinFontPath));
  _latinBoldFont = pw.Font.ttf(await rootBundle.load(_latinBoldFontPath));
  _ethiopicFont = pw.Font.ttf(await rootBundle.load(_ethiopicFontPath));
}

/// Renders [doc] to PDF bytes. Pure layout — no platform calls — so it can be
/// unit-tested and reused by every "share a document" screen.
Future<Uint8List> buildPdfBytes(PdfDocument doc) async {
  await _ensureFonts();
  final pdfDoc = pw.Document(
    theme: pw.ThemeData.withFont(
      base: _latinFont,
      bold: _latinBoldFont,
      fontFallback: [_ethiopicFont!],
    ),
  );

  pdfDoc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) {
        final children = <pw.Widget>[
          pw.Text(
            doc.title,
            style: const pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ];

        for (final line in doc.headerLines) {
          children.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 2),
              child: pw.Text(line, style: const pw.TextStyle(fontSize: 10)),
            ),
          );
        }

        if (doc.columns.isNotEmpty) {
          children.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 16),
              child: pw.TableHelper.fromTextArray(
                headers: [for (final c in doc.columns) c.header],
                data: [for (final row in doc.rows) row],
                columnWidths: {
                  for (var i = 0; i < doc.columns.length; i++)
                    i: pw.FlexColumnWidth(doc.columns[i].flex),
                },
                cellAlignments: {
                  for (var i = 0; i < doc.columns.length; i++)
                    i: doc.columns[i].align,
                },
                headerStyle: const pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
                cellStyle: const pw.TextStyle(fontSize: 10),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFFECEFF1),
                ),
                border: pw.TableBorder.all(
                  color: const PdfColor.fromInt(0xFFB0BEC5),
                  width: 0.4,
                ),
              ),
            ),
          );
        }

        for (final line in doc.footerLines) {
          children.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 8),
              child: pw.Text(
                line,
                style: const pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          );
        }

        return children;
      },
    ),
  );

  return pdfDoc.save();
}

/// Hands [bytes] to the platform: the system share sheet on mobile, the native
/// save/print dialog on desktop and web.
Future<void> shareOrSavePdf({
  required Uint8List bytes,
  String filename = 'document.pdf',
}) async {
  final isMobile = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  if (isMobile) {
    await Printing.sharePdf(bytes: bytes, filename: filename);
  } else {
    await Printing.layoutPdf(
      name: filename,
      onLayout: (_) async => bytes,
    );
  }
}
