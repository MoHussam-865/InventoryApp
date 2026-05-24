import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/database/daos/categories_dao.dart';
import 'package:inventory_app/data/database/daos/invoices_dao.dart';
import 'package:inventory_app/data/database/daos/products_dao.dart';
import 'package:inventory_app/data/repositories/category_repository_impl.dart';
import 'package:inventory_app/data/repositories/i_category_repository.dart';
import 'package:inventory_app/data/repositories/i_invoice_repository.dart';
import 'package:inventory_app/data/repositories/i_product_repository.dart';
import 'package:inventory_app/data/repositories/invoice_repository_impl.dart';
import 'package:inventory_app/data/repositories/product_repository_impl.dart';

// ── Database ─────────────────────────────────────────────────────────────────

/// Provides the single [AppDatabase] instance for the app's lifetime.
///
/// The database is closed when the provider is disposed (e.g. on hot restart
/// in tests or if scope is torn down).
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

// ── DAOs ─────────────────────────────────────────────────────────────────────

final categoriesDaoProvider = Provider<CategoriesDao>((ref) {
  return ref.watch(appDatabaseProvider).categoriesDao;
});

final productsDaoProvider = Provider<ProductsDao>((ref) {
  return ref.watch(appDatabaseProvider).productsDao;
});

final invoicesDaoProvider = Provider<InvoicesDao>((ref) {
  return ref.watch(appDatabaseProvider).invoicesDao;
});

// ── Repositories ─────────────────────────────────────────────────────────────

/// Provides the [ICategoryRepository] implementation.
///
/// ViewModels should depend on [ICategoryRepository], not the concrete type.
final categoryRepositoryProvider = Provider<ICategoryRepository>((ref) {
  return CategoryRepositoryImpl(
    ref.watch(categoriesDaoProvider),
    ref.watch(productsDaoProvider),
  );
});

/// Provides the [IProductRepository] implementation.
final productRepositoryProvider = Provider<IProductRepository>((ref) {
  return ProductRepositoryImpl(ref.watch(productsDaoProvider));
});

/// Provides the [IInvoiceRepository] implementation.
final invoiceRepositoryProvider = Provider<IInvoiceRepository>((ref) {
  return InvoiceRepositoryImpl(
    ref.watch(appDatabaseProvider),
    ref.watch(invoicesDaoProvider),
    ref.watch(productsDaoProvider),
  );
});
