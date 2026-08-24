import 'dart:io';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

Future<void> main() async {
  final document = pw.Document();
  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Labees Sample Size Guide',
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Example garment measurements in centimeters.'),
          pw.SizedBox(height: 24),
          pw.TableHelper.fromTextArray(
            headers: const ['Size', 'Bust', 'Waist', 'Hip', 'Length'],
            data: const [
              ['S', '84-88', '66-70', '90-94', '138'],
              ['M', '89-94', '71-76', '95-100', '140'],
              ['L', '95-101', '77-83', '101-107', '142'],
              ['XL', '102-109', '84-91', '108-115', '144'],
            ],
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFF26364A),
            ),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
            ),
            cellPadding: const pw.EdgeInsets.all(10),
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Measure over light clothing. If you are between sizes, choose the larger size.',
          ),
        ],
      ),
    ),
  );

  final output = File('tool/labees-sample-size-guide.pdf');
  await output.writeAsBytes(await document.save());
  stdout.writeln(output.absolute.path);
}
