import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Application title shown in the window title bar
  ///
  /// In en, this message translates to:
  /// **'Inventory & Invoice Manager'**
  String get appTitle;

  /// Navigation label for the inventory management screen
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navInventory;

  /// Navigation label for the point-of-sale screen
  ///
  /// In en, this message translates to:
  /// **'Point of Sale'**
  String get navPos;

  /// Navigation label for the invoices history screen
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get navInvoices;

  /// Generic error message shown when an unhandled exception occurs
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get errorUnexpected;

  /// Error message shown when a database operation fails
  ///
  /// In en, this message translates to:
  /// **'A database error occurred. Please restart the app.'**
  String get errorDatabase;

  /// Error shown when checkout is blocked due to low stock
  ///
  /// In en, this message translates to:
  /// **'Insufficient stock for one or more items.'**
  String get errorInsufficientStock;

  /// Error shown when a queried record does not exist
  ///
  /// In en, this message translates to:
  /// **'The requested record was not found.'**
  String get errorNotFound;

  /// Label for a retry button after an error
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// Label for a cancel button in a dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Label for a save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Label for a create button
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get actionCreate;

  /// Label for an archive (soft-delete) action
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get actionArchive;

  /// Label for a restore action
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get actionRestore;

  /// Label for an edit action
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// Title for the categories panel
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// Title for the products panel
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsTitle;

  /// Label shown when no category filter is active
  ///
  /// In en, this message translates to:
  /// **'All Products'**
  String get allProductsLabel;

  /// Button to create a new top-level category
  ///
  /// In en, this message translates to:
  /// **'Add Root Category'**
  String get addRootCategory;

  /// Button to create a subcategory under a named parent
  ///
  /// In en, this message translates to:
  /// **'Add Subcategory of \"{name}\"'**
  String addSubcategoryOf(String name);

  /// Title of the new-category dialog
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get newCategoryTitle;

  /// Title of the rename-category dialog
  ///
  /// In en, this message translates to:
  /// **'Rename Category'**
  String get renameCategoryTitle;

  /// Input label for the category name field
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryNameLabel;

  /// Placeholder inside the category name input
  ///
  /// In en, this message translates to:
  /// **'Enter category name'**
  String get categoryNameHint;

  /// Empty state message for the category tree
  ///
  /// In en, this message translates to:
  /// **'No categories yet. Add one to get started.'**
  String get noCategoriesFound;

  /// Button to open the new product dialog
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProduct;

  /// Title of the new product dialog
  ///
  /// In en, this message translates to:
  /// **'New Product'**
  String get newProductTitle;

  /// Title of the edit product dialog
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProductTitle;

  /// Input label for the product name field
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productNameLabel;

  /// Input label for the product price field
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get productPriceLabel;

  /// Input label for the stock quantity field
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get productStockLabel;

  /// Input label for the product category picker
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get productCategoryLabel;

  /// Placeholder for the product name input
  ///
  /// In en, this message translates to:
  /// **'Enter product name'**
  String get productNameHint;

  /// Placeholder for the price input
  ///
  /// In en, this message translates to:
  /// **'e.g. 9.99'**
  String get productPriceHint;

  /// Placeholder for the stock quantity input
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get productStockHint;

  /// Label when a product has no category
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get noCategoryAssigned;

  /// Dropdown hint for the category picker in the product form
  ///
  /// In en, this message translates to:
  /// **'Select a category (optional)'**
  String get selectCategoryHint;

  /// Empty state message for the product list
  ///
  /// In en, this message translates to:
  /// **'No products in this view.'**
  String get noProductsFound;

  /// Badge shown on soft-deleted items
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedBadge;

  /// Toggle label to show soft-deleted items
  ///
  /// In en, this message translates to:
  /// **'Show Archived'**
  String get showArchived;

  /// Stock quantity display in the product tile
  ///
  /// In en, this message translates to:
  /// **'Stock: {count}'**
  String stockCount(int count);

  /// Validation error when a required field is blank
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get validationRequired;

  /// Validation error when a number must be positive
  ///
  /// In en, this message translates to:
  /// **'Must be greater than zero.'**
  String get validationPositiveNumber;

  /// Validation error when a number must be non-negative
  ///
  /// In en, this message translates to:
  /// **'Must be 0 or more.'**
  String get validationNonNegative;

  /// Validation error when archiving a category that still has active child categories
  ///
  /// In en, this message translates to:
  /// **'Cannot archive a category that has active subcategories. Archive or move them first.'**
  String get validationCategoryHasSubcategories;

  /// Validation error when archiving a category that still has active products
  ///
  /// In en, this message translates to:
  /// **'Cannot archive a category that has active products. Archive or move them first.'**
  String get validationCategoryHasProducts;

  /// Validation error shown when checkout is attempted with no cart items
  ///
  /// In en, this message translates to:
  /// **'Cannot checkout with an empty cart.'**
  String get validationCartNotEmpty;

  /// Currency symbol used throughout the app for price display
  ///
  /// In en, this message translates to:
  /// **'\$'**
  String get currencySymbol;

  /// Placeholder text for the POS product search field
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get posSearchHint;

  /// Title for the cart panel on the POS screen
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get posCartTitle;

  /// Empty state message for the POS cart
  ///
  /// In en, this message translates to:
  /// **'Cart is empty. Add products to begin.'**
  String get posCartEmpty;

  /// Label for the client name field in the POS
  ///
  /// In en, this message translates to:
  /// **'Client Name'**
  String get posClientNameLabel;

  /// Hint for the optional client name field
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get posClientNameHint;

  /// Button to submit the cart as an invoice
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get posCheckout;

  /// Label for the cart total amount
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get posTotalLabel;

  /// Tooltip to add a product to the cart
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get posAddToCart;

  /// Badge shown on products with zero stock
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get posOutOfStock;

  /// Empty state when POS product search returns nothing
  ///
  /// In en, this message translates to:
  /// **'No products found.'**
  String get posNoProductsFound;

  /// Success message after a POS checkout
  ///
  /// In en, this message translates to:
  /// **'Invoice created successfully.'**
  String get posCheckoutSuccess;

  /// Empty state message for the invoices list
  ///
  /// In en, this message translates to:
  /// **'No invoices yet.'**
  String get invoicesEmpty;

  /// Label prefix before the invoice ID number
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceNumberLabel;

  /// Label for the client name field in invoice details
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get invoiceClientLabel;

  /// Placeholder name when no client name was given
  ///
  /// In en, this message translates to:
  /// **'Walk-in Customer'**
  String get invoiceAnonymousClient;

  /// Label for the invoice date field
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get invoiceDateLabel;

  /// Section title for the line items table in an invoice
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get invoiceItemsTitle;

  /// Column header for the product name in the invoice items table
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get invoiceProductLabel;

  /// Column header for the quantity in the invoice items table
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get invoiceQuantityLabel;

  /// Column header for the unit price in the invoice items table
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get invoiceUnitPriceLabel;

  /// Column header for the line item subtotal
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get invoiceSubtotalLabel;

  /// Label for the invoice grand total
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get invoiceTotalLabel;

  /// Button to open the print preview dialog
  ///
  /// In en, this message translates to:
  /// **'Print / Preview'**
  String get invoicePrint;

  /// Button to save the invoice as a PDF file
  ///
  /// In en, this message translates to:
  /// **'Save as PDF'**
  String get invoiceSavePdf;

  /// Placeholder shown when no invoice is selected
  ///
  /// In en, this message translates to:
  /// **'Select an invoice to view details.'**
  String get invoiceNoSelection;

  /// Number of line items in an invoice
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String invoiceItemCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
