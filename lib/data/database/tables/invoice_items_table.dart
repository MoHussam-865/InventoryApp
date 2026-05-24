import 'package:drift/drift.dart';

import 'invoices_table.dart';
import 'products_table.dart';

/// A single line item inside an [Invoice].
///
/// [productName] and [unitPrice] are snapshot fields – they capture the
/// product state at the time of sale so that editing or deleting the product
/// later does not alter historical invoices.
@DataClassName('InvoiceItem')
class InvoiceItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get invoiceId => integer().references(Invoices, #id)();

  IntColumn get productId => integer().references(Products, #id)();

  /// Product name captured at checkout time.
  TextColumn get productName => text()();

  /// Unit price captured at checkout time.
  RealColumn get unitPrice => real()();

  IntColumn get quantity => integer()();

  /// quantity × unitPrice, rounded to 2 decimal places at write time.
  RealColumn get subTotal => real()();
}
