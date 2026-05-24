import 'package:drift/drift.dart';

/// Self-referencing adjacency-list table for infinite nested categories.
///
/// A category with a null [parentId] is a root category.
/// Soft-delete is achieved via [isActive]; records are never permanently removed.
@DataClassName('Category')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 255)();

  /// Null for root categories; points to the parent category's [id] otherwise.
  IntColumn get parentId => integer().nullable().references(Categories, #id)();

  /// Soft-delete flag. False = archived/hidden from normal queries.
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
