import 'package:flutter_test/flutter_test.dart';
import 'package:storylite/core/utils/pdf_document.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('buildPdfBytes renders a valid PDF with header, table and footer',
      () async {
    final bytes = await buildPdfBytes(
      PdfDocument(
        title: 'Customer Statement',
        headerLines: const ['Customer: Tigist', 'Generated: 2026-01-01'],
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
        ],
        footerLines: const ['Closing balance: ETB 30.00'],
      ),
    );

    // A valid PDF starts with the %PDF magic header and is non-empty.
    expect(bytes, isNotEmpty);
    expect(bytes.sublist(0, 4), [0x25, 0x50, 0x44, 0x46]);
  });

  test('an empty table renders a valid document too', () async {
    final bytes = await buildPdfBytes(
      PdfDocument(
        title: 'Sale Receipt',
        headerLines: const ['Reference: SALE-42'],
      ),
    );
    expect(bytes, isNotEmpty);
    expect(bytes.sublist(0, 4), [0x25, 0x50, 0x44, 0x46]);
  });

  test('Ethiopic text renders (Amharic names do not throw)', () async {
    final bytes = await buildPdfBytes(
      PdfDocument(
        title: 'ደንበኛ መግለጫ',
        headerLines: const ['Customer: ትግስት', 'ምርት: ሹክር'],
        rows: const [
          ['ሹክር', '2', 'kg', '+ETB 50.00'],
        ],
      ),
    );
    expect(bytes, isNotEmpty);
    expect(bytes.sublist(0, 4), [0x25, 0x50, 0x44, 0x46]);
  });
}
