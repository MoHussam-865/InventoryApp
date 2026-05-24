/// Immutable value object representing a single product line in a checkout
/// request.
///
/// Passed from the POS ViewModel to [IInvoiceRepository.checkout].
/// Snapshot fields ([productName], [unitPrice]) are captured at cart-build time
/// so that concurrent product edits do not affect the in-flight sale.
class NewInvoiceItem {
  const NewInvoiceItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
  });

  final int productId;

  /// Name of the product as displayed in the cart at checkout time.
  final String productName;

  /// Price per unit captured when the item was added to the cart.
  final double unitPrice;

  final int quantity;
}
