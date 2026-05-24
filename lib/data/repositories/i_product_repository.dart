import 'package:inventory_app/data/database/app_database.dart';

/// Abstract contract for product persistence.
abstract class IProductRepository {
  /// Reactive stream of all products, ordered by name.
  ///
  /// Set [includeInactive] to true to include soft-deleted products.
  Stream<List<Product>> watchAll({bool includeInactive = false});

  /// Reactive stream of products filtered by [categoryId].
  Stream<List<Product>> watchByCategory(
    int categoryId, {
    bool includeInactive = false,
  });

  /// Returns a single product by [id], or null if it does not exist.
  Future<Product?> fetchById(int id);

  /// Full-text name search; returns active matches by default.
  Future<List<Product>> search(String query, {bool includeInactive = false});

  /// Creates a new product and returns the generated id.
  ///
  /// Throws [ValidationException] for invalid field values.
  Future<int> create({
    required String name,
    required double price,
    required int stockQuantity,
    int? categoryId,
  });

  /// Updates an existing product's mutable fields.
  ///
  /// Throws [ValidationException] for invalid field values.
  /// Throws [NotFoundException] if [id] does not exist.
  Future<void> updateProduct({
    required int id,
    required String name,
    required double price,
    required int stockQuantity,
    int? categoryId,
  });

  /// Archives the product identified by [id] (soft-delete).
  Future<void> softDelete(int id);

  /// Restores a previously soft-deleted product.
  Future<void> restore(int id);
}
