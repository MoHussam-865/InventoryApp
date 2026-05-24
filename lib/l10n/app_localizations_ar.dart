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

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionCreate => 'إنشاء';

  @override
  String get actionArchive => 'أرشفة';

  @override
  String get actionRestore => 'استعادة';

  @override
  String get actionEdit => 'تعديل';

  @override
  String get categoriesTitle => 'الفئات';

  @override
  String get productsTitle => 'المنتجات';

  @override
  String get allProductsLabel => 'جميع المنتجات';

  @override
  String get addRootCategory => 'إضافة فئة رئيسية';

  @override
  String addSubcategoryOf(String name) {
    return 'إضافة فئة فرعية لـ \"$name\"';
  }

  @override
  String get newCategoryTitle => 'فئة جديدة';

  @override
  String get renameCategoryTitle => 'إعادة تسمية الفئة';

  @override
  String get categoryNameLabel => 'اسم الفئة';

  @override
  String get categoryNameHint => 'أدخل اسم الفئة';

  @override
  String get noCategoriesFound => 'لا توجد فئات حتى الآن. أضف واحدة للبدء.';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get newProductTitle => 'منتج جديد';

  @override
  String get editProductTitle => 'تعديل المنتج';

  @override
  String get productNameLabel => 'اسم المنتج';

  @override
  String get productPriceLabel => 'السعر';

  @override
  String get productStockLabel => 'المخزون';

  @override
  String get productCategoryLabel => 'الفئة';

  @override
  String get productNameHint => 'أدخل اسم المنتج';

  @override
  String get productPriceHint => 'مثال: 9.99';

  @override
  String get productStockHint => '0';

  @override
  String get noCategoryAssigned => 'غير مصنف';

  @override
  String get selectCategoryHint => 'اختر فئة (اختياري)';

  @override
  String get noProductsFound => 'لا توجد منتجات في هذا العرض.';

  @override
  String get archivedBadge => 'مؤرشف';

  @override
  String get showArchived => 'عرض المؤرشف';

  @override
  String stockCount(int count) {
    return 'المخزون: $count';
  }

  @override
  String get validationRequired => 'هذا الحقل مطلوب.';

  @override
  String get validationPositiveNumber => 'يجب أن يكون أكبر من الصفر.';

  @override
  String get validationNonNegative => 'يجب أن يكون 0 أو أكثر.';

  @override
  String get validationCategoryHasSubcategories =>
      'لا يمكن أرشفة فئة تحتوي على فئات فرعية نشطة. قم بأرشفتها أو نقلها أولًا.';

  @override
  String get validationCategoryHasProducts =>
      'لا يمكن أرشفة فئة تحتوي على منتجات نشطة. قم بأرشفتها أو نقلها أولًا.';

  @override
  String get validationCartNotEmpty => 'لا يمكن إتمام البيع بعربة فارغة.';

  @override
  String get currencySymbol => 'ر.س';

  @override
  String get posSearchHint => 'ابحث عن منتجات...';

  @override
  String get posCartTitle => 'العربة';

  @override
  String get posCartEmpty => 'العربة فارغة. أضف منتجات للبدء.';

  @override
  String get posClientNameLabel => 'اسم العميل';

  @override
  String get posClientNameHint => 'اختياري';

  @override
  String get posCheckout => 'إتمام البيع';

  @override
  String get posTotalLabel => 'المجموع';

  @override
  String get posAddToCart => 'أضف للعربة';

  @override
  String get posOutOfStock => 'نفد المخزون';

  @override
  String get posNoProductsFound => 'لا توجد منتجات.';

  @override
  String get posCheckoutSuccess => 'تم إنشاء الفاتورة بنجاح.';

  @override
  String get invoicesEmpty => 'لا توجد فواتير بعد.';

  @override
  String get invoiceNumberLabel => 'فاتورة';

  @override
  String get invoiceClientLabel => 'العميل';

  @override
  String get invoiceAnonymousClient => 'عميل عابر';

  @override
  String get invoiceDateLabel => 'التاريخ';

  @override
  String get invoiceItemsTitle => 'البنود';

  @override
  String get invoiceProductLabel => 'المنتج';

  @override
  String get invoiceQuantityLabel => 'الكمية';

  @override
  String get invoiceUnitPriceLabel => 'سعر الوحدة';

  @override
  String get invoiceSubtotalLabel => 'المجموع الجزئي';

  @override
  String get invoiceTotalLabel => 'الإجمالي';

  @override
  String get invoicePrint => 'طباعة / معاينة';

  @override
  String get invoiceSavePdf => 'حفظ كـ PDF';

  @override
  String get invoiceNoSelection => 'اختر فاتورة لعرض التفاصيل.';

  @override
  String invoiceItemCount(int count) {
    return '$count بنود';
  }
}
