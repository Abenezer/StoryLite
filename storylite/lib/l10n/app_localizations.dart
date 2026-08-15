// Generated code, do not edit.
import 'package:flutter/foundation.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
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
    Locale('am'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'StoryLite'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @receipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receipts;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @newProduct.
  ///
  /// In en, this message translates to:
  /// **'New Product'**
  String get newProduct;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'New Sale'**
  String get newSale;

  /// No description provided for @saleDetails.
  ///
  /// In en, this message translates to:
  /// **'Sale Details'**
  String get saleDetails;

  /// No description provided for @receiveItems.
  ///
  /// In en, this message translates to:
  /// **'Receive Items'**
  String get receiveItems;

  /// No description provided for @receivingHistory.
  ///
  /// In en, this message translates to:
  /// **'Receiving History'**
  String get receivingHistory;

  /// No description provided for @receiptDetails.
  ///
  /// In en, this message translates to:
  /// **'Receipt Details'**
  String get receiptDetails;

  /// No description provided for @adjustStock.
  ///
  /// In en, this message translates to:
  /// **'Adjust Stock'**
  String get adjustStock;

  /// No description provided for @manageUsers.
  ///
  /// In en, this message translates to:
  /// **'Manage Users'**
  String get manageUsers;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyValue.
  ///
  /// In en, this message translates to:
  /// **'ETB (Ethiopian Birr)'**
  String get currencyValue;

  /// No description provided for @deviceId.
  ///
  /// In en, this message translates to:
  /// **'Device ID'**
  String get deviceId;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @welcomeToStoryLite.
  ///
  /// In en, this message translates to:
  /// **'Welcome to StoryLite'**
  String get welcomeToStoryLite;

  /// No description provided for @setupYourStore.
  ///
  /// In en, this message translates to:
  /// **'Set up your store'**
  String get setupYourStore;

  /// No description provided for @storeName.
  ///
  /// In en, this message translates to:
  /// **'Store Name'**
  String get storeName;

  /// No description provided for @storeNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My Shop'**
  String get storeNameHint;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get yourName;

  /// No description provided for @ownerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Owner name'**
  String get ownerNameHint;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pin;

  /// No description provided for @pinHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a 4+ digit PIN'**
  String get pinHint;

  /// No description provided for @deviceIdHint.
  ///
  /// In en, this message translates to:
  /// **'First device = 1'**
  String get deviceIdHint;

  /// No description provided for @deviceIdDescription.
  ///
  /// In en, this message translates to:
  /// **'If this is the first device, keep it as 1.'**
  String get deviceIdDescription;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @pinMinLength.
  ///
  /// In en, this message translates to:
  /// **'PIN must be at least 4 digits'**
  String get pinMinLength;

  /// No description provided for @mustBePositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Must be a positive number'**
  String get mustBePositiveNumber;

  /// No description provided for @setupFailed.
  ///
  /// In en, this message translates to:
  /// **'Setup failed'**
  String get setupFailed;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get enterPin;

  /// No description provided for @incorrectPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get incorrectPin;

  /// No description provided for @attention.
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get attention;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get lowStock;

  /// No description provided for @expiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring'**
  String get expiring;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get expired;

  /// No description provided for @expiredPrefix.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get expiredPrefix;

  /// No description provided for @productsWithoutSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} product without selling price} other{{count} products without selling price}}'**
  String productsWithoutSellingPrice(int count);

  /// No description provided for @productsNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} product needs attention} other{{count} products need attention}}'**
  String productsNeedAttention(int count);

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @todaysActivity.
  ///
  /// In en, this message translates to:
  /// **'Today\'s activity'**
  String get todaysActivity;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivity;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @cogs.
  ///
  /// In en, this message translates to:
  /// **'COGS'**
  String get cogs;

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} transaction} other{{count} transactions}}'**
  String transactions(int count);

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @receiptsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} receipt} other{{count} receipts}}'**
  String receiptsCount(int count);

  /// No description provided for @adjustments.
  ///
  /// In en, this message translates to:
  /// **'Adjustments'**
  String get adjustments;

  /// No description provided for @viewStock.
  ///
  /// In en, this message translates to:
  /// **'View Stock'**
  String get viewStock;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @mon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get sat;

  /// No description provided for @sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sun;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String daysAgo(int count);

  /// No description provided for @searchProductHint.
  ///
  /// In en, this message translates to:
  /// **'Search product name or code (SKU)'**
  String get searchProductHint;

  /// No description provided for @frequentlySold.
  ///
  /// In en, this message translates to:
  /// **'Frequently Sold'**
  String get frequentlySold;

  /// No description provided for @allProducts.
  ///
  /// In en, this message translates to:
  /// **'All Products'**
  String get allProducts;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Search results ({count})'**
  String searchResults(int count);

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @stockCount.
  ///
  /// In en, this message translates to:
  /// **'Stock: {count} {unit}'**
  String stockCount(num count, String unit);

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} Item} other{{count} Items}}'**
  String itemCount(int count);

  /// No description provided for @completeSale.
  ///
  /// In en, this message translates to:
  /// **'Complete Sale'**
  String get completeSale;

  /// No description provided for @reviewSale.
  ///
  /// In en, this message translates to:
  /// **'Review sale'**
  String get reviewSale;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmpty;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @additionalOptions.
  ///
  /// In en, this message translates to:
  /// **'Additional options'**
  String get additionalOptions;

  /// No description provided for @additionalOptionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Customer, payment method, discount, and notes arrive soon.'**
  String get additionalOptionsDesc;

  /// No description provided for @completing.
  ///
  /// In en, this message translates to:
  /// **'Completing...'**
  String get completing;

  /// No description provided for @enterValidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity'**
  String get enterValidQuantity;

  /// No description provided for @enterValidPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price'**
  String get enterValidPrice;

  /// No description provided for @quantityWithUnit.
  ///
  /// In en, this message translates to:
  /// **'Quantity ({unit})'**
  String quantityWithUnit(String unit);

  /// No description provided for @unitPriceEtb.
  ///
  /// In en, this message translates to:
  /// **'Unit Price (ETB)'**
  String get unitPriceEtb;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @setPrice.
  ///
  /// In en, this message translates to:
  /// **'Set Price'**
  String get setPrice;

  /// No description provided for @listPrice.
  ///
  /// In en, this message translates to:
  /// **'List price: {price}'**
  String listPrice(String price);

  /// No description provided for @each.
  ///
  /// In en, this message translates to:
  /// **'each'**
  String get each;

  /// No description provided for @priceOverride.
  ///
  /// In en, this message translates to:
  /// **'(override)'**
  String get priceOverride;

  /// No description provided for @saleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sale completed'**
  String get saleCompleted;

  /// No description provided for @noSalesYet.
  ///
  /// In en, this message translates to:
  /// **'No sales yet'**
  String get noSalesYet;

  /// No description provided for @createFirstSale.
  ///
  /// In en, this message translates to:
  /// **'Create your first sale to get started'**
  String get createFirstSale;

  /// No description provided for @saleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} sale} other{{count} sales}}'**
  String saleCount(int count);

  /// No description provided for @voided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get voided;

  /// No description provided for @voidSale.
  ///
  /// In en, this message translates to:
  /// **'Void Sale'**
  String get voidSale;

  /// No description provided for @voidSaleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Void sale {refNo}? Stock will be restored.'**
  String voidSaleConfirm(String refNo);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @voidButton.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get voidButton;

  /// No description provided for @saleVoidedStockRestored.
  ///
  /// In en, this message translates to:
  /// **'Sale voided, stock restored'**
  String get saleVoidedStockRestored;

  /// No description provided for @saleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Sale not found'**
  String get saleNotFound;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @frequentlyReceived.
  ///
  /// In en, this message translates to:
  /// **'Frequently Received'**
  String get frequentlyReceived;

  /// No description provided for @addedStock.
  ///
  /// In en, this message translates to:
  /// **'Added: +{qty} @ {price}'**
  String addedStock(String qty, String price);

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @receive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receive;

  /// No description provided for @productAndUnitCount.
  ///
  /// In en, this message translates to:
  /// **'{productCount, plural, =1{{productCount} Product} other{{productCount} Products}} | {unitCount} Units'**
  String productAndUnitCount(int productCount, String unitCount);

  /// No description provided for @postReceipt.
  ///
  /// In en, this message translates to:
  /// **'Post Receipt'**
  String get postReceipt;

  /// No description provided for @receivingSummary.
  ///
  /// In en, this message translates to:
  /// **'Receiving Summary'**
  String get receivingSummary;

  /// No description provided for @noItemsReceived.
  ///
  /// In en, this message translates to:
  /// **'No items received yet'**
  String get noItemsReceived;

  /// No description provided for @posting.
  ///
  /// In en, this message translates to:
  /// **'Posting...'**
  String get posting;

  /// No description provided for @additionalDetails.
  ///
  /// In en, this message translates to:
  /// **'Additional Details'**
  String get additionalDetails;

  /// No description provided for @supplierOptional.
  ///
  /// In en, this message translates to:
  /// **'Supplier (optional)'**
  String get supplierOptional;

  /// No description provided for @receiptDate.
  ///
  /// In en, this message translates to:
  /// **'Receipt Date'**
  String get receiptDate;

  /// No description provided for @referenceFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Reference number and other receipt fields are not required in this version.'**
  String get referenceFieldNote;

  /// No description provided for @unitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get unitsLabel;

  /// No description provided for @enterValidCostPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid cost price'**
  String get enterValidCostPrice;

  /// No description provided for @receivedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Received Quantity ({unit})'**
  String receivedQuantity(String unit);

  /// No description provided for @unitCostEtb.
  ///
  /// In en, this message translates to:
  /// **'Unit Cost (ETB)'**
  String get unitCostEtb;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'Current Stock: {qty} {unit}'**
  String currentStock(String qty, String unit);

  /// No description provided for @itemsReceivedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Items received successfully'**
  String get itemsReceivedSuccessfully;

  /// No description provided for @noReceiptsYet.
  ///
  /// In en, this message translates to:
  /// **'No receipts yet'**
  String get noReceiptsYet;

  /// No description provided for @receivedItemsWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Received items will appear here'**
  String get receivedItemsWillAppear;

  /// No description provided for @newReceipt.
  ///
  /// In en, this message translates to:
  /// **'New Receipt'**
  String get newReceipt;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get searchProducts;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @noProductsYet.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsYet;

  /// No description provided for @productsAfterReceiving.
  ///
  /// In en, this message translates to:
  /// **'Products will appear after receiving items'**
  String get productsAfterReceiving;

  /// No description provided for @noPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get noPrice;

  /// No description provided for @expiredProduct.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredProduct;

  /// No description provided for @expiresDate.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String expiresDate(String date);

  /// No description provided for @expPrefix.
  ///
  /// In en, this message translates to:
  /// **'Exp: {date}'**
  String expPrefix(String date);

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productName;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @costPrice.
  ///
  /// In en, this message translates to:
  /// **'Cost Price (ETB)'**
  String get costPrice;

  /// No description provided for @sellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling Price (ETB)'**
  String get sellingPrice;

  /// No description provided for @lowStockThreshold.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Threshold'**
  String get lowStockThreshold;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @allowPriceOverride.
  ///
  /// In en, this message translates to:
  /// **'Allow Price Override'**
  String get allowPriceOverride;

  /// No description provided for @allowPriceOverrideDesc.
  ///
  /// In en, this message translates to:
  /// **'Operator can change price at point of sale'**
  String get allowPriceOverrideDesc;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @createProduct.
  ///
  /// In en, this message translates to:
  /// **'Create Product'**
  String get createProduct;

  /// No description provided for @updateProduct.
  ///
  /// In en, this message translates to:
  /// **'Update Product'**
  String get updateProduct;

  /// No description provided for @activateProduct.
  ///
  /// In en, this message translates to:
  /// **'Activate Product'**
  String get activateProduct;

  /// No description provided for @deactivateProduct.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Product'**
  String get deactivateProduct;

  /// No description provided for @productActivated.
  ///
  /// In en, this message translates to:
  /// **'Product activated'**
  String get productActivated;

  /// No description provided for @productDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Product deactivated'**
  String get productDeactivated;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get newCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @noCategoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get noCategoriesYet;

  /// No description provided for @newUnit.
  ///
  /// In en, this message translates to:
  /// **'New Unit'**
  String get newUnit;

  /// No description provided for @unitNameHint.
  ///
  /// In en, this message translates to:
  /// **'Unit name (e.g. Box)'**
  String get unitNameHint;

  /// No description provided for @symbolHint.
  ///
  /// In en, this message translates to:
  /// **'Symbol (e.g. bx)'**
  String get symbolHint;

  /// No description provided for @allowsDecimals.
  ///
  /// In en, this message translates to:
  /// **'Allows Decimals'**
  String get allowsDecimals;

  /// No description provided for @builtIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get builtIn;

  /// No description provided for @customUnit.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customUnit;

  /// No description provided for @addCustomUnit.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Unit'**
  String get addCustomUnit;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @noProductsInStock.
  ///
  /// In en, this message translates to:
  /// **'No products in stock'**
  String get noProductsInStock;

  /// No description provided for @currentStockCount.
  ///
  /// In en, this message translates to:
  /// **'Current stock: {count}'**
  String currentStockCount(String count);

  /// No description provided for @quantityChange.
  ///
  /// In en, this message translates to:
  /// **'Quantity Change'**
  String get quantityChange;

  /// No description provided for @quantityChangeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. +5 or -3'**
  String get quantityChangeHint;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @reasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Damaged, recount, expired'**
  String get reasonHint;

  /// No description provided for @movementHistory.
  ///
  /// In en, this message translates to:
  /// **'Movement History'**
  String get movementHistory;

  /// No description provided for @noMovementsYet.
  ///
  /// In en, this message translates to:
  /// **'No movements yet'**
  String get noMovementsYet;

  /// No description provided for @enterQuantityChange.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity change'**
  String get enterQuantityChange;

  /// No description provided for @enterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get enterValidNumber;

  /// No description provided for @enterReason.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason'**
  String get enterReason;

  /// No description provided for @stockAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Stock adjusted'**
  String get stockAdjusted;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @operators.
  ///
  /// In en, this message translates to:
  /// **'Operators'**
  String get operators;

  /// No description provided for @noOperatorsYet.
  ///
  /// In en, this message translates to:
  /// **'No operators yet'**
  String get noOperatorsYet;

  /// No description provided for @operator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get operator;

  /// No description provided for @addOperator.
  ///
  /// In en, this message translates to:
  /// **'Add Operator'**
  String get addOperator;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @pinWithDigits.
  ///
  /// In en, this message translates to:
  /// **'PIN (4+ digits)'**
  String get pinWithDigits;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmPin;

  /// No description provided for @pinsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get pinsDoNotMatch;

  /// No description provided for @deleteOperator.
  ///
  /// In en, this message translates to:
  /// **'Delete Operator'**
  String get deleteOperator;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @amharic.
  ///
  /// In en, this message translates to:
  /// **'አማርኛ'**
  String get amharic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @allEvents.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allEvents;

  /// No description provided for @eventSaleCreated.
  ///
  /// In en, this message translates to:
  /// **'Sale created'**
  String get eventSaleCreated;

  /// No description provided for @eventSaleVoided.
  ///
  /// In en, this message translates to:
  /// **'Sale voided'**
  String get eventSaleVoided;

  /// No description provided for @eventReceivingCreated.
  ///
  /// In en, this message translates to:
  /// **'Items received'**
  String get eventReceivingCreated;

  /// No description provided for @eventStockAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Stock adjusted'**
  String get eventStockAdjusted;

  /// No description provided for @eventProductCreated.
  ///
  /// In en, this message translates to:
  /// **'Product created'**
  String get eventProductCreated;

  /// No description provided for @eventProductUpdated.
  ///
  /// In en, this message translates to:
  /// **'Product updated'**
  String get eventProductUpdated;

  /// No description provided for @eventCategoryCreated.
  ///
  /// In en, this message translates to:
  /// **'Category created'**
  String get eventCategoryCreated;

  /// No description provided for @eventUnitCreated.
  ///
  /// In en, this message translates to:
  /// **'Unit created'**
  String get eventUnitCreated;

  /// No description provided for @eventUserCreated.
  ///
  /// In en, this message translates to:
  /// **'User created'**
  String get eventUserCreated;

  /// No description provided for @eventUserDeleted.
  ///
  /// In en, this message translates to:
  /// **'User deleted'**
  String get eventUserDeleted;

  /// No description provided for @createdBy.
  ///
  /// In en, this message translates to:
  /// **'Created by {name}'**
  String createdBy(String name);

  /// No description provided for @noActivityYet.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get noActivityYet;

  /// No description provided for @noActivityMatches.
  ///
  /// In en, this message translates to:
  /// **'No activity matches this filter'**
  String get noActivityMatches;

  /// No description provided for @deviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Device {id}'**
  String deviceLabel(int id);

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;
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
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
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
