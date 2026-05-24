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
}
