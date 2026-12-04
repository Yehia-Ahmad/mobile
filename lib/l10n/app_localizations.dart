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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Kapomatic Inventory System'**
  String get appTitle;

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'KAPOMATIC'**
  String get brandName;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @selling.
  ///
  /// In en, this message translates to:
  /// **'Selling'**
  String get selling;

  /// No description provided for @creditSales.
  ///
  /// In en, this message translates to:
  /// **'Credit sales'**
  String get creditSales;

  /// No description provided for @invoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoices;

  /// No description provided for @invoiceHistory.
  ///
  /// In en, this message translates to:
  /// **'Invoice history'**
  String get invoiceHistory;

  /// No description provided for @profitReport.
  ///
  /// In en, this message translates to:
  /// **'Profit report'**
  String get profitReport;

  /// No description provided for @productProfitReport.
  ///
  /// In en, this message translates to:
  /// **'Product profit report'**
  String get productProfitReport;

  /// No description provided for @admins.
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get admins;

  /// No description provided for @ecommerce.
  ///
  /// In en, this message translates to:
  /// **'E-commerce'**
  String get ecommerce;

  /// No description provided for @ecommerceSettings.
  ///
  /// In en, this message translates to:
  /// **'E-commerce settings'**
  String get ecommerceSettings;

  /// No description provided for @websiteImages.
  ///
  /// In en, this message translates to:
  /// **'Website images'**
  String get websiteImages;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get toggleTheme;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset settings'**
  String get resetSettings;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory and sales management system'**
  String get homeSubtitle;

  /// No description provided for @inventoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Browse categories and manage stock.'**
  String get inventoryDescription;

  /// No description provided for @productsDescription.
  ///
  /// In en, this message translates to:
  /// **'Sell products and inspect invoice history.'**
  String get productsDescription;

  /// No description provided for @customersDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage customers and their credit history.'**
  String get customersDescription;

  /// No description provided for @ecommerceDescription.
  ///
  /// In en, this message translates to:
  /// **'Configure storefront, shipping and images.'**
  String get ecommerceDescription;

  /// No description provided for @categoryProducts.
  ///
  /// In en, this message translates to:
  /// **'Category products'**
  String get categoryProducts;

  /// No description provided for @noProductsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No products in this category'**
  String get noProductsInCategory;

  /// No description provided for @productCreated.
  ///
  /// In en, this message translates to:
  /// **'Product created'**
  String get productCreated;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @productUpdated.
  ///
  /// In en, this message translates to:
  /// **'Product updated'**
  String get productUpdated;

  /// No description provided for @syncPurchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Sync purchase price'**
  String get syncPurchasePrice;

  /// No description provided for @purchasePriceSynchronized.
  ///
  /// In en, this message translates to:
  /// **'Purchase price synchronized'**
  String get purchasePriceSynchronized;

  /// No description provided for @noCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No categories found'**
  String get noCategoriesFound;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @inventoryCount.
  ///
  /// In en, this message translates to:
  /// **'Inventory count'**
  String get inventoryCount;

  /// No description provided for @wholesalePrice.
  ///
  /// In en, this message translates to:
  /// **'Wholesale price'**
  String get wholesalePrice;

  /// No description provided for @purchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase price'**
  String get purchasePrice;

  /// No description provided for @retailPrice.
  ///
  /// In en, this message translates to:
  /// **'Retail price'**
  String get retailPrice;

  /// No description provided for @specificationCount.
  ///
  /// In en, this message translates to:
  /// **'{count} specifications'**
  String specificationCount(int count);

  /// No description provided for @productCodeRetail.
  ///
  /// In en, this message translates to:
  /// **'Code: {code} • Retail: {price}'**
  String productCodeRetail(String code, String price);

  /// No description provided for @productCodeStock.
  ///
  /// In en, this message translates to:
  /// **'Code {code} • Stock {stock}'**
  String productCodeStock(String code, int stock);

  /// No description provided for @noAdminsFound.
  ///
  /// In en, this message translates to:
  /// **'No admins found'**
  String get noAdminsFound;

  /// No description provided for @addAdmin.
  ///
  /// In en, this message translates to:
  /// **'Add admin'**
  String get addAdmin;

  /// No description provided for @editAdmin.
  ///
  /// In en, this message translates to:
  /// **'Edit admin'**
  String get editAdmin;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @customerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer details'**
  String get customerDetails;

  /// No description provided for @totalCredit.
  ///
  /// In en, this message translates to:
  /// **'Total credit'**
  String get totalCredit;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @partiallyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partially paid'**
  String get partiallyPaid;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @openInvoices.
  ///
  /// In en, this message translates to:
  /// **'Open invoices'**
  String get openInvoices;

  /// No description provided for @creditHistory.
  ///
  /// In en, this message translates to:
  /// **'Credit history'**
  String get creditHistory;

  /// No description provided for @noCreditInvoices.
  ///
  /// In en, this message translates to:
  /// **'No credit invoices'**
  String get noCreditInvoices;

  /// No description provided for @invoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice {id}'**
  String invoiceNumber(String id);

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @refund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refund;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @refundRecorded.
  ///
  /// In en, this message translates to:
  /// **'Refund recorded'**
  String get refundRecorded;

  /// No description provided for @searchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get searchCustomers;

  /// No description provided for @noCustomersFound.
  ///
  /// In en, this message translates to:
  /// **'No customers found'**
  String get noCustomersFound;

  /// No description provided for @indebted.
  ///
  /// In en, this message translates to:
  /// **'Indebted'**
  String get indebted;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomer;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// No description provided for @customerSaved.
  ///
  /// In en, this message translates to:
  /// **'Customer saved'**
  String get customerSaved;

  /// No description provided for @deleteCustomerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete customer?'**
  String get deleteCustomerQuestion;

  /// No description provided for @deleteCustomerMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? Credit invoices can be restored by the API.'**
  String deleteCustomerMessage(String name);

  /// No description provided for @newCreditSale.
  ///
  /// In en, this message translates to:
  /// **'New credit sale'**
  String get newCreditSale;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerName;

  /// No description provided for @noInvoicesFound.
  ///
  /// In en, this message translates to:
  /// **'No invoices found'**
  String get noInvoicesFound;

  /// No description provided for @walkInCustomer.
  ///
  /// In en, this message translates to:
  /// **'Walk-in customer'**
  String get walkInCustomer;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemCount(int count);

  /// No description provided for @annualProfit.
  ///
  /// In en, this message translates to:
  /// **'Annual profit'**
  String get annualProfit;

  /// No description provided for @noProfitData.
  ///
  /// In en, this message translates to:
  /// **'No profit data'**
  String get noProfitData;

  /// No description provided for @creditSale.
  ///
  /// In en, this message translates to:
  /// **'Credit sale'**
  String get creditSale;

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get newSale;

  /// No description provided for @customerPhone.
  ///
  /// In en, this message translates to:
  /// **'Customer phone'**
  String get customerPhone;

  /// No description provided for @sellingDate.
  ///
  /// In en, this message translates to:
  /// **'Selling date'**
  String get sellingDate;

  /// No description provided for @invoiceItems.
  ///
  /// In en, this message translates to:
  /// **'Invoice items'**
  String get invoiceItems;

  /// No description provided for @addAtLeastOneProduct.
  ///
  /// In en, this message translates to:
  /// **'Add at least one product'**
  String get addAtLeastOneProduct;

  /// No description provided for @stockRetail.
  ///
  /// In en, this message translates to:
  /// **'Stock {stock} • Retail {price}'**
  String stockRetail(int stock, String price);

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get quantity;

  /// No description provided for @discountAmount.
  ///
  /// In en, this message translates to:
  /// **'Discount amount'**
  String get discountAmount;

  /// No description provided for @shippingFees.
  ///
  /// In en, this message translates to:
  /// **'Shipping fees'**
  String get shippingFees;

  /// No description provided for @downPayment.
  ///
  /// In en, this message translates to:
  /// **'Down payment'**
  String get downPayment;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @invoiceTotal.
  ///
  /// In en, this message translates to:
  /// **'Invoice total'**
  String get invoiceTotal;

  /// No description provided for @createCreditSale.
  ///
  /// In en, this message translates to:
  /// **'Create credit sale'**
  String get createCreditSale;

  /// No description provided for @completeSale.
  ///
  /// In en, this message translates to:
  /// **'Complete sale'**
  String get completeSale;

  /// No description provided for @searchProduct.
  ///
  /// In en, this message translates to:
  /// **'Search product'**
  String get searchProduct;

  /// No description provided for @productSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, code or QR'**
  String get productSearchHint;

  /// No description provided for @enterSearchTerm.
  ///
  /// In en, this message translates to:
  /// **'Enter a search term'**
  String get enterSearchTerm;

  /// No description provided for @completeRequiredInvoiceFields.
  ///
  /// In en, this message translates to:
  /// **'Complete the required invoice fields'**
  String get completeRequiredInvoiceFields;

  /// No description provided for @creditSaleCreated.
  ///
  /// In en, this message translates to:
  /// **'Credit sale created'**
  String get creditSaleCreated;

  /// No description provided for @saleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sale completed'**
  String get saleCompleted;

  /// No description provided for @noWebsiteImages.
  ///
  /// In en, this message translates to:
  /// **'No website images'**
  String get noWebsiteImages;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @addWebsiteImage.
  ///
  /// In en, this message translates to:
  /// **'Add website image'**
  String get addWebsiteImage;

  /// No description provided for @editWebsiteImage.
  ///
  /// In en, this message translates to:
  /// **'Edit website image'**
  String get editWebsiteImage;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @targetType.
  ///
  /// In en, this message translates to:
  /// **'Target type'**
  String get targetType;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @both.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get both;

  /// No description provided for @maximumPrice.
  ///
  /// In en, this message translates to:
  /// **'Maximum price'**
  String get maximumPrice;

  /// No description provided for @chooseImage.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get chooseImage;

  /// No description provided for @imageSelected.
  ///
  /// In en, this message translates to:
  /// **'Image selected'**
  String get imageSelected;

  /// No description provided for @imageRequired.
  ///
  /// In en, this message translates to:
  /// **'An image is required'**
  String get imageRequired;

  /// No description provided for @maximumCharacters.
  ///
  /// In en, this message translates to:
  /// **'Maximum {count} characters'**
  String maximumCharacters(int count);

  /// No description provided for @categoriesTab.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTab;

  /// No description provided for @generalTab.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalTab;

  /// No description provided for @shippingTab.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get shippingTab;

  /// No description provided for @homePageTab.
  ///
  /// In en, this message translates to:
  /// **'Home page'**
  String get homePageTab;

  /// No description provided for @noCategoriesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No categories available'**
  String get noCategoriesAvailable;

  /// No description provided for @visibleOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visible on website'**
  String get visibleOnWebsite;

  /// No description provided for @hidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hidden;

  /// No description provided for @hideFromWebsite.
  ///
  /// In en, this message translates to:
  /// **'Hide from website'**
  String get hideFromWebsite;

  /// No description provided for @showOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'Show on website'**
  String get showOnWebsite;

  /// No description provided for @mainLogo.
  ///
  /// In en, this message translates to:
  /// **'Main logo (URL or base64)'**
  String get mainLogo;

  /// No description provided for @mainColor.
  ///
  /// In en, this message translates to:
  /// **'Main color'**
  String get mainColor;

  /// No description provided for @freeShippingMinimum.
  ///
  /// In en, this message translates to:
  /// **'Free shipping minimum amount'**
  String get freeShippingMinimum;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @saveGeneralSettings.
  ///
  /// In en, this message translates to:
  /// **'Save general settings'**
  String get saveGeneralSettings;

  /// No description provided for @generalSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'General settings saved'**
  String get generalSettingsSaved;

  /// No description provided for @governmentShippingFees.
  ///
  /// In en, this message translates to:
  /// **'Government shipping fees'**
  String get governmentShippingFees;

  /// No description provided for @government.
  ///
  /// In en, this message translates to:
  /// **'Government'**
  String get government;

  /// No description provided for @saveShippingFees.
  ///
  /// In en, this message translates to:
  /// **'Save shipping fees'**
  String get saveShippingFees;

  /// No description provided for @completeShippingRows.
  ///
  /// In en, this message translates to:
  /// **'Complete all shipping rows'**
  String get completeShippingRows;

  /// No description provided for @shippingFeesSaved.
  ///
  /// In en, this message translates to:
  /// **'Shipping fees saved'**
  String get shippingFeesSaved;

  /// No description provided for @homePageCategoriesHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose categories displayed on the storefront home page.'**
  String get homePageCategoriesHelp;

  /// No description provided for @saveHomePageCategories.
  ///
  /// In en, this message translates to:
  /// **'Save home page categories'**
  String get saveHomePageCategories;

  /// No description provided for @homePageCategoriesSaved.
  ///
  /// In en, this message translates to:
  /// **'Home page categories saved'**
  String get homePageCategoriesSaved;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @validNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get validNumber;

  /// No description provided for @zeroOrGreater.
  ///
  /// In en, this message translates to:
  /// **'Must be zero or greater'**
  String get zeroOrGreater;

  /// No description provided for @greaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Must be greater than zero'**
  String get greaterThanZero;

  /// No description provided for @sixDigitHexColor.
  ///
  /// In en, this message translates to:
  /// **'Use a six-digit hex color'**
  String get sixDigitHexColor;

  /// No description provided for @threeLetterCurrency.
  ///
  /// In en, this message translates to:
  /// **'Use a three-letter currency code'**
  String get threeLetterCurrency;

  /// No description provided for @requestFailed.
  ///
  /// In en, this message translates to:
  /// **'Request failed'**
  String get requestFailed;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the server'**
  String get connectionFailed;

  /// No description provided for @enableOrderNotifications.
  ///
  /// In en, this message translates to:
  /// **'Turn on order notifications'**
  String get enableOrderNotifications;

  /// No description provided for @disableOrderNotifications.
  ///
  /// In en, this message translates to:
  /// **'Turn off order notifications'**
  String get disableOrderNotifications;

  /// No description provided for @orderNotificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Order notifications are on for this device'**
  String get orderNotificationsEnabled;

  /// No description provided for @orderNotificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Order notifications are off for this device'**
  String get orderNotificationsDisabled;

  /// No description provided for @orderNotificationsPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is denied. Allow it in the device settings.'**
  String get orderNotificationsPermissionDenied;

  /// No description provided for @orderNotificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Order notifications are not available in this build'**
  String get orderNotificationsUnavailable;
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
