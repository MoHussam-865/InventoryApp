import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/error/app_exception_localization.dart';
import 'package:inventory_app/features/pos/viewmodels/cart_item.dart';
import 'package:inventory_app/features/pos/viewmodels/pos_notifier.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

/// Right panel of the POS screen: cart items, client name, grand total,
/// and the checkout button.
///
/// Keyboard shortcut: `Ctrl+Enter` triggers checkout when the cart is
/// non-empty and no checkout is in progress.
class CartPanel extends ConsumerStatefulWidget {
  const CartPanel({super.key});

  @override
  ConsumerState<CartPanel> createState() => _CartPanelState();
}

class _CartPanelState extends ConsumerState<CartPanel> {
  final _clientNameController = TextEditingController();

  @override
  void dispose() {
    _clientNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final posState = ref.watch(posNotifierProvider);
    final notifier = ref.read(posNotifierProvider.notifier);
    final theme = Theme.of(context);

    // After a successful checkout, clear the client name field.
    ref.listen(posNotifierProvider, (_, next) {
      if (next.lastInvoiceId != null) {
        _clientNameController.clear();
      }
    });

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): () {
          if (!posState.isEmpty && !posState.isCheckingOut) {
            notifier.checkout(clientName: _clientNameController.text);
          }
        },
      },
      child: Focus(
        autofocus: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Panel header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.posCartTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!posState.isEmpty)
                    TextButton.icon(
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(l10n.actionCancel),
                      onPressed: notifier.clearCart,
                    ),
                ],
              ),
            ),
            const Divider(height: 1),

            // ── Success banner ────────────────────────────────────────────
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: posState.lastInvoiceId != null
                  ? _SuccessBanner(
                      key: ValueKey('success-${posState.lastInvoiceId}'),
                      invoiceId: posState.lastInvoiceId!,
                      onDismiss: notifier.acknowledgeSuccess,
                    )
                  : const SizedBox.shrink(),
            ),

            // ── Error banner ─────────────────────────────────────────────
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: posState.error != null
                  ? _ErrorBanner(
                      key: ValueKey('error-${posState.error}'),
                      message:
                          localizeErrorCode(posState.error!, l10n) ??
                          posState.error!,
                      onDismiss: notifier.clearError,
                    )
                  : const SizedBox.shrink(),
            ),

            // ── Cart items ────────────────────────────────────────────────
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: posState.isEmpty && posState.lastInvoiceId == null
                    ? Center(
                        key: const ValueKey('cart-empty'),
                        child: Text(
                          l10n.posCartEmpty,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : Scrollbar(
                        key: ValueKey('cart-list-${posState.cartItems.length}'),
                        thumbVisibility: true,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: posState.cartItems.length,
                          separatorBuilder: (_, index) =>
                              const Divider(height: 1),
                          itemBuilder: (_, index) =>
                              _CartItemRow(item: posState.cartItems[index]),
                        ),
                      ),
              ),
            ),

            // ── Footer: client name + total + checkout ────────────────────
            if (posState.lastInvoiceId == null) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _clientNameController,
                  decoration: InputDecoration(
                    labelText: l10n.posClientNameLabel,
                    hintText: l10n.posClientNameHint,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.posTotalLabel,
                      style: theme.textTheme.titleMedium,
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: Text(
                        key: ValueKey(
                          'total-${posState.total.toStringAsFixed(2)}',
                        ),
                        '${l10n.currencySymbol}${posState.total.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: FilledButton.icon(
                  icon: posState.isCheckingOut
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.receipt_long),
                  label: Text(l10n.posCheckout),
                  onPressed: posState.isEmpty || posState.isCheckingOut
                      ? null
                      : () => notifier.checkout(
                          clientName: _clientNameController.text,
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Cart item row ─────────────────────────────────────────────────────────────

class _CartItemRow extends ConsumerStatefulWidget {
  const _CartItemRow({required this.item});

  final CartItem item;

  @override
  ConsumerState<_CartItemRow> createState() => _CartItemRowState();
}

class _CartItemRowState extends ConsumerState<_CartItemRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final notifier = ref.read(posNotifierProvider.notifier);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        color: _isHovered
            ? theme.colorScheme.onSurface.withValues(alpha: 0.03)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            // Product name + unit price
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item.productName,
                    style: theme.textTheme.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${l10n.currencySymbol}${widget.item.unitPrice.toStringAsFixed(2)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ),
            // Quantity stepper
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove, size: 18),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => notifier.updateQuantity(
                    widget.item.productId,
                    widget.item.quantity - 1,
                  ),
                ),
                SizedBox(
                  width: 28,
                  child: Text(
                    '${widget.item.quantity}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add, size: 18),
                  visualDensity: VisualDensity.compact,
                  onPressed: widget.item.quantity >= widget.item.availableStock
                      ? null
                      : () => notifier.updateQuantity(
                          widget.item.productId,
                          widget.item.quantity + 1,
                        ),
                ),
              ],
            ),
            // Sub-total
            SizedBox(
              width: 72,
              child: Text(
                '${l10n.currencySymbol}${widget.item.subTotal.toStringAsFixed(2)}',
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            // Remove button
            IconButton(
              icon: Icon(Icons.close, size: 18, color: theme.colorScheme.error),
              visualDensity: VisualDensity.compact,
              tooltip: l10n.actionCancel,
              onPressed: () => notifier.removeFromCart(widget.item.productId),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Banners ───────────────────────────────────────────────────────────────────

class _SuccessBanner extends StatelessWidget {
  const _SuccessBanner({
    super.key,
    required this.invoiceId,
    required this.onDismiss,
  });

  final int invoiceId;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.primaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.posCheckoutSuccess,
              style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close,
              size: 18,
              color: theme.colorScheme.onPrimaryContainer,
            ),
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    super.key,
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: theme.colorScheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: theme.colorScheme.onErrorContainer),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close,
              size: 18,
              color: theme.colorScheme.onErrorContainer,
            ),
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}
