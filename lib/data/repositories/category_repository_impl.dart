import 'package:drift/drift.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/database/daos/categories_dao.dart';
import 'package:inventory_app/data/database/daos/products_dao.dart';
import 'package:inventory_app/data/repositories/i_category_repository.dart';

/// Concrete implementation of [ICategoryRepository] backed by Drift DAOs.
final class CategoryRepositoryImpl implements ICategoryRepository {
  CategoryRepositoryImpl(this._categoriesDao, this._productsDao);

  final CategoriesDao _categoriesDao;

  /// Injected to validate that a category has no active products before
  /// allowing a soft-delete.
  final ProductsDao _productsDao;

  // ── Reads ────────────────────────────────────────────────────────────────

  @override
  Stream<List<Category>> watchAll({bool includeInactive = false}) =>
      _categoriesDao.watchAll(includeInactive: includeInactive);

  @override
  Future<List<Category>> fetchChildren(int? parentId) =>
      _categoriesDao.findChildren(parentId);

  @override
  Future<Category?> fetchById(int id) => _categoriesDao.findById(id);

  // ── Writes ───────────────────────────────────────────────────────────────

  @override
  Future<int> create({required String name, int? parentId}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException(
        code: 'validationRequired',
        message: 'Category name cannot be empty.',
      );
    }
    try {
      return await _categoriesDao.insertOne(
        CategoriesCompanion.insert(name: trimmed, parentId: Value(parentId)),
      );
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      throw DatabaseException('$e');
    }
  }

  @override
  Future<void> rename(int id, {required String name}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException(
        code: 'validationRequired',
        message: 'Category name cannot be empty.',
      );
    }
    final existing = await _categoriesDao.findById(id);
    if (existing == null) throw const NotFoundException();
    try {
      await _categoriesDao.replaceOne(
        existing.toCompanion(true).copyWith(name: Value(trimmed)),
      );
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      throw DatabaseException('$e');
    }
  }

  @override
  Future<void> softDelete(int id) async {
    final activeSubcategories = await _categoriesDao.countActiveChildren(id);
    if (activeSubcategories > 0) {
      throw const ValidationException(
        code: 'validationCategoryHasSubcategories',
        message:
            'Cannot archive a category that has active subcategories. '
            'Archive or move them first.',
      );
    }
    final activeProducts = await _productsDao.countActiveByCategory(id);
    if (activeProducts > 0) {
      throw const ValidationException(
        code: 'validationCategoryHasProducts',
        message:
            'Cannot archive a category that has active products. '
            'Archive or move them first.',
      );
    }
    try {
      await _categoriesDao.setActive(id, active: false);
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      throw DatabaseException('$e');
    }
  }

  @override
  Future<void> restore(int id) async {
    try {
      await _categoriesDao.setActive(id, active: true);
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      throw DatabaseException('$e');
    }
  }
}
