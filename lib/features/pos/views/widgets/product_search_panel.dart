import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/pos/viewmodels/pos_notifier.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

/// Left panel of the POS screen: product search bar + filterable product list.
///
/// The user can type in the search bar to filter active products by name, then
/// click a product tile to add it to the cart (via [PosNotifier.addToCart]).
class ProductSearchPanel extends ConsumerStatefulWidget {
  const ProductSearchPanel({super.key});

  @override
  ConsumerState<ProductSearchPanel> createState() => _ProductSearchPanelState();
}

class _ProductSearchPanelState extends ConsumerState<ProductSearchPanel> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final productsAsync = ref.watch(posProductsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Search bar ──────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: l10n.posSearchHint,
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _query.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        // ── Product list ────────────────────────────────────────────────────
        Expanded(
          child: productsAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (_, _) => Center(
              child: Text(AppLocalizations.of(context)!.errorUnexpected),
            ),
            data: (products) {
              final filtered = _query.isEmpty
                  ? products
                  : products
                        .where(
                          (p) => p.name.toLowerCase().contains(
                            _query.toLowerCase(),
                          ),
                        )
                        .toList();

              if (filtered.isEmpty) {
                return Center(child: Text(l10n.posNoProductsFound));
              }

              return Scrollbar(
                thumbVisibility: true,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, index) => const Divider(height: 1),
                  itemBuilder: (_, index) =>
                      _ProductTile(product: filtered[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

class _ProductTile extends ConsumerStatefulWidget {
  const _ProductTile({required this.product});

  final Product product;

  @override
  ConsumerState<_ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends ConsumerState<_ProductTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final outOfStock = widget.product.stockQuantity <= 0;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: outOfStock ? SystemMouseCursors.basic : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: outOfStock
            ? null
            : () => ref
                  .read(posNotifierProvider.notifier)
                  .addToCart(widget.product),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          color: _isHovered && !outOfStock
              ? theme.colorScheme.onSurface.withValues(alpha: 0.03)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: outOfStock ? theme.colorScheme.outline : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.currencySymbol}${widget.product.price.toStringAsFixed(2)}  ·  '
                      '${l10n.stockCount(widget.product.stockQuantity)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: outOfStock ? theme.colorScheme.error : null,
                      ),
                    ),
                  ],
                ),
              ),
              if (outOfStock)
                Text(
                  l10n.posOutOfStock,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                AnimatedOpacity(
                  opacity: _isHovered ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 150),
                  child: Icon(
                    Icons.add,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
