// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'نظام كابوماتيك لإدارة المخزون';

  @override
  String get brandName => 'KAPOMATIC';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get inventory => 'المخزون';

  @override
  String get products => 'المنتجات';

  @override
  String get customers => 'العملاء';

  @override
  String get selling => 'البيع';

  @override
  String get creditSales => 'المبيعات الآجلة';

  @override
  String get invoices => 'الفواتير';

  @override
  String get invoiceHistory => 'سجل الفواتير';

  @override
  String get profitReport => 'تقرير الأرباح';

  @override
  String get productProfitReport => 'تقرير أرباح المنتجات';

  @override
  String get admins => 'المشرفون';

  @override
  String get ecommerce => 'المتجر الإلكتروني';

  @override
  String get ecommerceSettings => 'إعدادات المتجر الإلكتروني';

  @override
  String get websiteImages => 'صور الموقع';

  @override
  String get changeLanguage => 'تغيير اللغة';

  @override
  String get toggleTheme => 'تبديل المظهر';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get add => 'إضافة';

  @override
  String get resetSettings => 'إعادة ضبط الإعدادات';

  @override
  String get homeSubtitle => 'نظام إدارة المخزون والمبيعات';

  @override
  String get inventoryDescription => 'تصفح التصنيفات وإدارة المخزون.';

  @override
  String get productsDescription => 'بيع المنتجات ومراجعة سجل الفواتير.';

  @override
  String get customersDescription => 'إدارة العملاء وسجل مديونياتهم.';

  @override
  String get ecommerceDescription => 'إعداد واجهة المتجر والشحن والصور.';

  @override
  String get categoryProducts => 'منتجات التصنيف';

  @override
  String get noProductsInCategory => 'لا توجد منتجات في هذا التصنيف';

  @override
  String get productCreated => 'تم إنشاء المنتج';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get productUpdated => 'تم تحديث المنتج';

  @override
  String get syncPurchasePrice => 'مزامنة سعر الشراء';

  @override
  String get purchasePriceSynchronized => 'تمت مزامنة سعر الشراء';

  @override
  String get noCategoriesFound => 'لا توجد تصنيفات';

  @override
  String get addCategory => 'إضافة تصنيف';

  @override
  String get name => 'الاسم';

  @override
  String get code => 'الرمز';

  @override
  String get inventoryCount => 'كمية المخزون';

  @override
  String get wholesalePrice => 'سعر الجملة';

  @override
  String get purchasePrice => 'سعر الشراء';

  @override
  String get retailPrice => 'سعر التجزئة';

  @override
  String specificationCount(int count) {
    return '$count مواصفات';
  }

  @override
  String productCodeRetail(String code, String price) {
    return 'الرمز: $code • التجزئة: $price';
  }

  @override
  String productCodeStock(String code, int stock) {
    return 'الرمز $code • المخزون $stock';
  }

  @override
  String get noAdminsFound => 'لا يوجد مشرفون';

  @override
  String get addAdmin => 'إضافة مشرف';

  @override
  String get editAdmin => 'تعديل المشرف';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get password => 'كلمة المرور';

  @override
  String get role => 'الدور';

  @override
  String get admin => 'مشرف';

  @override
  String get user => 'مستخدم';

  @override
  String get customerDetails => 'تفاصيل العميل';

  @override
  String get totalCredit => 'إجمالي المديونية';

  @override
  String get paid => 'المدفوع';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String get partiallyPaid => 'مدفوع جزئيًا';

  @override
  String get remaining => 'المتبقي';

  @override
  String get openInvoices => 'الفواتير المفتوحة';

  @override
  String get creditHistory => 'سجل المديونية';

  @override
  String get noCreditInvoices => 'لا توجد فواتير آجلة';

  @override
  String invoiceNumber(String id) {
    return 'الفاتورة $id';
  }

  @override
  String get recordPayment => 'تسجيل دفعة';

  @override
  String get refund => 'مرتجع';

  @override
  String get amount => 'المبلغ';

  @override
  String get refundRecorded => 'تم تسجيل المرتجع';

  @override
  String get searchCustomers => 'البحث بالاسم أو رقم الهاتف';

  @override
  String get noCustomersFound => 'لا يوجد عملاء';

  @override
  String get indebted => 'مدين';

  @override
  String get addCustomer => 'إضافة عميل';

  @override
  String get editCustomer => 'تعديل العميل';

  @override
  String get customerSaved => 'تم حفظ العميل';

  @override
  String get deleteCustomerQuestion => 'حذف العميل؟';

  @override
  String deleteCustomerMessage(String name) {
    return 'هل تريد حذف $name؟ يمكن لواجهة البرمجة استعادة فواتير المديونية.';
  }

  @override
  String get newCreditSale => 'بيع آجل جديد';

  @override
  String get customerName => 'اسم العميل';

  @override
  String get noInvoicesFound => 'لا توجد فواتير';

  @override
  String get walkInCustomer => 'عميل نقدي';

  @override
  String itemCount(int count) {
    return '$count عناصر';
  }

  @override
  String get annualProfit => 'الأرباح السنوية';

  @override
  String get noProfitData => 'لا توجد بيانات أرباح';

  @override
  String get creditSale => 'بيع آجل';

  @override
  String get newSale => 'عملية بيع جديدة';

  @override
  String get customerPhone => 'هاتف العميل';

  @override
  String get sellingDate => 'تاريخ البيع';

  @override
  String get invoiceItems => 'عناصر الفاتورة';

  @override
  String get addAtLeastOneProduct => 'أضف منتجًا واحدًا على الأقل';

  @override
  String stockRetail(int stock, String price) {
    return 'المخزون $stock • التجزئة $price';
  }

  @override
  String get price => 'السعر';

  @override
  String get quantity => 'الكمية';

  @override
  String get discountAmount => 'قيمة الخصم';

  @override
  String get shippingFees => 'رسوم الشحن';

  @override
  String get downPayment => 'الدفعة المقدمة';

  @override
  String get subtotal => 'الإجمالي الفرعي';

  @override
  String get invoiceTotal => 'إجمالي الفاتورة';

  @override
  String get createCreditSale => 'إنشاء بيع آجل';

  @override
  String get completeSale => 'إتمام البيع';

  @override
  String get searchProduct => 'البحث عن منتج';

  @override
  String get productSearchHint => 'الاسم أو الرمز أو رمز QR';

  @override
  String get enterSearchTerm => 'أدخل عبارة للبحث';

  @override
  String get completeRequiredInvoiceFields => 'أكمل حقول الفاتورة المطلوبة';

  @override
  String get creditSaleCreated => 'تم إنشاء البيع الآجل';

  @override
  String get saleCompleted => 'تمت عملية البيع';

  @override
  String get noWebsiteImages => 'لا توجد صور للموقع';

  @override
  String get active => 'نشط';

  @override
  String get inactive => 'غير نشط';

  @override
  String get addWebsiteImage => 'إضافة صورة للموقع';

  @override
  String get editWebsiteImage => 'تعديل صورة الموقع';

  @override
  String get title => 'العنوان';

  @override
  String get targetType => 'نوع الاستهداف';

  @override
  String get category => 'تصنيف';

  @override
  String get product => 'منتج';

  @override
  String get both => 'كلاهما';

  @override
  String get maximumPrice => 'الحد الأقصى للسعر';

  @override
  String get chooseImage => 'اختيار صورة';

  @override
  String get imageSelected => 'تم اختيار الصورة';

  @override
  String get imageRequired => 'الصورة مطلوبة';

  @override
  String maximumCharacters(int count) {
    return 'الحد الأقصى $count حرفًا';
  }

  @override
  String get categoriesTab => 'التصنيفات';

  @override
  String get generalTab => 'عام';

  @override
  String get shippingTab => 'الشحن';

  @override
  String get homePageTab => 'الصفحة الرئيسية';

  @override
  String get noCategoriesAvailable => 'لا توجد تصنيفات متاحة';

  @override
  String get visibleOnWebsite => 'ظاهر على الموقع';

  @override
  String get hidden => 'مخفي';

  @override
  String get hideFromWebsite => 'إخفاء من الموقع';

  @override
  String get showOnWebsite => 'إظهار على الموقع';

  @override
  String get mainLogo => 'الشعار الرئيسي (رابط أو Base64)';

  @override
  String get mainColor => 'اللون الرئيسي';

  @override
  String get freeShippingMinimum => 'الحد الأدنى للشحن المجاني';

  @override
  String get currency => 'العملة';

  @override
  String get saveGeneralSettings => 'حفظ الإعدادات العامة';

  @override
  String get generalSettingsSaved => 'تم حفظ الإعدادات العامة';

  @override
  String get governmentShippingFees => 'رسوم الشحن للمحافظات';

  @override
  String get government => 'المحافظة';

  @override
  String get saveShippingFees => 'حفظ رسوم الشحن';

  @override
  String get completeShippingRows => 'أكمل جميع بيانات الشحن';

  @override
  String get shippingFeesSaved => 'تم حفظ رسوم الشحن';

  @override
  String get homePageCategoriesHelp =>
      'اختر التصنيفات المعروضة في الصفحة الرئيسية للمتجر.';

  @override
  String get saveHomePageCategories => 'حفظ تصنيفات الصفحة الرئيسية';

  @override
  String get homePageCategoriesSaved => 'تم حفظ تصنيفات الصفحة الرئيسية';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get validNumber => 'أدخل رقمًا صحيحًا';

  @override
  String get zeroOrGreater => 'يجب أن تكون القيمة صفرًا أو أكبر';

  @override
  String get greaterThanZero => 'يجب أن تكون القيمة أكبر من صفر';

  @override
  String get sixDigitHexColor => 'استخدم لونًا سداسيًا من ست خانات';

  @override
  String get threeLetterCurrency => 'استخدم رمز عملة من ثلاثة أحرف';

  @override
  String get requestFailed => 'فشل الطلب';

  @override
  String get connectionFailed => 'تعذر الاتصال بالخادم';

  @override
  String get enableOrderNotifications => 'تفعيل إشعارات الطلبات';

  @override
  String get disableOrderNotifications => 'إيقاف إشعارات الطلبات';

  @override
  String get orderNotificationsEnabled =>
      'تم تفعيل إشعارات الطلبات على هذا الجهاز';

  @override
  String get orderNotificationsDisabled =>
      'تم إيقاف إشعارات الطلبات على هذا الجهاز';

  @override
  String get orderNotificationsPermissionDenied =>
      'إذن الإشعارات مرفوض. اسمح به من إعدادات الجهاز.';

  @override
  String get orderNotificationsUnavailable =>
      'إشعارات الطلبات غير متاحة في هذا الإصدار';
}
