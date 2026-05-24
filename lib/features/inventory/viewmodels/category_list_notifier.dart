import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/providers/database_providers.dart';
import 'package:inventory_app/data/repositories/i_category_repository.dart';

/// Whether archived (soft-deleted) categories are visible in the tree.
final showArchivedCategoriesProvider = StateProvider<bool>((ref) => false);

/// ViewModel for the category tree panel.
///
/// Subscribes to the live [ICategoryRepository] stream so the tree refreshes
/// automatically on any database change.  All mutation methods propagate
/// [AppException] subtypes to the calling widget for localised display.
class CategoryListNotifier extends AsyncNotifier<List<Category>> {
  StreamSubscription<List<Category>>? _sub;

  @override
  Future<List<Category>> build() async {
    final repo = ref.read(categoryRepositoryProvider);
    final showArchived = ref.watch(showArchivedCategoriesProvider);

    // Cancel any subscription created by a previous build before re-subscribing.
    _sub?.cancel();

    final completer = Completer<List<Category>>();
    var emittedFirst = false;

    _sub = repo
        .watchAll(includeInactive: showArchived)
        .listen(
          (cats) {
            if (!emittedFirst) {
              emittedFirst = true;
              completer.complete(cats);
            } else {
              state = AsyncData(cats);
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

    // Clean up when the provider is finally disposed.
    ref.onDispose(() => _sub?.cancel());

    return completer.future;
  }

  // ── Mutations ─────────────────────────────────────────────────────────────

  /// Creates a new category.  Throws [ValidationException] if [name] is blank.
  Future<void> create({required String name, int? parentId}) => ref
      .read(categoryRepositoryProvider)
      .create(name: name, parentId: parentId);

  /// Renames an existing category.
  Future<void> rename(int id, {required String name}) =>
      ref.read(categoryRepositoryProvider).rename(id, name: name);

  /// Archives (soft-deletes) a category.
  ///
  /// Throws [ValidationException] if it still has active children or products.
  Future<void> softDelete(int id) =>
      ref.read(categoryRepositoryProvider).softDelete(id);

  /// Restores a previously archived category.
  Future<void> restore(int id) =>
      ref.read(categoryRepositoryProvider).restore(id);
}

/// Provider for [CategoryListNotifier].
final categoryListNotifierProvider =
    AsyncNotifierProvider<CategoryListNotifier, List<Category>>(
      CategoryListNotifier.new,
    );
