import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/invoice_items_table.dart';
import '../tables/invoices_table.dart';

part 'invoices_dao.g.dart';

/// Data-access object for [Invoices] and [InvoiceItems] tables.
///
/// Write operations that span both tables (i.e. checkout) are performed
/// by [InvoiceRepositoryImpl] which wraps calls here inside a transaction.
@DriftAccessor(tables: [Invoices, InvoiceItems])
class InvoicesDao extends DatabaseAccessor<AppDatabase>
    with _$InvoicesDaoMixin {
  InvoicesDao(super.db);

  // ── Reads ────────────────────────────────────────────────────────────────

  /// Reactive stream of all invoices, newest first.
  Stream<List<Invoice>> watchAll() =>
      (select(invoices)
        ..orderBy([
          (i) => OrderingTerm.desc(i.date),
          (i) => OrderingTerm.desc(i.id),
        ])).watch();

  /// Returns a single invoice by [id], or null if not found.
  Future<Invoice?> findById(int id) =>
      (select(invoices)..where((i) => i.id.equals(id))).getSingleOrNull();

  /// Returns all line items belonging to [invoiceId].
  Future<List<InvoiceItem>> findItemsByInvoice(int invoiceId) => (select(
    invoiceItems,
  )..where((item) => item.invoiceId.equals(invoiceId))).get();

  // ── Writes ───────────────────────────────────────────────────────────────

  /// Inserts the invoice header and returns the generated primary key.
  Future<int> insertInvoice(InvoicesCompanion entry) =>
      into(invoices).insert(entry);

  /// Inserts a single line item and returns the generated primary key.
  Future<int> insertInvoiceItem(InvoiceItemsCompanion entry) =>
      into(invoiceItems).insert(entry);
}
