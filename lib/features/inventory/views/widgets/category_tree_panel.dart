import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/inventory/viewmodels/category_list_notifier.dart';
import 'package:inventory_app/features/inventory/viewmodels/product_list_notifier.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

import '../dialogs/category_form_dialog.dart';

/// Left panel of the inventory screen showing the nested category tree.
///
/// Tapping a category updates [selectedCategoryIdProvider], which causes
/// [ProductListPanel] to filter its product list.
class CategoryTreePanel extends ConsumerWidget {
  const CategoryTreePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final categoriesAsync = ref.watch(categoryListNotifierProvider);
    final showArchived = ref.watch(showArchivedCategoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelHeader(
          title: l10n.categoriesTitle,
          showArchived: showArchived,
          onToggleArchived: () =>
              ref.read(showArchivedCategoriesProvider.notifier).state =
                  !showArchived,
          onAddRoot: () => _openCreateDialog(context, ref, parentId: null),
        ),
        const Divider(height: 1),
        Expanded(
          child: categoriesAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (err, _) => _ErrorState(
              message: _mapError(err, l10n),
              onRetry: () => ref.invalidate(categoryListNotifierProvider),
            ),
            data: (categories) {
              if (categories.isEmpty) {
                return _EmptyState(message: l10n.noCategoriesFound);
              }
              final roots = categories
                  .where((c) => c.parentId == null)
                  .toList();
              return ListView(
                padding: const EdgeInsets.symmetric(vertical: 4),
                children: roots
                    .map(
                      (root) => _CategorySubtree(
                        category: root,
                        allCategories: categories,
                        depth: 0,
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openCreateDialog(
    BuildContext context,
    WidgetRef ref, {
    required int? parentId,
  }) {
    showDialog<void>(
      context: context,
      builder: (_) => CategoryFormDialog.create(parentId: parentId),
    );
  }

  static String _mapError(Object err, AppLocalizations l10n) {
    if (err is DatabaseException) return l10n.errorDatabase;
    return l10n.errorUnexpected;
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({
    required this.title,
    required this.showArchived,
    required this.onToggleArchived,
    required this.onAddRoot,
  });

  final String title;
  final bool showArchived;
  final VoidCallback onToggleArchived;
  final VoidCallback onAddRoot;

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
            message: l10n.addRootCategory,
            child: IconButton(
              icon: const Icon(Icons.create_new_folder_outlined, size: 20),
              onPressed: onAddRoot,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders a single category node and its subtree recursively.
class _CategorySubtree extends ConsumerWidget {
  const _CategorySubtree({
    required this.category,
    required this.allCategories,
    required this.depth,
  });

  final Category category;
  final List<Category> allCategories;
  final int depth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = allCategories
        .where((c) => c.parentId == category.id)
        .toList();

    final selectedId = ref.watch(selectedCategoryIdProvider);
    final isSelected = selectedId == category.id;

    final tile = _CategoryTile(
      category: category,
      depth: depth,
      isSelected: isSelected,
      hasChildren: children.isNotEmpty,
      onTap: () => ref.read(selectedCategoryIdProvider.notifier).state =
          isSelected ? null : category.id,
    );

    if (children.isEmpty) return tile;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tile,
        ...children.map(
          (child) => _CategorySubtree(
            category: child,
            allCategories: allCategories,
            depth: depth + 1,
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({
    required this.category,
    required this.depth,
    required this.isSelected,
    required this.hasChildren,
    required this.onTap,
  });

  final Category category;
  final int depth;
  final bool isSelected;
  final bool hasChildren;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final isArchived = !category.isActive;

    return Material(
      color: isSelected
          ? colorScheme.primaryContainer.withAlpha(180)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: 12.0 + depth * 16.0,
            end: 4,
            top: 6,
            bottom: 6,
          ),
          child: Row(
            children: [
              Icon(
                hasChildren ? Icons.folder : Icons.folder_open,
                size: 18,
                color: isArchived
                    ? colorScheme.onSurface.withAlpha(90)
                    : colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isArchived
                        ? colorScheme.onSurface.withAlpha(90)
                        : null,
                    fontStyle: isArchived ? FontStyle.italic : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isArchived)
                _CategoryRestoreButton(category: category)
              else
                _CategoryActions(category: category),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArchivedChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        l10n.archivedBadge,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
      ),
    );
  }
}

/// Shows the archived chip alongside a restore button for archived categories.
class _CategoryRestoreButton extends ConsumerWidget {
  const _CategoryRestoreButton({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ArchivedChip(),
        Tooltip(
          message: l10n.actionRestore,
          child: IconButton(
            icon: const Icon(Icons.unarchive_outlined, size: 16),
            visualDensity: VisualDensity.compact,
            onPressed: () => _restore(context, ref, l10n),
          ),
        ),
      ],
    );
  }

  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    try {
      await ref
          .read(categoryListNotifierProvider.notifier)
          .restore(category.id);
    } on AppException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

class _CategoryActions extends ConsumerWidget {
  const _CategoryActions({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Add subcategory
        Tooltip(
          message: l10n.addSubcategoryOf(category.name),
          child: IconButton(
            icon: const Icon(Icons.add, size: 16),
            visualDensity: VisualDensity.compact,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => CategoryFormDialog.create(parentId: category.id),
            ),
          ),
        ),
        // Rename
        Tooltip(
          message: l10n.renameCategoryTitle,
          child: IconButton(
            icon: const Icon(Icons.edit_outlined, size: 16),
            visualDensity: VisualDensity.compact,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => CategoryFormDialog.rename(existing: category),
            ),
          ),
        ),
        // Archive
        Tooltip(
          message: l10n.actionArchive,
          child: IconButton(
            icon: const Icon(Icons.archive_outlined, size: 16),
            visualDensity: VisualDensity.compact,
            onPressed: () => _confirmArchive(context, ref, l10n),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmArchive(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final notifier = ref.read(categoryListNotifierProvider.notifier);
    try {
      await notifier.softDelete(category.id);
    } on ValidationException catch (e) {
      if (context.mounted) _showError(context, e.message);
    } on AppException catch (_) {
      if (context.mounted) _showError(context, l10n.errorDatabase);
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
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
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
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
            FilledButton.tonal(
              onPressed: onRetry,
              child: Text(l10n.actionRetry),
            ),
          ],
        ),
      ),
    );
  }
}
