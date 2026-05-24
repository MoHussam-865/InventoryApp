import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/repositories/i_product_repository.dart';
import 'package:inventory_app/data/repositories/product_repository_impl.dart';

void main() {
  late AppDatabase db;
  late IProductRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    repo = ProductRepositoryImpl(db.productsDao);
  });

  tearDown(() => db.close());

  // ── create ────────────────────────────────────────────────────────────────

  group('create', () {
    test('creates a product and returns a positive id', () async {
      final id = await repo.create(
        name: 'Widget',
        price: 9.99,
        stockQuantity: 100,
      );
      expect(id, isPositive);
    });

    test('created product is retrievable by id', () async {
      final id = await repo.create(
        name: 'Gadget',
        price: 49.99,
        stockQuantity: 50,
      );
      final product = await repo.fetchById(id);
      expect(product?.name, 'Gadget');
      expect(product?.price, closeTo(49.99, 0.001));
      expect(product?.stockQuantity, 50);
      expect(product?.isActive, true);
    });

    test('throws ValidationException for blank name', () async {
      await expectLater(
        () => repo.create(name: '', price: 10.0, stockQuantity: 5),
        throwsA(isA<ValidationException>()),
      );
    });

    test('throws ValidationException for negative price', () async {
      await expectLater(
        () => repo.create(name: 'Bad', price: -1.0, stockQuantity: 5),
        throwsA(isA<ValidationException>()),
      );
    });

    test('throws ValidationException for negative stock', () async {
      await expectLater(
        () => repo.create(name: 'Bad', price: 1.0, stockQuantity: -1),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  // ── updateProduct ─────────────────────────────────────────────────────────

  group('updateProduct', () {
    test('updates mutable fields correctly', () async {
      final id = await repo.create(
        name: 'Old Name',
        price: 5.0,
        stockQuantity: 10,
      );
      await repo.updateProduct(
        id: id,
        name: 'New Name',
        price: 7.5,
        stockQuantity: 20,
      );
      final updated = await repo.fetchById(id);
      expect(updated?.name, 'New Name');
      expect(updated?.price, closeTo(7.5, 0.001));
      expect(updated?.stockQuantity, 20);
    });

    test('throws NotFoundException for unknown id', () async {
      await expectLater(
        () => repo.updateProduct(
          id: 9999,
          name: 'X',
          price: 1.0,
          stockQuantity: 1,
        ),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  // ── softDelete / restore ──────────────────────────────────────────────────

  group('softDelete', () {
    test('marks product as inactive', () async {
      final id = await repo.create(
        name: 'ToDelete',
        price: 1.0,
        stockQuantity: 1,
      );
      await repo.softDelete(id);
      final product = await repo.fetchById(id);
      expect(product?.isActive, false);
    });
  });

  group('restore', () {
    test('re-activates a soft-deleted product', () async {
      final id = await repo.create(
        name: 'Archived',
        price: 1.0,
        stockQuantity: 1,
      );
      await repo.softDelete(id);
      await repo.restore(id);
      final product = await repo.fetchById(id);
      expect(product?.isActive, true);
    });
  });

  // ── search ────────────────────────────────────────────────────────────────

  group('search', () {
    test('returns products matching a partial name', () async {
      await repo.create(
        name: 'Mechanical Keyboard',
        price: 80.0,
        stockQuantity: 5,
      );
      await repo.create(name: 'Gaming Mouse', price: 40.0, stockQuantity: 10);

      final results = await repo.search('Keyboard');
      expect(results.length, 1);
      expect(results.first.name, 'Mechanical Keyboard');
    });

    test('excludes inactive products by default', () async {
      final id = await repo.create(
        name: 'Hidden',
        price: 5.0,
        stockQuantity: 1,
      );
      await repo.softDelete(id);

      final results = await repo.search('Hidden');
      expect(results, isEmpty);
    });
  });

  // ── watchAll ──────────────────────────────────────────────────────────────

  group('watchAll', () {
    test('stream emits only active products by default', () async {
      final active = await repo.create(
        name: 'Active',
        price: 1.0,
        stockQuantity: 1,
      );
      final archived = await repo.create(
        name: 'Archived',
        price: 1.0,
        stockQuantity: 1,
      );
      await repo.softDelete(archived);

      final list = await repo.watchAll().first;
      expect(list.map((p) => p.id), contains(active));
      expect(list.map((p) => p.id), isNot(contains(archived)));
    });
  });
}
