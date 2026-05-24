import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/repositories/new_invoice_item.dart';

/// Abstract contract for invoice persistence and the checkout transaction.
abstract class IInvoiceRepository {
  /// Reactive stream of all invoices, newest first.
  Stream<List<Invoice>> watchAll();

  /// Returns a single invoice by [id], or null if it does not exist.
  Future<Invoice?> fetchById(int id);

  /// Returns all line items for [invoiceId].
  Future<List<InvoiceItem>> fetchItems(int invoiceId);

  /// Atomically creates an invoice, inserts its line items, and decrements
  /// stock for every item – all within a single SQLite transaction.
  ///
  /// Throws [InsufficientStockException] when any item's requested quantity
  /// exceeds the available stock.  The transaction is rolled back in that case.
  ///
  /// Throws [NotFoundException] if a product referenced by [items] no longer
  /// exists.
  Future<Invoice> checkout({
    String? clientName,
    required List<NewInvoiceItem> items,
  });
}
