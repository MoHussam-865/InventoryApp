import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/providers/database_providers.dart';
import 'package:inventory_app/data/repositories/category_repository_impl.dart';
import 'package:inventory_app/data/repositories/product_repository_impl.dart';
import 'package:inventory_app/features/inventory/viewmodels/product_list_notifier.dart';

({ProviderContainer container, AppDatabase db}) buildTestContainer() {
  final db = AppDatabase.forTesting(
    NativeDatabase.memory(
      setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
    ),
  );

  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      categoryRepositoryProvider.overrideWith(
        (ref) => CategoryRepositoryImpl(db.categoriesDao, db.productsDao),
      ),
      productRepositoryProvider.overrideWith(
        (ref) => ProductRepositoryImpl(db.productsDao),
      ),
    ],
  );

  return (container: container, db: db);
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

  Future<List<Product>> readProducts() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return container.read(productListNotifierProvider.future);
  }

  // ── create ───────────────────────────────────────────────────────────────

  group('ProductListNotifier.create', () {
    test('creates a product and it appears in the list', () async {
      final notifier = container.read(productListNotifierProvider.notifier);
      await notifier.create(name: 'Widget A', price: 9.99, stockQuantity: 100);

      final products = await readProducts();
      expect(products.any((p) => p.name == 'Widget A'), isTrue);
    });

    test('creates a product attached to a category', () async {
      // Seed a category directly via the repo.
      final catId = await container
          .read(categoryRepositoryProvider)
          .create(name: 'Gadgets');

      final notifier = container.read(productListNotifierProvider.notifier);
      await notifier.create(
        name: 'Gadget X',
        price: 49.00,
        stockQuantity: 10,
        categoryId: catId,
      );

      final products = await readProducts();
      final p = products.firstWhere((p) => p.name == 'Gadget X');
      expect(p.categoryId, equals(catId));
    });

    test('throws ValidationException for blank name', () async {
      final notifier = container.read(productListNotifierProvider.notifier);
      await expectLater(
        () => notifier.create(name: '', price: 1.0, stockQuantity: 1),
        throwsA(isA<ValidationException>()),
      );
    });

    test('throws ValidationException for negative price', () async {
      final notifier = container.read(productListNotifierProvider.notifier);
      await expectLater(
        () => notifier.create(name: 'Bad', price: -1.0, stockQuantity: 1),
        throwsA(isA<ValidationException>()),
      );
    });

    test('throws ValidationException for negative stock', () async {
      final notifier = container.read(productListNotifierProvider.notifier);
      await expectLater(
        () => notifier.create(name: 'Bad', price: 1.0, stockQuantity: -5),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  // ── update ───────────────────────────────────────────────────────────────

  group('ProductListNotifier.update', () {
    test('updates an existing product fields', () async {
      final notifier = container.read(productListNotifierProvider.notifier);
      await notifier.create(name: 'Original', price: 5.00, stockQuantity: 10);
      final products = await readProducts();
      final original = products.firstWhere((p) => p.name == 'Original');

      await notifier.updateProduct(
        id: original.id,
        name: 'Updated',
        price: 7.50,
        stockQuantity: 20,
      );

      final updated = await readProducts();
      final p = updated.firstWhere((p) => p.id == original.id);
      expect(p.name, 'Updated');
      expect(p.price, 7.50);
      expect(p.stockQuantity, 20);
    });

    test('throws NotFoundException for non-existent product id', () async {
      final notifier = container.read(productListNotifierProvider.notifier);
      await expectLater(
        () => notifier.updateProduct(
          id: 9999,
          name: 'Ghost',
          price: 1.0,
          stockQuantity: 0,
        ),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  // ── softDelete / restore ─────────────────────────────────────────────────

  group('ProductListNotifier.softDelete', () {
    test('archives a product so it disappears from default view', () async {
      final notifier = container.read(productListNotifierProvider.notifier);
      await notifier.create(name: 'ToArchive', price: 1.0, stockQuantity: 1);
      final before = await readProducts();
      final p = before.firstWhere((p) => p.name == 'ToArchive');

      await notifier.softDelete(p.id);

      final after = await readProducts();
      expect(after.any((p2) => p2.id == p.id), isFalse);
    });

    test('archived product appears when showArchived is enabled', () async {
      final notifier = container.read(productListNotifierProvider.notifier);
      await notifier.create(name: 'Hidden', price: 1.0, stockQuantity: 1);
      final before = await readProducts();
      final p = before.firstWhere((p) => p.name == 'Hidden');
      await notifier.softDelete(p.id);

      container.read(showArchivedProductsProvider.notifier).state = true;

      final withArchived = await container.read(
        productListNotifierProvider.future,
      );
      expect(withArchived.any((p2) => p2.id == p.id), isTrue);
    });
  });

  group('ProductListNotifier.restore', () {
    test('restores an archived product', () async {
      final notifier = container.read(productListNotifierProvider.notifier);
      await notifier.create(name: 'Archived', price: 1.0, stockQuantity: 1);
      final before = await readProducts();
      final p = before.firstWhere((p) => p.name == 'Archived');
      await notifier.softDelete(p.id);
      await notifier.restore(p.id);

      final after = await readProducts();
      expect(after.any((p2) => p2.id == p.id && p2.isActive), isTrue);
    });
  });

  // ── category filter ───────────────────────────────────────────────────────

  group('ProductListNotifier category filter', () {
    test('filters products by selected category', () async {
      final catId = await container
          .read(categoryRepositoryProvider)
          .create(name: 'Electronics');

      final notifier = container.read(productListNotifierProvider.notifier);
      await notifier.create(
        name: 'Laptop',
        price: 999.0,
        stockQuantity: 5,
        categoryId: catId,
      );
      await notifier.create(name: 'Shirt', price: 20.0, stockQuantity: 50);

      // Apply category filter.
      container.read(selectedCategoryIdProvider.notifier).state = catId;

      final filtered = await container.read(productListNotifierProvider.future);
      expect(filtered.every((p) => p.categoryId == catId), isTrue);
      expect(filtered.any((p) => p.name == 'Shirt'), isFalse);
    });

    test('shows all products when no category is selected', () async {
      final catId = await container
          .read(categoryRepositoryProvider)
          .create(name: 'Cat A');

      final notifier = container.read(productListNotifierProvider.notifier);
      await notifier.create(
        name: 'Product A',
        price: 1.0,
        stockQuantity: 1,
        categoryId: catId,
      );
      await notifier.create(name: 'Product B', price: 2.0, stockQuantity: 2);

      // Ensure no filter is active.
      container.read(selectedCategoryIdProvider.notifier).state = null;

      final all = await readProducts();
      expect(all.length, greaterThanOrEqualTo(2));
    });
  });
}
