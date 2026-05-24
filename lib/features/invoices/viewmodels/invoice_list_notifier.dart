import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/providers/database_providers.dart';

/// The currently selected invoice id in the invoices screen.
///
/// `null` means no invoice is selected (detail panel shows placeholder).
final selectedInvoiceIdProvider = StateProvider<int?>((ref) => null);

/// ViewModel for the invoice list panel.
///
/// Reactively streams all invoices (newest first) from [IInvoiceRepository].
class InvoiceListNotifier extends AsyncNotifier<List<Invoice>> {
  StreamSubscription<List<Invoice>>? _sub;

  @override
  Future<List<Invoice>> build() async {
    final repo = ref.read(invoiceRepositoryProvider);
    _sub?.cancel();

    final completer = Completer<List<Invoice>>();
    var emittedFirst = false;

    _sub = repo.watchAll().listen(
      (invoices) {
        if (!emittedFirst) {
          emittedFirst = true;
          completer.complete(invoices);
        } else {
          state = AsyncData(invoices);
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
}

/// Provider for [InvoiceListNotifier].
final invoiceListNotifierProvider =
    AsyncNotifierProvider<InvoiceListNotifier, List<Invoice>>(
      InvoiceListNotifier.new,
    );

/// Provider that fetches line items for the selected invoice.
///
/// Returns an empty list when no invoice is selected.
final selectedInvoiceItemsProvider = FutureProvider<List<InvoiceItem>>((
  ref,
) async {
  final invoiceId = ref.watch(selectedInvoiceIdProvider);
  if (invoiceId == null) return const [];
  return ref.read(invoiceRepositoryProvider).fetchItems(invoiceId);
});
