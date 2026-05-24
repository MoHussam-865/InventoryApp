import 'package:inventory_app/l10n/app_localizations.dart';

import 'app_exception.dart';

/// Maps domain-layer [AppException] instances to localized UI text.
String localizeAppException(AppException exception, AppLocalizations l10n) {
  return localizeErrorCode(exception.code, l10n) ?? exception.message;
}

/// Maps stable error/validation codes to localized strings.
String? localizeErrorCode(String code, AppLocalizations l10n) {
  switch (code) {
    case 'errorDatabase':
      return l10n.errorDatabase;
    case 'errorNotFound':
      return l10n.errorNotFound;
    case 'errorInsufficientStock':
      return l10n.errorInsufficientStock;
    case 'errorUnexpected':
      return l10n.errorUnexpected;
    case 'validationRequired':
      return l10n.validationRequired;
    case 'validationNonNegative':
      return l10n.validationNonNegative;
    case 'validationCategoryHasSubcategories':
      return l10n.validationCategoryHasSubcategories;
    case 'validationCategoryHasProducts':
      return l10n.validationCategoryHasProducts;
    case 'validationCartNotEmpty':
      return l10n.validationCartNotEmpty;
    default:
      return null;
  }
}
