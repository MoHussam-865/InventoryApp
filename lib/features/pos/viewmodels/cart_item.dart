import 'package:flutter/foundation.dart';

/// Represents a single product line in the POS cart.
///
/// Immutable — update quantity by calling [copyWith].
@immutable
class CartItem {
  const CartItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.availableStock,
  });

  final int productId;
  final String productName;
  final double unitPrice;
  final int quantity;

  /// Maximum quantity the user may request (current stock level at cart-build time).
  final int availableStock;

  /// Line sub-total rounded to 2 decimal places.
  double get subTotal =>
      double.parse((unitPrice * quantity).toStringAsFixed(2));

  CartItem copyWith({int? quantity}) => CartItem(
    productId: productId,
    productName: productName,
    unitPrice: unitPrice,
    quantity: quantity ?? this.quantity,
    availableStock: availableStock,
  );

  @override
  bool operator ==(Object other) =>
      other is CartItem && other.productId == productId;

  @override
  int get hashCode => productId.hashCode;
}
