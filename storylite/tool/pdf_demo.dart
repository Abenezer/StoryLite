// Throwaway entry point proving the PDF foundation renders and shares/saves on
// a target platform. Run with:
//
//   flutter run -t tool/pdf_demo.dart
//
// It builds a sample customer statement and sale receipt through the same
// shared utility the app's Share PDF / Share Receipt buttons use, then hands
// them to the platform (share sheet on mobile, save/print dialog on
// desktop/web).

import 'package:material_ui/material_ui.dart';
import 'package:storylite/core/utils/pdf_document.dart';

void main() => runApp(const PdfDemoApp());

class PdfDemoApp extends StatelessWidget {
  const PdfDemoApp({super.key});

  Future<void> _shareSample(BuildContext context) async {
    final bytes = await buildPdfBytes(
      PdfDocument(
        title: 'Customer Statement (demo)',
        headerLines: const ['Customer: Tigist', 'Generated: demo run'],
        columns: const [
          PdfColumn(header: 'Date', flex: 2),
          PdfColumn(header: 'Entry', flex: 1.5),
          PdfColumn(header: 'Reference', flex: 2),
          PdfColumn(header: 'Amount', flex: 1.2, align: pdfAlignRight),
          PdfColumn(header: 'Balance', flex: 1.2, align: pdfAlignRight),
        ],
        rows: const [
          ['2026-01-01', 'Credit sale', 'SALE-1', '+ETB 50.00', 'ETB 50.00'],
          ['2026-01-02', 'Payment', 'CASH-1', '-ETB 20.00', 'ETB 30.00'],
          ['2026-01-03', 'Credit sale', 'SALE-2', '+ETB 40.00', 'ETB 70.00'],
        ],
        footerLines: const ['Closing balance: ETB 70.00'],
      ),
    );
    await shareOrSavePdf(bytes: bytes, filename: 'demo-statement.pdf');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('PDF foundation demo')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton.icon(
                onPressed: () => _shareSample(context),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Build & share sample PDF'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
