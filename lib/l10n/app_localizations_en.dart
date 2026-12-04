// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kapomatic Inventory System';

  @override
  String get brandName => 'KAPOMATIC';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get inventory => 'Inventory';

  @override
  String get products => 'Products';

  @override
  String get customers => 'Customers';

  @override
  String get selling => 'Selling';

  @override
  String get creditSales => 'Credit sales';

  @override
  String get invoices => 'Invoices';

  @override
  String get invoiceHistory => 'Invoice history';

  @override
  String get profitReport => 'Profit report';

  @override
  String get productProfitReport => 'Product profit report';

  @override
  String get admins => 'Admins';

  @override
  String get ecommerce => 'E-commerce';

  @override
  String get ecommerceSettings => 'E-commerce settings';

  @override
  String get websiteImages => 'Website images';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get toggleTheme => 'Toggle theme';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get resetSettings => 'Reset settings';

  @override
  String get homeSubtitle => 'Inventory and sales management system';

  @override
  String get inventoryDescription => 'Browse categories and manage stock.';

  @override
  String get productsDescription =>
      'Sell products and inspect invoice history.';

  @override
  String get customersDescription =>
      'Manage customers and their credit history.';

  @override
  String get ecommerceDescription =>
      'Configure storefront, shipping and images.';

  @override
  String get categoryProducts => 'Category products';

  @override
  String get noProductsInCategory => 'No products in this category';

  @override
  String get productCreated => 'Product created';

  @override
  String get addProduct => 'Add product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get productUpdated => 'Product updated';

  @override
  String get syncPurchasePrice => 'Sync purchase price';

  @override
  String get purchasePriceSynchronized => 'Purchase price synchronized';

  @override
  String get noCategoriesFound => 'No categories found';

  @override
  String get addCategory => 'Add category';

  @override
  String get name => 'Name';

  @override
  String get code => 'Code';

  @override
  String get inventoryCount => 'Inventory count';

  @override
  String get wholesalePrice => 'Wholesale price';

  @override
  String get purchasePrice => 'Purchase price';

  @override
  String get retailPrice => 'Retail price';

  @override
  String specificationCount(int count) {
    return '$count specifications';
  }

  @override
  String productCodeRetail(String code, String price) {
    return 'Code: $code • Retail: $price';
  }

  @override
  String productCodeStock(String code, int stock) {
    return 'Code $code • Stock $stock';
  }

  @override
  String get noAdminsFound => 'No admins found';

  @override
  String get addAdmin => 'Add admin';

  @override
  String get editAdmin => 'Edit admin';

  @override
  String get username => 'Username';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get password => 'Password';

  @override
  String get role => 'Role';

  @override
  String get admin => 'Admin';

  @override
  String get user => 'User';

  @override
  String get customerDetails => 'Customer details';

  @override
  String get totalCredit => 'Total credit';

  @override
  String get paid => 'Paid';

  @override
  String get pending => 'Pending';

  @override
  String get partiallyPaid => 'Partially paid';

  @override
  String get remaining => 'Remaining';

  @override
  String get openInvoices => 'Open invoices';

  @override
  String get creditHistory => 'Credit history';

  @override
  String get noCreditInvoices => 'No credit invoices';

  @override
  String invoiceNumber(String id) {
    return 'Invoice $id';
  }

  @override
  String get recordPayment => 'Record payment';

  @override
  String get refund => 'Refund';

  @override
  String get amount => 'Amount';

  @override
  String get refundRecorded => 'Refund recorded';

  @override
  String get searchCustomers => 'Search by name or phone';

  @override
  String get noCustomersFound => 'No customers found';

  @override
  String get indebted => 'Indebted';

  @override
  String get addCustomer => 'Add customer';

  @override
  String get editCustomer => 'Edit customer';

  @override
  String get customerSaved => 'Customer saved';

  @override
  String get deleteCustomerQuestion => 'Delete customer?';

  @override
  String deleteCustomerMessage(String name) {
    return 'Delete $name? Credit invoices can be restored by the API.';
  }

  @override
  String get newCreditSale => 'New credit sale';

  @override
  String get customerName => 'Customer name';

  @override
  String get noInvoicesFound => 'No invoices found';

  @override
  String get walkInCustomer => 'Walk-in customer';

  @override
  String itemCount(int count) {
    return '$count items';
  }

  @override
  String get annualProfit => 'Annual profit';

  @override
  String get noProfitData => 'No profit data';

  @override
  String get creditSale => 'Credit sale';

  @override
  String get newSale => 'New sale';

  @override
  String get customerPhone => 'Customer phone';

  @override
  String get sellingDate => 'Selling date';

  @override
  String get invoiceItems => 'Invoice items';

  @override
  String get addAtLeastOneProduct => 'Add at least one product';

  @override
  String stockRetail(int stock, String price) {
    return 'Stock $stock • Retail $price';
  }

  @override
  String get price => 'Price';

  @override
  String get quantity => 'Qty';

  @override
  String get discountAmount => 'Discount amount';

  @override
  String get shippingFees => 'Shipping fees';

  @override
  String get downPayment => 'Down payment';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get invoiceTotal => 'Invoice total';

  @override
  String get createCreditSale => 'Create credit sale';

  @override
  String get completeSale => 'Complete sale';

  @override
  String get searchProduct => 'Search product';

  @override
  String get productSearchHint => 'Name, code or QR';

  @override
  String get enterSearchTerm => 'Enter a search term';

  @override
  String get completeRequiredInvoiceFields =>
      'Complete the required invoice fields';

  @override
  String get creditSaleCreated => 'Credit sale created';

  @override
  String get saleCompleted => 'Sale completed';

  @override
  String get noWebsiteImages => 'No website images';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get addWebsiteImage => 'Add website image';

  @override
  String get editWebsiteImage => 'Edit website image';

  @override
  String get title => 'Title';

  @override
  String get targetType => 'Target type';

  @override
  String get category => 'Category';

  @override
  String get product => 'Product';

  @override
  String get both => 'Both';

  @override
  String get maximumPrice => 'Maximum price';

  @override
  String get chooseImage => 'Choose image';

  @override
  String get imageSelected => 'Image selected';

  @override
  String get imageRequired => 'An image is required';

  @override
  String maximumCharacters(int count) {
    return 'Maximum $count characters';
  }

  @override
  String get categoriesTab => 'Categories';

  @override
  String get generalTab => 'General';

  @override
  String get shippingTab => 'Shipping';

  @override
  String get homePageTab => 'Home page';

  @override
  String get noCategoriesAvailable => 'No categories available';

  @override
  String get visibleOnWebsite => 'Visible on website';

  @override
  String get hidden => 'Hidden';

  @override
  String get hideFromWebsite => 'Hide from website';

  @override
  String get showOnWebsite => 'Show on website';

  @override
  String get mainLogo => 'Main logo (URL or base64)';

  @override
  String get mainColor => 'Main color';

  @override
  String get freeShippingMinimum => 'Free shipping minimum amount';

  @override
  String get currency => 'Currency';

  @override
  String get saveGeneralSettings => 'Save general settings';

  @override
  String get generalSettingsSaved => 'General settings saved';

  @override
  String get governmentShippingFees => 'Government shipping fees';

  @override
  String get government => 'Government';

  @override
  String get saveShippingFees => 'Save shipping fees';

  @override
  String get completeShippingRows => 'Complete all shipping rows';

  @override
  String get shippingFeesSaved => 'Shipping fees saved';

  @override
  String get homePageCategoriesHelp =>
      'Choose categories displayed on the storefront home page.';

  @override
  String get saveHomePageCategories => 'Save home page categories';

  @override
  String get homePageCategoriesSaved => 'Home page categories saved';

  @override
  String get requiredField => 'This field is required';

  @override
  String get validNumber => 'Enter a valid number';

  @override
  String get zeroOrGreater => 'Must be zero or greater';

  @override
  String get greaterThanZero => 'Must be greater than zero';

  @override
  String get sixDigitHexColor => 'Use a six-digit hex color';

  @override
  String get threeLetterCurrency => 'Use a three-letter currency code';

  @override
  String get requestFailed => 'Request failed';

  @override
  String get connectionFailed => 'Unable to connect to the server';

  @override
  String get enableOrderNotifications => 'Turn on order notifications';

  @override
  String get disableOrderNotifications => 'Turn off order notifications';

  @override
  String get orderNotificationsEnabled =>
      'Order notifications are on for this device';

  @override
  String get orderNotificationsDisabled =>
      'Order notifications are off for this device';

  @override
  String get orderNotificationsPermissionDenied =>
      'Notification permission is denied. Allow it in the device settings.';

  @override
  String get orderNotificationsUnavailable =>
      'Order notifications are not available in this build';
}
