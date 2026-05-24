import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/invoices/services/invoice_pdf_service.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final service = InvoicePdfService();

  setUpAll(() async {
    await initializeDateFormatting('en');
  });

  final invoice = Invoice(
    id: 42,
    clientName: 'Alice',
    date: DateTime(2026, 5, 24),
    totalAmount: 30.5,
  );

  final items = <InvoiceItem>[
    const InvoiceItem(
      id: 1,
      invoiceId: 42,
      productId: 10,
      productName: 'Keyboard',
      unitPrice: 15.25,
      quantity: 2,
      subTotal: 30.5,
    ),
  ];

  test('generatePdf returns non-empty bytes', () async {
    final bytes = await service.generatePdf(invoice: invoice, items: items);

    expect(bytes, isNotEmpty);
    expect(bytes.length, greaterThan(500));
  });

  test('generatePdf accepts custom labels and returns bytes', () async {
    final bytes = await service.generatePdf(
      invoice: invoice,
      items: items,
      compress: false,
      invoiceNumberLabel: 'INVLBL',
      clientLabel: 'CLIENTLBL',
      dateLabel: 'DATELBL',
      productLabel: 'PRODLBL',
      quantityLabel: 'QTYLBL',
      unitPriceLabel: 'UPLBL',
      subtotalLabel: 'SUBLBL',
      totalLabel: 'TOTLBL',
    );

    expect(bytes, isNotEmpty);
    expect(bytes.length, greaterThan(500));
  });
}
