import 'package:inventory_app/data/database/app_database.dart';

/// Abstract contract for category persistence.
///
/// ViewModels depend on this interface, not the concrete implementation,
/// enabling straightforward substitution during testing.
abstract class ICategoryRepository {
  /// Reactive stream of all categories.
  ///
  /// Set [includeInactive] to true to include soft-deleted categories.
  Stream<List<Category>> watchAll({bool includeInactive = false});

  /// Returns the direct children of [parentId].
  ///
  /// Pass null to retrieve root categories (those with no parent).
  Future<List<Category>> fetchChildren(int? parentId);

  /// Returns a single category by [id], or null if it does not exist.
  Future<Category?> fetchById(int id);

  /// Creates a new category and returns the generated id.
  ///
  /// Throws [ValidationException] if [name] is blank.
  Future<int> create({required String name, int? parentId});

  /// Renames [id] to [name].
  ///
  /// Throws [ValidationException] if [name] is blank.
  /// Throws [NotFoundException] if [id] does not exist.
  Future<void> rename(int id, {required String name});

  /// Archives the category identified by [id] (soft-delete).
  ///
  /// Throws [ValidationException] if the category has active children or
  /// active products – callers must deactivate / move those first.
  Future<void> softDelete(int id);

  /// Restores a previously soft-deleted category.
  Future<void> restore(int id);
}
