import 'package:drift/drift.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/database/daos/products_dao.dart';
import 'package:inventory_app/data/repositories/i_product_repository.dart';

/// Concrete implementation of [IProductRepository] backed by [ProductsDao].
final class ProductRepositoryImpl implements IProductRepository {
  ProductRepositoryImpl(this._productsDao);

  final ProductsDao _productsDao;

  // ── Reads ────────────────────────────────────────────────────────────────

  @override
  Stream<List<Product>> watchAll({bool includeInactive = false}) =>
      _productsDao.watchAll(includeInactive: includeInactive);

  @override
  Stream<List<Product>> watchByCategory(
    int categoryId, {
    bool includeInactive = false,
  }) => _productsDao.watchByCategory(
    categoryId,
    includeInactive: includeInactive,
  );

  @override
  Future<Product?> fetchById(int id) => _productsDao.findById(id);

  @override
  Future<List<Product>> search(String query, {bool includeInactive = false}) =>
      _productsDao.searchByName(query, includeInactive: includeInactive);

  // ── Writes ───────────────────────────────────────────────────────────────

  @override
  Future<int> create({
    required String name,
    required double price,
    required int stockQuantity,
    int? categoryId,
  }) async {
    _validate(name: name, price: price, stockQuantity: stockQuantity);
    try {
      return await _productsDao.insertOne(
        ProductsCompanion.insert(
          name: name.trim(),
          price: Value(price),
          stockQuantity: Value(stockQuantity),
          categoryId: Value(categoryId),
        ),
      );
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      throw DatabaseException('$e');
    }
  }

  @override
  Future<void> updateProduct({
    required int id,
    required String name,
    required double price,
    required int stockQuantity,
    int? categoryId,
  }) async {
    _validate(name: name, price: price, stockQuantity: stockQuantity);
    final existing = await _productsDao.findById(id);
    if (existing == null) throw const NotFoundException();
    try {
      await _productsDao.replaceOne(
        existing
            .toCompanion(true)
            .copyWith(
              name: Value(name.trim()),
              price: Value(price),
              stockQuantity: Value(stockQuantity),
              categoryId: Value(categoryId),
            ),
      );
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      throw DatabaseException('$e');
    }
  }

  @override
  Future<void> softDelete(int id) async {
    try {
      await _productsDao.setActive(id, active: false);
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      throw DatabaseException('$e');
    }
  }

  @override
  Future<void> restore(int id) async {
    try {
      await _productsDao.setActive(id, active: true);
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      throw DatabaseException('$e');
    }
  }

  // ── Validation ───────────────────────────────────────────────────────────

  void _validate({
    required String name,
    required double price,
    required int stockQuantity,
  }) {
    if (name.trim().isEmpty) {
      throw const ValidationException(
        code: 'validationRequired',
        message: 'Product name cannot be empty.',
      );
    }
    if (price < 0) {
      throw const ValidationException(
        code: 'validationNonNegative',
        message: 'Price cannot be negative.',
      );
    }
    if (stockQuantity < 0) {
      throw const ValidationException(
        code: 'validationNonNegative',
        message: 'Stock quantity cannot be negative.',
      );
    }
  }
}
