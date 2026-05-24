import 'package:drift/drift.dart';

import 'categories_table.dart';

/// Stores individual products tied to a category.
///
/// Soft-delete is achieved via [isActive]; removing a product never destroys
/// historical invoice line items that reference it.
@DataClassName('Product')
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The category this product belongs to.  Nullable – a product may be
  /// uncategorised.
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();

  TextColumn get name => text().withLength(min: 1, max: 255)();

  /// Selling price per unit. Always >= 0.
  RealColumn get price => real().withDefault(const Constant(0.0))();

  /// Current units available in stock. Always >= 0.
  IntColumn get stockQuantity => integer().withDefault(const Constant(0))();

  /// Soft-delete flag. False = archived/hidden from normal queries.
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
