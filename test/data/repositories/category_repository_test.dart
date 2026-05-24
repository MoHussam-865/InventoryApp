import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/repositories/category_repository_impl.dart';
import 'package:inventory_app/data/repositories/i_category_repository.dart';

void main() {
  late AppDatabase db;
  late ICategoryRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    repo = CategoryRepositoryImpl(db.categoriesDao, db.productsDao);
  });

  tearDown(() => db.close());

  // ── create ────────────────────────────────────────────────────────────────

  group('create', () {
    test('creates a root category and returns a positive id', () async {
      final id = await repo.create(name: 'Electronics');
      expect(id, isPositive);
    });

    test('creates a nested subcategory', () async {
      final parentId = await repo.create(name: 'Electronics');
      final childId = await repo.create(name: 'Laptops', parentId: parentId);
      expect(childId, isPositive);
      expect(childId, isNot(equals(parentId)));
    });

    test('throws ValidationException for blank name', () async {
      await expectLater(
        () => repo.create(name: '   '),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  // ── rename ────────────────────────────────────────────────────────────────

  group('rename', () {
    test('renames an existing category', () async {
      final id = await repo.create(name: 'Clothing');
      await repo.rename(id, name: 'Apparel');
      final updated = await repo.fetchById(id);
      expect(updated?.name, 'Apparel');
    });

    test('throws ValidationException for blank name', () async {
      final id = await repo.create(name: 'Clothing');
      await expectLater(
        () => repo.rename(id, name: ''),
        throwsA(isA<ValidationException>()),
      );
    });

    test('throws NotFoundException for unknown id', () async {
      await expectLater(
        () => repo.rename(9999, name: 'New Name'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  // ── fetchChildren ─────────────────────────────────────────────────────────

  group('fetchChildren', () {
    test('returns root categories when parentId is null', () async {
      await repo.create(name: 'A');
      await repo.create(name: 'B');
      final roots = await repo.fetchChildren(null);
      expect(roots.map((c) => c.name), containsAll(['A', 'B']));
    });

    test('returns only direct children of the given parent', () async {
      final parentId = await repo.create(name: 'Parent');
      final childId = await repo.create(name: 'Child', parentId: parentId);
      await repo.create(name: 'Other Root');

      final children = await repo.fetchChildren(parentId);
      expect(children.length, 1);
      expect(children.first.id, childId);
    });

    test('excludes soft-deleted categories by default', () async {
      final id = await repo.create(name: 'ToDelete');
      await repo.softDelete(id);
      final roots = await repo.fetchChildren(null);
      expect(roots.where((c) => c.id == id), isEmpty);
    });
  });

  // ── softDelete / restore ──────────────────────────────────────────────────

  group('softDelete', () {
    test('soft-deletes a leaf category', () async {
      final id = await repo.create(name: 'ToArchive');
      await repo.softDelete(id);
      final found = await repo.fetchById(id);
      expect(found?.isActive, false);
    });

    test(
      'throws ValidationException when category has active subcategories',
      () async {
        final parentId = await repo.create(name: 'Parent');
        await repo.create(name: 'Child', parentId: parentId);

        await expectLater(
          () => repo.softDelete(parentId),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test('allows delete after subcategory is itself soft-deleted', () async {
      final parentId = await repo.create(name: 'Parent');
      final childId = await repo.create(name: 'Child', parentId: parentId);

      await repo.softDelete(childId);
      // Should not throw now.
      await repo.softDelete(parentId);

      final parent = await repo.fetchById(parentId);
      expect(parent?.isActive, false);
    });
  });

  group('restore', () {
    test('restores a soft-deleted category', () async {
      final id = await repo.create(name: 'Archived');
      await repo.softDelete(id);
      await repo.restore(id);
      final found = await repo.fetchById(id);
      expect(found?.isActive, true);
    });
  });

  // ── watchAll ──────────────────────────────────────────────────────────────

  group('watchAll', () {
    test('stream emits active categories only by default', () async {
      final id1 = await repo.create(name: 'Active');
      final id2 = await repo.create(name: 'Inactive');
      await repo.softDelete(id2);

      final list = await repo.watchAll().first;
      expect(list.map((c) => c.id), contains(id1));
      expect(list.map((c) => c.id), isNot(contains(id2)));
    });

    test('stream emits all categories when includeInactive is true', () async {
      final id1 = await repo.create(name: 'Active');
      final id2 = await repo.create(name: 'Inactive');
      await repo.softDelete(id2);

      final list = await repo.watchAll(includeInactive: true).first;
      expect(list.map((c) => c.id), containsAll([id1, id2]));
    });
  });
}
