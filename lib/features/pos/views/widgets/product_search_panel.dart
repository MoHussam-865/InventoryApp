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
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: l10n.posSearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        const Divider(height: 1),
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

              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                itemCount: filtered.length,
                itemBuilder: (_, index) =>
                    _ProductTile(product: filtered[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

class _ProductTile extends ConsumerWidget {
  const _ProductTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final outOfStock = product.stockQuantity <= 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        title: Text(
          product.name,
          style: outOfStock
              ? theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.outline,
                )
              : null,
        ),
        subtitle: Text(
          '${l10n.currencySymbol}${product.price.toStringAsFixed(2)}  ·  '
          '${l10n.stockCount(product.stockQuantity)}',
          style: outOfStock ? TextStyle(color: theme.colorScheme.error) : null,
        ),
        trailing: outOfStock
            ? Chip(
                label: Text(
                  l10n.posOutOfStock,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onError,
                  ),
                ),
                backgroundColor: theme.colorScheme.error,
                padding: EdgeInsets.zero,
              )
            : Tooltip(
                message: l10n.posAddToCart,
                child: IconButton(
                  icon: const Icon(Icons.add_shopping_cart),
                  onPressed: () =>
                      ref.read(posNotifierProvider.notifier).addToCart(product),
                ),
              ),
        onTap: outOfStock
            ? null
            : () => ref.read(posNotifierProvider.notifier).addToCart(product),
      ),
    );
  }
}
