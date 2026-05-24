import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/categories_table.dart';

part 'categories_dao.g.dart';

/// Data-access object for the [Categories] table.
///
/// All queries are scoped to avoid deleted rows by default.
/// Callers pass [includeInactive: true] only when explicitly needed
/// (e.g. an admin restore screen).
@DriftAccessor(tables: [Categories])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  // ── Reads ────────────────────────────────────────────────────────────────

  /// Reactive stream of all categories, ordered by [name].
  Stream<List<Category>> watchAll({bool includeInactive = false}) {
    final query = select(categories)
      ..orderBy([(c) => OrderingTerm.asc(c.name)]);
    if (!includeInactive) {
      query.where((c) => c.isActive.equals(true));
    }
    return query.watch();
  }

  /// Returns a single category by [id], or null if not found.
  Future<Category?> findById(int id) =>
      (select(categories)..where((c) => c.id.equals(id))).getSingleOrNull();

  /// Returns direct children of [parentId].
  /// Pass null to get root categories (those with no parent).
  Future<List<Category>> findChildren(
    int? parentId, {
    bool includeInactive = false,
  }) {
    final query = select(categories)
      ..orderBy([(c) => OrderingTerm.asc(c.name)]);
    if (!includeInactive) {
      query.where((c) => c.isActive.equals(true));
    }
    if (parentId == null) {
      query.where((c) => c.parentId.isNull());
    } else {
      query.where((c) => c.parentId.equals(parentId));
    }
    return query.get();
  }

  /// Counts direct active subcategories of [parentId].
  /// Used to guard soft-delete: a category with active children cannot be
  /// archived.
  Future<int> countActiveChildren(int parentId) async {
    final countExpr = categories.id.count();
    final query = selectOnly(categories)
      ..addColumns([countExpr])
      ..where(
        categories.parentId.equals(parentId) & categories.isActive.equals(true),
      );
    final row = await query.getSingleOrNull();
    return row?.read(countExpr) ?? 0;
  }

  // ── Writes ───────────────────────────────────────────────────────────────

  /// Inserts a new category and returns the generated primary key.
  Future<int> insertOne(CategoriesCompanion entry) =>
      into(categories).insert(entry);

  /// Replaces an existing category row (full update by primary key).
  Future<void> replaceOne(CategoriesCompanion entry) =>
      (update(categories)).replace(entry);

  /// Toggles the soft-delete flag for [id].
  Future<void> setActive(int id, {required bool active}) =>
      (update(categories)..where((c) => c.id.equals(id))).write(
        CategoriesCompanion(isActive: Value(active)),
      );
}
