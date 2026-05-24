import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/invoices/viewmodels/invoice_list_notifier.dart';
import 'package:inventory_app/features/invoices/views/widgets/invoice_detail_panel.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

class _FakeInvoiceListNotifier extends InvoiceListNotifier {
  _FakeInvoiceListNotifier(this._invoices);

  final List<Invoice> _invoices;

  @override
  Future<List<Invoice>> build() async => _invoices;
}

Future<void> _pumpInvoiceDetail(
  WidgetTester tester, {
  required List<Invoice> invoices,
  required List<InvoiceItem> items,
  int? selectedInvoiceId,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        invoiceListNotifierProvider.overrideWith(
          () => _FakeInvoiceListNotifier(invoices),
        ),
        if (selectedInvoiceId != null)
          selectedInvoiceIdProvider.overrideWith((ref) => selectedInvoiceId),
        selectedInvoiceItemsProvider.overrideWith((ref) async => items),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: InvoiceDetailPanel()),
      ),
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows placeholder when no invoice is selected', (tester) async {
    await _pumpInvoiceDetail(tester, invoices: const [], items: const []);

    expect(find.text('Select an invoice to view details.'), findsOneWidget);
  });

  testWidgets('renders invoice details with print and save actions', (
    tester,
  ) async {
    final invoice = Invoice(
      id: 3,
      clientName: 'Alice',
      date: DateTime(2026, 5, 20),
      totalAmount: 30.0,
    );

    final item = InvoiceItem(
      id: 1,
      invoiceId: 3,
      productId: 10,
      productName: 'Keyboard',
      unitPrice: 15.0,
      quantity: 2,
      subTotal: 30.0,
    );

    await _pumpInvoiceDetail(
      tester,
      invoices: [invoice],
      items: [item],
      selectedInvoiceId: 3,
    );

    expect(find.text('Invoice #3'), findsOneWidget);
    expect(find.text('Print / Preview'), findsOneWidget);
    expect(find.text('Save as PDF'), findsOneWidget);
    expect(find.text('Keyboard'), findsOneWidget);
  });
}
