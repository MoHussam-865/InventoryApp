import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/repositories/i_invoice_repository.dart';
import 'package:inventory_app/data/repositories/i_product_repository.dart';
import 'package:inventory_app/data/repositories/invoice_repository_impl.dart';
import 'package:inventory_app/data/repositories/new_invoice_item.dart';
import 'package:inventory_app/data/repositories/product_repository_impl.dart';

void main() {
  late AppDatabase db;
  late IProductRepository productRepo;
  late IInvoiceRepository invoiceRepo;

  setUp(() {
    db = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    productRepo = ProductRepositoryImpl(db.productsDao);
    invoiceRepo = InvoiceRepositoryImpl(db, db.invoicesDao, db.productsDao);
  });

  tearDown(() => db.close());

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<int> seedProduct({
    String name = 'Test Product',
    double price = 10.0,
    int stock = 50,
  }) => productRepo.create(name: name, price: price, stockQuantity: stock);

  // ── checkout ──────────────────────────────────────────────────────────────

  group('checkout', () {
    test('creates an invoice and returns it with the correct total', () async {
      final productId = await seedProduct(price: 15.0, stock: 20);
      final product = await productRepo.fetchById(productId);

      final invoice = await invoiceRepo.checkout(
        clientName: 'Alice',
        items: [
          NewInvoiceItem(
            productId: productId,
            productName: product!.name,
            unitPrice: product.price,
            quantity: 2,
          ),
        ],
      );

      expect(invoice.clientName, 'Alice');
      expect(invoice.totalAmount, closeTo(30.0, 0.001));
    });

    test('decrements product stock by the purchased quantity', () async {
      final productId = await seedProduct(stock: 10);
      final product = await productRepo.fetchById(productId);

      await invoiceRepo.checkout(
        items: [
          NewInvoiceItem(
            productId: productId,
            productName: product!.name,
            unitPrice: product.price,
            quantity: 3,
          ),
        ],
      );

      final updated = await productRepo.fetchById(productId);
      expect(updated?.stockQuantity, 7);
    });

    test('persists line items with snapshot data', () async {
      final productId = await seedProduct(
        name: 'Snapshot Item',
        price: 5.0,
        stock: 5,
      );

      final invoice = await invoiceRepo.checkout(
        items: [
          NewInvoiceItem(
            productId: productId,
            productName: 'Snapshot Item',
            unitPrice: 5.0,
            quantity: 2,
          ),
        ],
      );

      final items = await invoiceRepo.fetchItems(invoice.id);
      expect(items.length, 1);
      expect(items.first.productName, 'Snapshot Item');
      expect(items.first.unitPrice, closeTo(5.0, 0.001));
      expect(items.first.quantity, 2);
      expect(items.first.subTotal, closeTo(10.0, 0.001));
    });

    test('throws InsufficientStockException when stock is exceeded', () async {
      final productId = await seedProduct(stock: 5);
      final product = await productRepo.fetchById(productId);

      await expectLater(
        () => invoiceRepo.checkout(
          items: [
            NewInvoiceItem(
              productId: productId,
              productName: product!.name,
              unitPrice: product.price,
              quantity: 10,
            ),
          ],
        ),
        throwsA(isA<InsufficientStockException>()),
      );
    });

    test(
      'rolls back stock on InsufficientStockException (multi-item cart)',
      () async {
        final id1 = await seedProduct(name: 'P1', stock: 10);
        final id2 = await seedProduct(name: 'P2', stock: 1);
        final p1 = await productRepo.fetchById(id1);
        final p2 = await productRepo.fetchById(id2);

        await expectLater(
          () => invoiceRepo.checkout(
            items: [
              NewInvoiceItem(
                productId: id1,
                productName: p1!.name,
                unitPrice: p1.price,
                quantity: 2,
              ),
              NewInvoiceItem(
                productId: id2,
                productName: p2!.name,
                unitPrice: p2.price,
                quantity: 5, // exceeds stock of 1
              ),
            ],
          ),
          throwsA(isA<InsufficientStockException>()),
        );

        // Stock of P1 must be unchanged because the transaction was rolled back.
        final updatedP1 = await productRepo.fetchById(id1);
        expect(updatedP1?.stockQuantity, 10);
      },
    );

    test('throws ValidationException for an empty cart', () async {
      await expectLater(
        () => invoiceRepo.checkout(items: []),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  // ── fetchItems ────────────────────────────────────────────────────────────

  group('fetchItems', () {
    test(
      'returns empty list for an invoice with no items (edge case)',
      () async {
        // The repo always writes items in checkout, but the DAO method is
        // tested here directly via a scenario that bypasses the repo.
        final items = await invoiceRepo.fetchItems(9999);
        expect(items, isEmpty);
      },
    );
  });

  // ── watchAll ──────────────────────────────────────────────────────────────

  group('watchAll', () {
    test('stream includes new invoices after checkout', () async {
      final productId = await seedProduct(stock: 100);
      final product = await productRepo.fetchById(productId);

      await invoiceRepo.checkout(
        items: [
          NewInvoiceItem(
            productId: productId,
            productName: product!.name,
            unitPrice: product.price,
            quantity: 1,
          ),
        ],
      );

      final all = await invoiceRepo.watchAll().first;
      expect(all.length, 1);
    });
  });

  // ── History integrity ─────────────────────────────────────────────────────

  group('history integrity', () {
    test(
      'invoice item retains product name snapshot after product is renamed',
      () async {
        final productId = await seedProduct(
          name: 'Original Name',
          price: 10.0,
          stock: 5,
        );
        final product = await productRepo.fetchById(productId);

        final invoice = await invoiceRepo.checkout(
          items: [
            NewInvoiceItem(
              productId: productId,
              productName: product!.name,
              unitPrice: product.price,
              quantity: 1,
            ),
          ],
        );

        // Rename the product after the invoice was created.
        await productRepo.updateProduct(
          id: productId,
          name: 'Renamed Product',
          price: 99.0,
          stockQuantity: 5,
        );

        // The stored invoice item must still show the original snapshot values.
        final items = await invoiceRepo.fetchItems(invoice.id);
        expect(items.first.productName, equals('Original Name'));
        expect(items.first.unitPrice, closeTo(10.0, 0.001));
      },
    );

    test(
      'invoice item retains product name snapshot after product is soft-deleted',
      () async {
        final productId = await seedProduct(
          name: 'Perishable Item',
          price: 5.0,
          stock: 10,
        );
        final product = await productRepo.fetchById(productId);

        final invoice = await invoiceRepo.checkout(
          items: [
            NewInvoiceItem(
              productId: productId,
              productName: product!.name,
              unitPrice: product.price,
              quantity: 2,
            ),
          ],
        );

        // Soft-delete the product after the invoice was created.
        await productRepo.softDelete(productId);

        // The invoice line item must be unaffected by the soft-delete.
        final items = await invoiceRepo.fetchItems(invoice.id);
        expect(items.first.productName, equals('Perishable Item'));
        expect(items.first.quantity, equals(2));
        expect(items.first.subTotal, closeTo(10.0, 0.001));
      },
    );
  });
}
