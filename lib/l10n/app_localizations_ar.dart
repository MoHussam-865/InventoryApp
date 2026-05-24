// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مدير المخزون والفواتير';

  @override
  String get navInventory => 'المخزون';

  @override
  String get navPos => 'نقطة البيع';

  @override
  String get navInvoices => 'الفواتير';

  @override
  String get errorUnexpected => 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';

  @override
  String get errorDatabase =>
      'حدث خطأ في قاعدة البيانات. يرجى إعادة تشغيل التطبيق.';

  @override
  String get errorInsufficientStock =>
      'الكمية غير كافية لواحد أو أكثر من العناصر.';

  @override
  String get errorNotFound => 'السجل المطلوب غير موجود.';

  @override
  String get actionRetry => 'إعادة المحاولة';
}
