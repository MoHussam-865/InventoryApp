import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/providers/database_providers.dart';
import 'package:inventory_app/data/repositories/invoice_repository_impl.dart';
import 'package:inventory_app/data/repositories/product_repository_impl.dart';
import 'package:inventory_app/data/repositories/new_invoice_item.dart';
import 'package:inventory_app/features/invoices/viewmodels/invoice_list_notifier.dart';

// ── Test harness ──────────────────────────────────────────────────────────────

({ProviderContainer container, AppDatabase db}) buildTestContainer() {
  final db = AppDatabase.forTesting(
    NativeDatabase.memory(
      setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
    ),
  );

  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      productRepositoryProvider.overrideWith(
        (ref) => ProductRepositoryImpl(db.productsDao),
      ),
      invoiceRepositoryProvider.overrideWith(
        (ref) => InvoiceRepositoryImpl(db, db.invoicesDao, db.productsDao),
      ),
    ],
  );

  return (container: container, db: db);
}

/// Seeds a product via the repository and returns the full [Product] object.
Future<Product> seedProduct(
  ProviderContainer container, {
  String name = 'Product',
  double price = 10.0,
  int stock = 20,
}) async {
  final repo = container.read(productRepositoryProvider);
  final id = await repo.create(name: name, price: price, stockQuantity: stock);
  return (await repo.fetchById(id))!;
}

/// Creates an invoice via the repository and returns it.
Future<Invoice> seedInvoice(
  ProviderContainer container, {
  String? clientName,
  required List<NewInvoiceItem> items,
}) {
  return container
      .read(invoiceRepositoryProvider)
      .checkout(clientName: clientName, items: items);
}

void main() {
  late ProviderContainer container;
  late AppDatabase db;

  setUp(() {
    final env = buildTestContainer();
    container = env.container;
    db = env.db;
    addTearDown(container.dispose);
    addTearDown(db.close);
  });

  Future<List<Invoice>> readInvoices() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return container.read(invoiceListNotifierProvider.future);
  }

  // ── InvoiceListNotifier ───────────────────────────────────────────────────

  group('InvoiceListNotifier', () {
    test('initially returns empty list when no invoices exist', () async {
      final invoices = await readInvoices();
      expect(invoices, isEmpty);
    });

    test('streams a newly created invoice', () async {
      final p = await seedProduct(container);
      await seedInvoice(
        container,
        clientName: 'Bob',
        items: [
          NewInvoiceItem(
            productId: p.id,
            productName: p.name,
            unitPrice: p.price,
            quantity: 1,
          ),
        ],
      );

      final invoices = await readInvoices();
      expect(invoices, hasLength(1));
      expect(invoices.first.clientName, equals('Bob'));
    });

    test('returns invoices newest first', () async {
      final p = await seedProduct(container);

      await seedInvoice(
        container,
        items: [
          NewInvoiceItem(
            productId: p.id,
            productName: p.name,
            unitPrice: p.price,
            quantity: 1,
          ),
        ],
      );
      await seedInvoice(
        container,
        clientName: 'Alice',
        items: [
          NewInvoiceItem(
            productId: p.id,
            productName: p.name,
            unitPrice: p.price,
            quantity: 1,
          ),
        ],
      );

      final invoices = await readInvoices();
      expect(invoices.length, equals(2));
      // Drift watchAll sorts by date DESC → latest (id=2) first.
      expect(invoices.first.id, greaterThan(invoices.last.id));
    });
  });

  // ── selectedInvoiceIdProvider ─────────────────────────────────────────────

  group('selectedInvoiceIdProvider', () {
    test('defaults to null', () {
      expect(container.read(selectedInvoiceIdProvider), isNull);
    });

    test('can be set to an invoice id', () async {
      final p = await seedProduct(container);
      final inv = await seedInvoice(
        container,
        items: [
          NewInvoiceItem(
            productId: p.id,
            productName: p.name,
            unitPrice: p.price,
            quantity: 2,
          ),
        ],
      );

      container.read(selectedInvoiceIdProvider.notifier).state = inv.id;
      expect(container.read(selectedInvoiceIdProvider), equals(inv.id));
    });
  });

  // ── selectedInvoiceItemsProvider ──────────────────────────────────────────

  group('selectedInvoiceItemsProvider', () {
    test('returns empty list when no invoice is selected', () async {
      final items = await container.read(selectedInvoiceItemsProvider.future);
      expect(items, isEmpty);
    });

    test('returns line items for the selected invoice', () async {
      final p = await seedProduct(container, name: 'Widget', price: 5.0, stock: 10);
      final inv = await seedInvoice(
        container,
        items: [
          NewInvoiceItem(
            productId: p.id,
            productName: p.name,
            unitPrice: p.price,
            quantity: 3,
          ),
        ],
      );

      container.read(selectedInvoiceIdProvider.notifier).state = inv.id;
      // Allow provider to react to the state change.
      await Future.delayed(const Duration(milliseconds: 20));

      final items = await container.read(selectedInvoiceItemsProvider.future);
      expect(items, hasLength(1));
      expect(items.first.productName, equals('Widget'));
      expect(items.first.quantity, equals(3));
      expect(items.first.unitPrice, closeTo(5.0, 0.001));
      expect(items.first.subTotal, closeTo(15.0, 0.001));
    });
  });
}
