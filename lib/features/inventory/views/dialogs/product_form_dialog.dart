import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/core/error/app_exception_localization.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/inventory/viewmodels/category_list_notifier.dart';
import 'package:inventory_app/features/inventory/viewmodels/product_list_notifier.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

/// Dialog for creating a new product or editing an existing one.
///
/// Usage:
/// ```dart
/// ProductFormDialog.create(categoryId: selectedId)
/// ProductFormDialog.edit(product: existingProduct)
/// ```
class ProductFormDialog extends ConsumerStatefulWidget {
  const ProductFormDialog._({
    required this.isEdit,
    this.initialCategoryId,
    this.existing,
  });

  factory ProductFormDialog.create({int? categoryId}) =>
      ProductFormDialog._(isEdit: false, initialCategoryId: categoryId);

  factory ProductFormDialog.edit({required Product existing}) =>
      ProductFormDialog._(isEdit: true, existing: existing);

  final bool isEdit;
  final int? initialCategoryId;
  final Product? existing;

  @override
  ConsumerState<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends ConsumerState<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  int? _selectedCategoryId;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _nameController = TextEditingController(text: p?.name ?? '');
    _priceController = TextEditingController(
      text: p != null ? p.price.toStringAsFixed(2) : '',
    );
    _stockController = TextEditingController(
      text: p != null ? p.stockQuantity.toString() : '',
    );
    _selectedCategoryId = p?.categoryId ?? widget.initialCategoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = widget.isEdit ? l10n.editProductTitle : l10n.newProductTitle;
    final submitLabel = widget.isEdit ? l10n.actionSave : l10n.actionCreate;

    // Provide category choices from the reactive category list.
    final categoriesAsync = ref.watch(categoryListNotifierProvider);
    final categories =
        categoriesAsync.valueOrNull?.where((c) => c.isActive).toList() ?? [];
    final availableCategoryIds = categories.map((c) => c.id).toSet();
    final dropdownInitialValue =
        availableCategoryIds.contains(_selectedCategoryId)
        ? _selectedCategoryId
        : null;

    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Name
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.productNameLabel,
                  hintText: l10n.productNameHint,
                ),
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.validationRequired
                    : null,
              ),
              const SizedBox(height: 12),
              // Price
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: l10n.productPriceLabel,
                  hintText: l10n.productPriceHint,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                textInputAction: TextInputAction.next,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.validationRequired;
                  }
                  final parsed = double.tryParse(v.trim());
                  if (parsed == null || parsed < 0) {
                    return l10n.validationNonNegative;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              // Stock
              TextFormField(
                controller: _stockController,
                decoration: InputDecoration(
                  labelText: l10n.productStockLabel,
                  hintText: l10n.productStockHint,
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(context, l10n),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.validationRequired;
                  }
                  final parsed = int.tryParse(v.trim());
                  if (parsed == null || parsed < 0) {
                    return l10n.validationNonNegative;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              // Category picker
              DropdownButtonFormField<int?>(
                initialValue: dropdownInitialValue,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.productCategoryLabel,
                  hintText: l10n.selectCategoryHint,
                ),
                items: [
                  DropdownMenuItem<int?>(
                    value: null,
                    child: Text(
                      l10n.noCategoryAssigned,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withAlpha(150),
                      ),
                    ),
                  ),
                  ...categories.map(
                    (c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _selectedCategoryId = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isBusy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: _isBusy ? null : () => _submit(context, l10n),
          child: _isBusy
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                )
              : Text(submitLabel),
        ),
      ],
    );
  }

  Future<void> _submit(BuildContext context, AppLocalizations l10n) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isBusy = true);

    final notifier = ref.read(productListNotifierProvider.notifier);
    final name = _nameController.text.trim();
    final price = double.parse(_priceController.text.trim());
    final stock = int.parse(_stockController.text.trim());

    try {
      if (widget.isEdit) {
        await notifier.updateProduct(
          id: widget.existing!.id,
          name: name,
          price: price,
          stockQuantity: stock,
          categoryId: _selectedCategoryId,
        );
      } else {
        await notifier.create(
          name: name,
          price: price,
          stockQuantity: stock,
          categoryId: _selectedCategoryId,
        );
      }
      if (context.mounted) Navigator.of(context).pop();
    } on ValidationException catch (e) {
      setState(() => _isBusy = false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizeAppException(e, l10n)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on AppException catch (e) {
      setState(() => _isBusy = false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizeAppException(e, l10n)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
