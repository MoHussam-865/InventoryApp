import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/providers/database_providers.dart';
import 'package:inventory_app/data/repositories/new_invoice_item.dart';
import 'package:inventory_app/features/pos/viewmodels/cart_item.dart';

// Sentinel for nullable copyWith fields.
const _sentinel = Object();

// ── POS State ─────────────────────────────────────────────────────────────────

/// Immutable state for the POS screen.
@immutable
class PosState {
  const PosState({
    this.cartItems = const [],
    this.isCheckingOut = false,
    this.error,
    this.lastInvoiceId,
  });

  final List<CartItem> cartItems;
  final bool isCheckingOut;

  /// Non-null when checkout fails; cleared by [PosNotifier.clearError].
  final String? error;

  /// Non-null after a successful checkout; holds the new invoice id.
  final int? lastInvoiceId;

  /// Grand total across all cart items, rounded to 2 decimal places.
  double get total => double.parse(
    cartItems.fold(0.0, (sum, item) => sum + item.subTotal).toStringAsFixed(2),
  );

  bool get isEmpty => cartItems.isEmpty;

  PosState copyWith({
    List<CartItem>? cartItems,
    bool? isCheckingOut,
    Object? error = _sentinel,
    Object? lastInvoiceId = _sentinel,
  }) {
    return PosState(
      cartItems: cartItems ?? this.cartItems,
      isCheckingOut: isCheckingOut ?? this.isCheckingOut,
      error: identical(error, _sentinel) ? this.error : error as String?,
      lastInvoiceId: identical(lastInvoiceId, _sentinel)
          ? this.lastInvoiceId
          : lastInvoiceId as int?,
    );
  }
}

// ── Providers ─────────────────────────────────────────────────────────────────

/// Reactive stream of all active products for the POS product picker.
final posProductsProvider = StreamProvider<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).watchAll();
});

// ── POS ViewModel ─────────────────────────────────────────────────────────────

/// ViewModel for the POS screen.
///
/// Manages the in-memory cart and delegates checkout to [IInvoiceRepository].
/// No UI code lives here — the ViewModel only exposes state and methods.
class PosNotifier extends Notifier<PosState> {
  @override
  PosState build() => const PosState();

  // ── Cart mutations ──────────────────────────────────────────────────────────

  /// Adds [product] to the cart, or increments its quantity if already present.
  ///
  /// Has no effect when the product has zero stock or is already at max quantity.
  void addToCart(Product product) {
    if (product.stockQuantity <= 0) return;

    final items = List<CartItem>.from(state.cartItems);
    final index = items.indexWhere((i) => i.productId == product.id);

    if (index >= 0) {
      final existing = items[index];
      final newQty = existing.quantity + 1;
      if (newQty > existing.availableStock) return; // clamp to stock
      items[index] = existing.copyWith(quantity: newQty);
    } else {
      items.add(
        CartItem(
          productId: product.id,
          productName: product.name,
          unitPrice: product.price,
          quantity: 1,
          availableStock: product.stockQuantity,
        ),
      );
    }

    state = state.copyWith(cartItems: items, error: null);
  }

  /// Removes the item with [productId] from the cart entirely.
  void removeFromCart(int productId) {
    state = state.copyWith(
      cartItems: state.cartItems
          .where((i) => i.productId != productId)
          .toList(),
      error: null,
    );
  }

  /// Sets the quantity of [productId] to [quantity].
  ///
  /// Removes the item when [quantity] drops to 0.
  void updateQuantity(int productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }

    final items = state.cartItems.map((item) {
      if (item.productId != productId) return item;
      final clamped = quantity.clamp(1, item.availableStock);
      return item.copyWith(quantity: clamped);
    }).toList();

    state = state.copyWith(cartItems: items, error: null);
  }

  /// Clears all items from the cart and resets the state.
  void clearCart() => state = const PosState();

  /// Dismisses the current error banner without affecting the cart.
  void clearError() => state = state.copyWith(error: null);

  /// Dismisses the checkout-success state so a new sale can begin.
  void acknowledgeSuccess() => state = const PosState();

  // ── Checkout ────────────────────────────────────────────────────────────────

  /// Submits the current cart as an invoice.
  ///
  /// On success: clears the cart and sets [PosState.lastInvoiceId].
  /// On failure: sets [PosState.error] with a stable error code (or fallback
  ///             message for unknown exceptions) and
  ///             preserves the cart so the user can correct and retry.
  Future<void> checkout({String? clientName}) async {
    if (state.cartItems.isEmpty) return;

    state = state.copyWith(
      isCheckingOut: true,
      error: null,
      lastInvoiceId: null,
    );

    try {
      final repo = ref.read(invoiceRepositoryProvider);
      final trimmed = (clientName?.trim().isEmpty ?? true)
          ? null
          : clientName!.trim();

      final items = state.cartItems
          .map(
            (c) => NewInvoiceItem(
              productId: c.productId,
              productName: c.productName,
              unitPrice: c.unitPrice,
              quantity: c.quantity,
            ),
          )
          .toList();

      final invoice = await repo.checkout(clientName: trimmed, items: items);

      // Success: clear cart, expose invoice id.
      state = PosState(lastInvoiceId: invoice.id);
    } on AppException catch (e) {
      state = state.copyWith(isCheckingOut: false, error: e.code);
    } on Exception catch (e) {
      state = state.copyWith(isCheckingOut: false, error: e.toString());
    }
  }
}

/// Provider for [PosNotifier].
final posNotifierProvider = NotifierProvider<PosNotifier, PosState>(
  PosNotifier.new,
);
