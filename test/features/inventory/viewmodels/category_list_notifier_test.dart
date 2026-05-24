import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/providers/database_providers.dart';
import 'package:inventory_app/data/repositories/category_repository_impl.dart';
import 'package:inventory_app/features/inventory/viewmodels/category_list_notifier.dart';

/// Builds a [ProviderContainer] wired to an in-memory [AppDatabase].
///
/// Returns both the container and the database so each test can seed data
/// and verify persistence independently.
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

  // Helper: pump the event queue so Drift's change notifications can fire,
  // then read the settled notifier state.
  Future<List<Category>> readCategories() async {
    // Two rounds ensure Drift's stream update and the notifier's listener
    // both get a chance to run.
    await Future.delayed(const Duration(milliseconds: 50));
    return container.read(categoryListNotifierProvider.future);
  }

  // ── create ───────────────────────────────────────────────────────────────

  group('CategoryListNotifier.create', () {
    test('creates a root category and it appears in the list', () async {
      final notifier = container.read(categoryListNotifierProvider.notifier);
      await notifier.create(name: 'Electronics');

      final cats = await readCategories();
      expect(cats.any((c) => c.name == 'Electronics'), isTrue);
    });

    test('creates a nested subcategory', () async {
      final notifier = container.read(categoryListNotifierProvider.notifier);
      await notifier.create(name: 'Electronics');

      final all = await readCategories();
      final parent = all.firstWhere((c) => c.name == 'Electronics');

      await notifier.create(name: 'Laptops', parentId: parent.id);

      final updated = await readCategories();
      final child = updated.firstWhere((c) => c.name == 'Laptops');
      expect(child.parentId, equals(parent.id));
    });

    test('throws ValidationException for blank name', () async {
      final notifier = container.read(categoryListNotifierProvider.notifier);
      await expectLater(
        () => notifier.create(name: '   '),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  // ── rename ───────────────────────────────────────────────────────────────

  group('CategoryListNotifier.rename', () {
    test('renames an existing category', () async {
      final notifier = container.read(categoryListNotifierProvider.notifier);
      await notifier.create(name: 'OldName');

      final before = await readCategories();
      final cat = before.firstWhere((c) => c.name == 'OldName');

      await notifier.rename(cat.id, name: 'NewName');

      final after = await readCategories();
      expect(after.any((c) => c.name == 'NewName'), isTrue);
      expect(after.any((c) => c.name == 'OldName'), isFalse);
    });

    test('throws ValidationException for blank new name', () async {
      final notifier = container.read(categoryListNotifierProvider.notifier);
      await notifier.create(name: 'Category');
      final cats = await readCategories();
      final id = cats.first.id;

      await expectLater(
        () => notifier.rename(id, name: ''),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  // ── softDelete / restore ─────────────────────────────────────────────────

  group('CategoryListNotifier.softDelete', () {
    test('archives a category with no dependents', () async {
      final notifier = container.read(categoryListNotifierProvider.notifier);
      await notifier.create(name: 'ToArchive');

      final before = await readCategories();
      final cat = before.firstWhere((c) => c.name == 'ToArchive');

      await notifier.softDelete(cat.id);

      // Default view excludes inactive – category should be gone.
      final after = await readCategories();
      expect(after.any((c) => c.id == cat.id), isFalse);
    });

    test('archived category appears when showArchived is true', () async {
      final notifier = container.read(categoryListNotifierProvider.notifier);
      await notifier.create(name: 'Hidden');

      final before = await readCategories();
      final cat = before.firstWhere((c) => c.name == 'Hidden');
      await notifier.softDelete(cat.id);

      // Toggle show-archived.
      container.read(showArchivedCategoriesProvider.notifier).state = true;

      final withArchived = await container.read(
        categoryListNotifierProvider.future,
      );
      expect(withArchived.any((c) => c.id == cat.id), isTrue);
    });

    test('blocks archive when category has active subcategories', () async {
      final notifier = container.read(categoryListNotifierProvider.notifier);
      await notifier.create(name: 'Parent');
      final cats = await readCategories();
      final parent = cats.firstWhere((c) => c.name == 'Parent');
      await notifier.create(name: 'Child', parentId: parent.id);

      await expectLater(
        () => notifier.softDelete(parent.id),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('CategoryListNotifier.restore', () {
    test('restores a previously archived category', () async {
      final notifier = container.read(categoryListNotifierProvider.notifier);
      await notifier.create(name: 'Restorable');

      final before = await readCategories();
      final cat = before.firstWhere((c) => c.name == 'Restorable');
      await notifier.softDelete(cat.id);

      await notifier.restore(cat.id);

      final after = await readCategories();
      expect(after.any((c) => c.id == cat.id && c.isActive), isTrue);
    });
  });
}
