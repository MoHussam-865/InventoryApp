// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Inventory & Invoice Manager';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navPos => 'Point of Sale';

  @override
  String get navInvoices => 'Invoices';

  @override
  String get errorUnexpected =>
      'An unexpected error occurred. Please try again.';

  @override
  String get errorDatabase =>
      'A database error occurred. Please restart the app.';

  @override
  String get errorInsufficientStock =>
      'Insufficient stock for one or more items.';

  @override
  String get errorNotFound => 'The requested record was not found.';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCreate => 'Create';

  @override
  String get actionArchive => 'Archive';

  @override
  String get actionRestore => 'Restore';

  @override
  String get actionEdit => 'Edit';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get productsTitle => 'Products';

  @override
  String get allProductsLabel => 'All Products';

  @override
  String get addRootCategory => 'Add Root Category';

  @override
  String addSubcategoryOf(String name) {
    return 'Add Subcategory of \"$name\"';
  }

  @override
  String get newCategoryTitle => 'New Category';

  @override
  String get renameCategoryTitle => 'Rename Category';

  @override
  String get categoryNameLabel => 'Category Name';

  @override
  String get categoryNameHint => 'Enter category name';

  @override
  String get noCategoriesFound => 'No categories yet. Add one to get started.';

  @override
  String get addProduct => 'Add Product';

  @override
  String get newProductTitle => 'New Product';

  @override
  String get editProductTitle => 'Edit Product';

  @override
  String get productNameLabel => 'Product Name';

  @override
  String get productPriceLabel => 'Price';

  @override
  String get productStockLabel => 'Stock';

  @override
  String get productCategoryLabel => 'Category';

  @override
  String get productNameHint => 'Enter product name';

  @override
  String get productPriceHint => 'e.g. 9.99';

  @override
  String get productStockHint => '0';

  @override
  String get noCategoryAssigned => 'Uncategorized';

  @override
  String get selectCategoryHint => 'Select a category (optional)';

  @override
  String get noProductsFound => 'No products in this view.';

  @override
  String get archivedBadge => 'Archived';

  @override
  String get showArchived => 'Show Archived';

  @override
  String stockCount(int count) {
    return 'Stock: $count';
  }

  @override
  String get validationRequired => 'This field is required.';

  @override
  String get validationPositiveNumber => 'Must be greater than zero.';

  @override
  String get validationNonNegative => 'Must be 0 or more.';
}
