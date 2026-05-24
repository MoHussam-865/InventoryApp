import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/error/app_exception.dart';
import 'package:inventory_app/core/error/app_exception_localization.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/inventory/viewmodels/category_list_notifier.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

/// Dialog for creating a new category or renaming an existing one.
///
/// Usage:
/// ```dart
/// // Create root or subcategory
/// CategoryFormDialog.create(parentId: null)   // root
/// CategoryFormDialog.create(parentId: someId) // subcategory
///
/// // Rename
/// CategoryFormDialog.rename(category: existing)
/// ```
class CategoryFormDialog extends ConsumerStatefulWidget {
  const CategoryFormDialog._({
    required this.isRename,
    this.parentId,
    this.existing,
  });

  /// Open in "create" mode.
  factory CategoryFormDialog.create({int? parentId}) =>
      CategoryFormDialog._(isRename: false, parentId: parentId);

  /// Open in "rename" mode.
  factory CategoryFormDialog.rename({required Category existing}) =>
      CategoryFormDialog._(isRename: true, existing: existing);

  final bool isRename;
  final int? parentId;
  final Category? existing;

  @override
  ConsumerState<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends ConsumerState<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _isBusy = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.isRename ? widget.existing?.name : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = widget.isRename
        ? l10n.renameCategoryTitle
        : l10n.newCategoryTitle;
    final submitLabel = widget.isRename ? l10n.actionSave : l10n.actionCreate;

    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.categoryNameLabel,
                  hintText: l10n.categoryNameHint,
                  errorText: _errorMessage,
                ),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(context, l10n),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.validationRequired;
                  }
                  return null;
                },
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
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isBusy = true);

    final notifier = ref.read(categoryListNotifierProvider.notifier);
    final name = _nameController.text.trim();

    try {
      if (widget.isRename) {
        await notifier.rename(widget.existing!.id, name: name);
      } else {
        await notifier.create(name: name, parentId: widget.parentId);
      }
      if (context.mounted) Navigator.of(context).pop();
    } on ValidationException catch (e) {
      setState(() {
        _isBusy = false;
        _errorMessage = localizeAppException(e, l10n);
      });
    } on AppException catch (e) {
      setState(() {
        _isBusy = false;
        _errorMessage = localizeAppException(e, l10n);
      });
    }
  }
}
