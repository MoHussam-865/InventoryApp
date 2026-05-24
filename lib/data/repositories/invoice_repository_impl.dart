import 'package:drift/drift.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/database/daos/invoices_dao.dart';
import 'package:inventory_app/data/database/daos/products_dao.dart';
import 'package:inventory_app/data/repositories/i_invoice_repository.dart';
import 'package:inventory_app/data/repositories/new_invoice_item.dart';

/// Concrete implementation of [IInvoiceRepository].
///
/// The [checkout] method uses a Drift database transaction to guarantee that
/// the invoice header, all line items, and every stock decrement are committed
/// atomically – or rolled back as a unit on any failure.
final class InvoiceRepositoryImpl implements IInvoiceRepository {
  InvoiceRepositoryImpl(this._db, this._invoicesDao, this._productsDao);

  final AppDatabase _db;
  final InvoicesDao _invoicesDao;
  final ProductsDao _productsDao;

  // ── Reads ────────────────────────────────────────────────────────────────

  @override
  Stream<List<Invoice>> watchAll() => _invoicesDao.watchAll();

  @override
  Future<Invoice?> fetchById(int id) => _invoicesDao.findById(id);

  @override
  Future<List<InvoiceItem>> fetchItems(int invoiceId) =>
      _invoicesDao.findItemsByInvoice(invoiceId);

  // ── Checkout transaction ─────────────────────────────────────────────────

  @override
  Future<Invoice> checkout({
    String? clientName,
    required List<NewInvoiceItem> items,
  }) async {
    if (items.isEmpty) {
      throw const ValidationException(
        code: 'validationCartNotEmpty',
        message: 'Cannot checkout with an empty cart.',
      );
    }

    try {
      return await _db.transaction<Invoice>(() async {
        // ── 1. Stock validation ────────────────────────────────────────────
        for (final item in items) {
          final product = await _productsDao.findById(item.productId);
          if (product == null) {
            throw NotFoundException(
              'Product "${item.productName}" (id ${item.productId}) not found.',
            );
          }
          if (product.stockQuantity < item.quantity) {
            throw InsufficientStockException(
              'Insufficient stock for "${product.name}". '
              'Available: ${product.stockQuantity}, requested: ${item.quantity}.',
            );
          }
        }

        // ── 2. Compute total (sum of rounded sub-totals) ───────────────────
        double total = 0.0;
        for (final item in items) {
          // Round each sub-total to 2 decimal places to match stored values.
          final sub =
              (item.unitPrice * item.quantity * 100).roundToDouble() / 100;
          total += sub;
        }
        // Round aggregate to 2 decimal places.
        total = (total * 100).roundToDouble() / 100;

        // ── 3. Insert invoice header ───────────────────────────────────────
        final invoiceId = await _invoicesDao.insertInvoice(
          InvoicesCompanion.insert(
            clientName: Value(clientName),
            date: DateTime.now(),
            totalAmount: Value(total),
          ),
        );

        // ── 4. Insert line items & decrement stock ─────────────────────────
        for (final item in items) {
          final subTotal =
              (item.unitPrice * item.quantity * 100).roundToDouble() / 100;

          await _invoicesDao.insertInvoiceItem(
            InvoiceItemsCompanion.insert(
              invoiceId: invoiceId,
              productId: item.productId,
              productName: item.productName,
              unitPrice: item.unitPrice,
              quantity: item.quantity,
              subTotal: subTotal,
            ),
          );

          await _productsDao.decrementStock(item.productId, item.quantity);
        }

        // ── 5. Return the persisted invoice ───────────────────────────────
        final invoice = await _invoicesDao.findById(invoiceId);
        return invoice!;
      });
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      throw DatabaseException('$e');
    }
  }
}
