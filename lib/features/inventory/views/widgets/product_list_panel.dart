import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/core/error/app_exception_localization.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/inventory/viewmodels/category_list_notifier.dart';
import 'package:inventory_app/features/inventory/viewmodels/product_list_notifier.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

import '../dialogs/product_form_dialog.dart';

/// Right panel of the inventory screen showing products for the selected
/// category (or all products when no category is selected).
class ProductListPanel extends ConsumerWidget {
  const ProductListPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final productsAsync = ref.watch(productListNotifierProvider);
    final showArchived = ref.watch(showArchivedProductsProvider);
    final selectedCategoryId = ref.watch(selectedCategoryIdProvider);

    // Look up selected category name to display in the header.
    final categoriesAsync = ref.watch(categoryListNotifierProvider);
    final selectedCategoryName = categoriesAsync.valueOrNull
        ?.where((c) => c.id == selectedCategoryId)
        .map((c) => c.name)
        .firstOrNull;

    final headerTitle = selectedCategoryName ?? l10n.allProductsLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelHeader(
          title: headerTitle,
          showArchived: showArchived,
          onToggleArchived: () =>
              ref.read(showArchivedProductsProvider.notifier).state =
                  !showArchived,
          onAddProduct: () => showDialog<void>(
            context: context,
            builder: (_) =>
                ProductFormDialog.create(categoryId: selectedCategoryId),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: productsAsync.when(
              loading: () => const Center(
                key: ValueKey('products-loading'),
                child: CircularProgressIndicator.adaptive(),
              ),
              error: (err, _) => _ErrorState(
                key: const ValueKey('products-error'),
                message: err is DatabaseException
                    ? l10n.errorDatabase
                    : l10n.errorUnexpected,
                onRetry: () => ref.invalidate(productListNotifierProvider),
              ),
              data: (products) {
                if (products.isEmpty) {
                  return _EmptyState(
                    key: const ValueKey('products-empty'),
                    message: l10n.noProductsFound,
                  );
                }
                return Scrollbar(
                  thumbVisibility: true,
                  child: ListView.separated(
                    key: ValueKey(
                      'products-list-${products.length}-$showArchived-$selectedCategoryId',
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                    itemCount: products.length,
                    separatorBuilder: (_, index) => const Divider(height: 1),
                    itemBuilder: (_, index) =>
                        _ProductRow(product: products[index]),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({
    required this.title,
    required this.showArchived,
    required this.onToggleArchived,
    required this.onAddProduct,
  });

  final String title;
  final bool showArchived;
  final VoidCallback onToggleArchived;
  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Tooltip(
            message: l10n.showArchived,
            child: IconButton(
              icon: Icon(
                showArchived ? Icons.visibility : Icons.visibility_off,
                size: 20,
              ),
              onPressed: onToggleArchived,
              visualDensity: VisualDensity.compact,
            ),
          ),
          Tooltip(
            message: l10n.addProduct,
            child: IconButton(
              icon: const Icon(Icons.add, size: 20),
              onPressed: onAddProduct,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends ConsumerStatefulWidget {
  const _ProductRow({required this.product});

  final Product product;

  @override
  ConsumerState<_ProductRow> createState() => _ProductRowState();
}

class _ProductRowState extends ConsumerState<_ProductRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final isArchived = !widget.product.isActive;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        color: _isHovered
            ? colorScheme.onSurface.withValues(alpha: 0.03)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isArchived
                          ? colorScheme.onSurface.withValues(alpha: 0.55)
                          : null,
                      fontStyle: isArchived ? FontStyle.italic : null,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: [
                      Text(
                        '${l10n.currencySymbol}${widget.product.price.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        l10n.stockCount(widget.product.stockQuantity),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: widget.product.stockQuantity > 0
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.error,
                        ),
                      ),
                      if (isArchived)
                        Text(
                          l10n.archivedBadge,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: colorScheme.outline,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            _ProductActions(product: widget.product),
          ],
        ),
      ),
    );
  }
}

class _ProductActions extends ConsumerWidget {
  const _ProductActions({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isArchived = !product.isActive;

    if (isArchived) {
      return Tooltip(
        message: l10n.actionRestore,
        child: IconButton(
          icon: const Icon(Icons.unarchive_outlined, size: 18),
          visualDensity: VisualDensity.compact,
          onPressed: () => _restore(context, ref, l10n),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: l10n.actionEdit,
          child: IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18),
            visualDensity: VisualDensity.compact,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => ProductFormDialog.edit(existing: product),
            ),
          ),
        ),
        Tooltip(
          message: l10n.actionArchive,
          child: IconButton(
            icon: const Icon(Icons.archive_outlined, size: 18),
            visualDensity: VisualDensity.compact,
            onPressed: () => _archive(context, ref, l10n),
          ),
        ),
      ],
    );
  }

  Future<void> _archive(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    try {
      await ref
          .read(productListNotifierProvider.notifier)
          .softDelete(product.id);
    } on AppException catch (e) {
      if (context.mounted) {
        _showError(context, localizeAppException(e, l10n));
      }
    }
  }

  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    try {
      await ref.read(productListNotifierProvider.notifier).restore(product.id);
    } on AppException catch (e) {
      if (context.mounted) {
        _showError(context, localizeAppException(e, l10n));
      }
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withAlpha(140),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 40,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.tonal(onPressed: onRetry, child: Text(l10n.actionRetry)),
        ],
      ),
    );
  }
}
