import 'package:drift/drift.dart';

/// Represents a single issued invoice (header record).
///
/// [totalAmount] is a denormalised sum of all [InvoiceItems] sub-totals
/// to support quick listing without re-summing every time.
@DataClassName('Invoice')
class Invoices extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Optional – invoices may be issued without a named client.
  TextColumn get clientName => text().nullable()();

  /// UTC timestamp when the invoice was created.
  DateTimeColumn get date => dateTime()();

  /// Sum of all line-item sub-totals; no tax in v1.
  RealColumn get totalAmount => real().withDefault(const Constant(0.0))();
}
