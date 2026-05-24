import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/providers/database_providers.dart';
import 'package:inventory_app/data/repositories/invoice_repository_impl.dart';
import 'package:inventory_app/data/repositories/product_repository_impl.dart';
import 'package:inventory_app/features/pos/viewmodels/pos_notifier.dart';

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
  String name = 'Widget',
  double price = 10.0,
  int stock = 5,
}) async {
  final repo = container.read(productRepositoryProvider);
  final id = await repo.create(name: name, price: price, stockQuantity: stock);
  return (await repo.fetchById(id))!;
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


  // ── addToCart ─────────────────────────────────────────────────────────────

  group('PosNotifier.addToCart', () {
    test('adds a product to an empty cart', () async {
      final p = await seedProduct(container, name: 'Apple', price: 1.5, stock: 10);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);

      final state = container.read(posNotifierProvider);
      expect(state.cartItems.length, equals(1));
      expect(state.cartItems.first.productName, equals('Apple'));
      expect(state.cartItems.first.quantity, equals(1));
      expect(state.cartItems.first.unitPrice, closeTo(1.5, 0.001));
    });

    test('increments quantity on second add of same product', () async {
      final p = await seedProduct(container, stock: 10);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      notifier.addToCart(p);

      final state = container.read(posNotifierProvider);
      expect(state.cartItems.length, equals(1));
      expect(state.cartItems.first.quantity, equals(2));
    });

    test('does not exceed availableStock', () async {
      final p = await seedProduct(container, stock: 2);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      notifier.addToCart(p);
      notifier.addToCart(p); // third tap — should be ignored

      expect(container.read(posNotifierProvider).cartItems.first.quantity, equals(2));
    });

    test('ignores products with zero stock', () async {
      final p = await seedProduct(container, stock: 0);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);

      expect(container.read(posNotifierProvider).cartItems, isEmpty);
    });
  });

  // ── removeFromCart ────────────────────────────────────────────────────────

  group('PosNotifier.removeFromCart', () {
    test('removes the item from the cart', () async {
      final p = await seedProduct(container, stock: 5);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      expect(container.read(posNotifierProvider).cartItems, hasLength(1));

      notifier.removeFromCart(p.id);
      expect(container.read(posNotifierProvider).cartItems, isEmpty);
    });

    test('removing a non-existent id is a no-op', () async {
      final p = await seedProduct(container, stock: 5);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      notifier.removeFromCart(9999);

      expect(container.read(posNotifierProvider).cartItems, hasLength(1));
    });
  });

  // ── updateQuantity ────────────────────────────────────────────────────────

  group('PosNotifier.updateQuantity', () {
    test('changes quantity to the given value', () async {
      final p = await seedProduct(container, stock: 10);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      notifier.updateQuantity(p.id, 4);

      expect(container.read(posNotifierProvider).cartItems.first.quantity,
          equals(4));
    });

    test('clamps quantity to availableStock', () async {
      final p = await seedProduct(container, stock: 3);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      notifier.updateQuantity(p.id, 99);

      expect(container.read(posNotifierProvider).cartItems.first.quantity,
          equals(3));
    });

    test('removes item when quantity is set to 0', () async {
      final p = await seedProduct(container, stock: 5);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      notifier.updateQuantity(p.id, 0);

      expect(container.read(posNotifierProvider).cartItems, isEmpty);
    });
  });

  // ── clearCart ─────────────────────────────────────────────────────────────

  group('PosNotifier.clearCart', () {
    test('empties the cart and resets state', () async {
      final p = await seedProduct(container, stock: 5);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      notifier.clearCart();

      final state = container.read(posNotifierProvider);
      expect(state.cartItems, isEmpty);
      expect(state.error, isNull);
      expect(state.lastInvoiceId, isNull);
    });
  });

  // ── PosState.total ────────────────────────────────────────────────────────

  group('PosState.total', () {
    test('correctly sums sub-totals for multiple items', () async {
      final a = await seedProduct(container, name: 'A', price: 1.5, stock: 10);
      final b = await seedProduct(container, name: 'B', price: 2.25, stock: 10);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(a);
      notifier.addToCart(a); // qty 2 → sub 3.00
      notifier.addToCart(b); // qty 1 → sub 2.25

      expect(container.read(posNotifierProvider).total, closeTo(5.25, 0.001));
    });
  });

  // ── checkout ──────────────────────────────────────────────────────────────

  group('PosNotifier.checkout', () {
    test('creates invoice with correct total and clears cart', () async {
      final p = await seedProduct(container, price: 5.0, stock: 10);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      notifier.addToCart(p); // qty 2 → total 10.00

      await notifier.checkout(clientName: 'Alice');

      final state = container.read(posNotifierProvider);
      expect(state.cartItems, isEmpty);
      expect(state.lastInvoiceId, isNotNull);
      expect(state.error, isNull);

      final invoice = await db.invoicesDao.findById(state.lastInvoiceId!);
      expect(invoice, isNotNull);
      expect(invoice!.totalAmount, closeTo(10.0, 0.001));
      expect(invoice.clientName, equals('Alice'));
    });

    test('deducts stock atomically on successful checkout', () async {
      final p = await seedProduct(container, stock: 10);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      notifier.addToCart(p); // qty 2

      await notifier.checkout();

      final updated = await db.productsDao.findById(p.id);
      expect(updated!.stockQuantity, equals(8));
    });

    test('sets error and preserves cart when stock is insufficient', () async {
      // Seed product with stock=2, add qty=2 to cart.
      final p = await seedProduct(container, stock: 2);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      notifier.addToCart(p); // qty 2

      // Reduce DB stock to 1 externally (simulates concurrent sale).
      await db.productsDao.decrementStock(p.id, 1); // stock now = 1

      // Checkout should fail because DB has 1 but cart wants 2.
      await notifier.checkout();

      final state = container.read(posNotifierProvider);
      expect(state.error, isNotNull);
      expect(state.cartItems, hasLength(1)); // cart preserved for retry
      expect(state.lastInvoiceId, isNull);
    });

    test('checkout with empty cart is a no-op', () async {
      final notifier = container.read(posNotifierProvider.notifier);
      await notifier.checkout();

      final state = container.read(posNotifierProvider);
      expect(state.lastInvoiceId, isNull);
      expect(state.error, isNull);
    });

    test('blank client name is stored as null', () async {
      final p = await seedProduct(container, price: 3.0, stock: 10);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);

      await notifier.checkout(clientName: '   ');

      final state = container.read(posNotifierProvider);
      final invoice = await db.invoicesDao.findById(state.lastInvoiceId!);
      expect(invoice!.clientName, isNull);
    });
  });

  // ── acknowledgeSuccess ────────────────────────────────────────────────────

  group('PosNotifier.acknowledgeSuccess', () {
    test('resets state after a successful checkout', () async {
      final p = await seedProduct(container, price: 5.0, stock: 5);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);
      await notifier.checkout();

      expect(container.read(posNotifierProvider).lastInvoiceId, isNotNull);

      notifier.acknowledgeSuccess();
      final state = container.read(posNotifierProvider);
      expect(state.lastInvoiceId, isNull);
      expect(state.cartItems, isEmpty);
    });
  });

  // ── clearError ────────────────────────────────────────────────────────────

  group('PosNotifier.clearError', () {
    test('clears error without emptying the cart', () async {
      final p = await seedProduct(container, stock: 2);
      final notifier = container.read(posNotifierProvider.notifier);
      notifier.addToCart(p);

      // Force an insufficient-stock error.
      await db.productsDao.decrementStock(p.id, 2); // stock now = 0
      await notifier.checkout();
      expect(container.read(posNotifierProvider).error, isNotNull);

      notifier.clearError();
      final state = container.read(posNotifierProvider);
      expect(state.error, isNull);
      expect(state.cartItems, hasLength(1)); // cart still intact
    });
  });
}
