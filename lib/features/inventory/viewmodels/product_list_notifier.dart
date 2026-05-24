import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/providers/database_providers.dart';

/// Currently selected category in the inventory tree.
///
/// `null` means "All Products" (no category filter applied).
final selectedCategoryIdProvider = StateProvider<int?>((ref) => null);

/// Whether archived (soft-deleted) products are visible in the product list.
final showArchivedProductsProvider = StateProvider<bool>((ref) => false);

/// ViewModel for the product list panel.
///
/// Reactively streams products filtered by the selected category (or all
/// products when no category is selected).  Mutations propagate [AppException]
/// subtypes to calling widgets for localised display.
class ProductListNotifier extends AsyncNotifier<List<Product>> {
  StreamSubscription<List<Product>>? _sub;

  @override
  Future<List<Product>> build() async {
    final repo = ref.read(productRepositoryProvider);
    final selectedCategoryId = ref.watch(selectedCategoryIdProvider);
    final showArchived = ref.watch(showArchivedProductsProvider);

    _sub?.cancel();

    final completer = Completer<List<Product>>();
    var emittedFirst = false;

    final stream = selectedCategoryId == null
        ? repo.watchAll(includeInactive: showArchived)
        : repo.watchByCategory(
            selectedCategoryId,
            includeInactive: showArchived,
          );

    _sub = stream.listen(
      (products) {
        if (!emittedFirst) {
          emittedFirst = true;
          completer.complete(products);
        } else {
          state = AsyncData(products);
        }
      },
      onError: (Object err, StackTrace st) {
        if (!emittedFirst) {
          emittedFirst = true;
          completer.completeError(err, st);
        } else {
          state = AsyncError(err, st);
        }
      },
    );

    ref.onDispose(() => _sub?.cancel());

    return completer.future;
  }

  // ── Mutations ─────────────────────────────────────────────────────────────

  /// Creates a new product.  Throws [ValidationException] for invalid fields.
  Future<void> create({
    required String name,
    required double price,
    required int stockQuantity,
    int? categoryId,
  }) => ref
      .read(productRepositoryProvider)
      .create(
        name: name,
        price: price,
        stockQuantity: stockQuantity,
        categoryId: categoryId,
      );

  /// Updates an existing product's fields.
  Future<void> updateProduct({
    required int id,
    required String name,
    required double price,
    required int stockQuantity,
    int? categoryId,
  }) => ref
      .read(productRepositoryProvider)
      .updateProduct(
        id: id,
        name: name,
        price: price,
        stockQuantity: stockQuantity,
        categoryId: categoryId,
      );

  /// Archives (soft-deletes) a product.
  Future<void> softDelete(int id) =>
      ref.read(productRepositoryProvider).softDelete(id);

  /// Restores a previously archived product.
  Future<void> restore(int id) =>
      ref.read(productRepositoryProvider).restore(id);
}

/// Provider for [ProductListNotifier].
final productListNotifierProvider =
    AsyncNotifierProvider<ProductListNotifier, List<Product>>(
      ProductListNotifier.new,
    );
