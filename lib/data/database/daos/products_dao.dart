import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/products_table.dart';

part 'products_dao.g.dart';

/// Data-access object for the [Products] table.
@DriftAccessor(tables: [Products])
class ProductsDao extends DatabaseAccessor<AppDatabase>
    with _$ProductsDaoMixin {
  ProductsDao(super.db);

  // ── Reads ────────────────────────────────────────────────────────────────

  /// Reactive stream of all products, ordered by [name].
  Stream<List<Product>> watchAll({bool includeInactive = false}) {
    final query = select(products)..orderBy([(p) => OrderingTerm.asc(p.name)]);
    if (!includeInactive) {
      query.where((p) => p.isActive.equals(true));
    }
    return query.watch();
  }

  /// Reactive stream of products belonging to a specific [categoryId].
  Stream<List<Product>> watchByCategory(
    int categoryId, {
    bool includeInactive = false,
  }) {
    final query = select(products)
      ..where((p) => p.categoryId.equals(categoryId))
      ..orderBy([(p) => OrderingTerm.asc(p.name)]);
    if (!includeInactive) {
      query.where((p) => p.isActive.equals(true));
    }
    return query.watch();
  }

  /// Returns a single product by [id], or null if not found.
  Future<Product?> findById(int id) =>
      (select(products)..where((p) => p.id.equals(id))).getSingleOrNull();

  /// Full-text name search using a SQL LIKE pattern.
  Future<List<Product>> searchByName(
    String query, {
    bool includeInactive = false,
  }) {
    final q = select(products)
      ..where((p) => p.name.like('%$query%'))
      ..orderBy([(p) => OrderingTerm.asc(p.name)]);
    if (!includeInactive) {
      q.where((p) => p.isActive.equals(true));
    }
    return q.get();
  }

  /// Counts active products in [categoryId].
  /// Used to guard category soft-delete.
  Future<int> countActiveByCategory(int categoryId) async {
    final countExpr = products.id.count();
    final query = selectOnly(products)
      ..addColumns([countExpr])
      ..where(
        products.categoryId.equalsNullable(categoryId) &
            products.isActive.equals(true),
      );
    final row = await query.getSingleOrNull();
    return row?.read(countExpr) ?? 0;
  }

  // ── Writes ───────────────────────────────────────────────────────────────

  /// Inserts a new product and returns the generated primary key.
  Future<int> insertOne(ProductsCompanion entry) =>
      into(products).insert(entry);

  /// Replaces an existing product row (full update by primary key).
  Future<void> replaceOne(ProductsCompanion entry) =>
      (update(products)).replace(entry);

  /// Toggles the soft-delete flag for [id].
  Future<void> setActive(int id, {required bool active}) =>
      (update(products)..where((p) => p.id.equals(id))).write(
        ProductsCompanion(isActive: Value(active)),
      );

  /// Atomically decrements [productId]'s stock by [amount].
  ///
  /// Must be called inside a transaction so that the pre-checkout stock
  /// validation and this write are an atomic unit.
  Future<void> decrementStock(int productId, int amount) => customUpdate(
    'UPDATE products SET stock_quantity = stock_quantity - ? WHERE id = ?',
    variables: [Variable.withInt(amount), Variable.withInt(productId)],
    updates: {products},
    updateKind: UpdateKind.update,
  );
}
