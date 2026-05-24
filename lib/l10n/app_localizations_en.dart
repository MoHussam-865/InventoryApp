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

  @override
  String get validationCategoryHasSubcategories =>
      'Cannot archive a category that has active subcategories. Archive or move them first.';

  @override
  String get validationCategoryHasProducts =>
      'Cannot archive a category that has active products. Archive or move them first.';

  @override
  String get validationCartNotEmpty => 'Cannot checkout with an empty cart.';

  @override
  String get currencySymbol => '\$';

  @override
  String get posSearchHint => 'Search products...';

  @override
  String get posCartTitle => 'Cart';

  @override
  String get posCartEmpty => 'Cart is empty. Add products to begin.';

  @override
  String get posClientNameLabel => 'Client Name';

  @override
  String get posClientNameHint => 'Optional';

  @override
  String get posCheckout => 'Checkout';

  @override
  String get posTotalLabel => 'Total';

  @override
  String get posAddToCart => 'Add to Cart';

  @override
  String get posOutOfStock => 'Out of Stock';

  @override
  String get posNoProductsFound => 'No products found.';

  @override
  String get posCheckoutSuccess => 'Invoice created successfully.';

  @override
  String get invoicesEmpty => 'No invoices yet.';

  @override
  String get invoiceNumberLabel => 'Invoice';

  @override
  String get invoiceClientLabel => 'Client';

  @override
  String get invoiceAnonymousClient => 'Walk-in Customer';

  @override
  String get invoiceDateLabel => 'Date';

  @override
  String get invoiceItemsTitle => 'Items';

  @override
  String get invoiceProductLabel => 'Product';

  @override
  String get invoiceQuantityLabel => 'Qty';

  @override
  String get invoiceUnitPriceLabel => 'Unit Price';

  @override
  String get invoiceSubtotalLabel => 'Subtotal';

  @override
  String get invoiceTotalLabel => 'Total';

  @override
  String get invoicePrint => 'Print / Preview';

  @override
  String get invoiceSavePdf => 'Save as PDF';

  @override
  String get invoiceNoSelection => 'Select an invoice to view details.';

  @override
  String invoiceItemCount(int count) {
    return '$count items';
  }
}
