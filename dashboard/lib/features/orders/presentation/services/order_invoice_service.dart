import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:labees_dashboard/features/orders/data/models/order_detail_model.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class OrderInvoiceService {
  const OrderInvoiceService._();

  static Future<void> download(OrderDetailModel order) async {
    final bytes = await build(order);
    final safeTrackingId = order.trackingId.replaceAll(
      RegExp(r'[^A-Za-z0-9_-]'),
      '-',
    );
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'invoice-$safeTrackingId.pdf',
    );
  }

  static Future<Uint8List> build(OrderDetailModel order) async {
    final regularFontData = await rootBundle.load(
      'assets/fonts/Cairo/Cairo-Regular.ttf',
    );
    final boldFontData = await rootBundle.load(
      'assets/fonts/Cairo/Cairo-Bold.ttf',
    );
    final regularFont = pw.Font.ttf(regularFontData);
    final boldFont = pw.Font.ttf(boldFontData);
    final document = pw.Document(
      title: 'Labees invoice ${order.trackingId}',
      author: 'Labees',
    );
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');
    final address = [
      order.shippingAddress.street,
      order.shippingAddress.city,
      if (order.shippingAddress.postalCode?.trim().isNotEmpty ?? false)
        order.shippingAddress.postalCode!.trim(),
      order.shippingAddress.country,
    ].join(', ');

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'LABEES',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blueGrey900,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text('ORDER INVOICE'),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    order.trackingId,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(dateFormat.format(order.createdAt.toLocal())),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 28),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: _detailsBlock('BRAND', [order.brand.name])),
              pw.SizedBox(width: 24),
              pw.Expanded(
                child: _detailsBlock('CUSTOMER', [
                  order.customer.fullName,
                  order.customer.email,
                  if (order.customer.phone?.trim().isNotEmpty ?? false)
                    order.customer.phone!.trim(),
                ]),
              ),
              pw.SizedBox(width: 24),
              pw.Expanded(child: _detailsBlock('DELIVERY ADDRESS', [address])),
            ],
          ),
          pw.SizedBox(height: 28),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Product',
              'Variant',
              'Qty',
              'Unit price',
              'Line total',
            ],
            data: order.items.map((item) {
              final variant =
                  [item.variantDetails?.color, item.variantDetails?.size]
                      .whereType<String>()
                      .where((value) => value.isNotEmpty)
                      .join(' / ');
              return [
                item.product.name,
                variant.isEmpty ? '-' : variant,
                item.quantity.toString(),
                _money(item.priceAtPurchase),
                _money(item.lineTotal),
              ];
            }).toList(),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey900,
            ),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
            ),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 8,
            ),
            cellAlignments: const {
              2: pw.Alignment.center,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
            },
          ),
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.SizedBox(
              width: 240,
              child: pw.Column(
                children: [
                  _totalRow('Subtotal', order.subtotal),
                  _totalRow('Shipping', order.shippingCost),
                  if (order.freeShippingCouponCode != null)
                    _textRow(
                      'Free-shipping code',
                      order.freeShippingCouponCode!,
                    ),
                  pw.Divider(color: PdfColors.blueGrey300),
                  _totalRow('Total', order.total, bold: true),
                ],
              ),
            ),
          ),
          pw.SizedBox(height: 28),
          pw.Text(
            'All amounts are in Qatari riyals (QAR).',
            style: const pw.TextStyle(
              fontSize: 9,
              color: PdfColors.blueGrey600,
            ),
          ),
        ],
      ),
    );

    return document.save();
  }

  static pw.Widget _detailsBlock(String title, List<String> lines) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 9,
            color: PdfColors.blueGrey600,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 6),
        ...lines.map(
          (line) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Text(line, style: const pw.TextStyle(fontSize: 10)),
          ),
        ),
      ],
    );
  }

  static pw.Widget _totalRow(String label, double amount, {bool bold = false}) {
    return _textRow(label, _money(amount), bold: bold);
  }

  static pw.Widget _textRow(String label, String value, {bool bold = false}) {
    final style = pw.TextStyle(
      fontSize: bold ? 12 : 10,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: style),
          pw.Text(value, style: style),
        ],
      ),
    );
  }

  static String _money(double amount) => '${amount.toStringAsFixed(2)} QAR';
}
