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

  /// No description provided for @receiving.
  ///
  /// In en, this message translates to:
  /// **'Receiving'**
  String get receiving;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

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

  /// No description provided for @newItem.
  ///
  /// In en, this message translates to:
  /// **'New Item'**
  String get newItem;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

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

  /// No description provided for @receivingDetails.
  ///
  /// In en, this message translates to:
  /// **'Receiving Details'**
  String get receivingDetails;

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

  /// No description provided for @storeType.
  ///
  /// In en, this message translates to:
  /// **'Store Type'**
  String get storeType;

  /// No description provided for @storeTypeShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get storeTypeShop;

  /// No description provided for @storeTypeBoutique.
  ///
  /// In en, this message translates to:
  /// **'Boutique'**
  String get storeTypeBoutique;

  /// No description provided for @storeTypeConstructionSupply.
  ///
  /// In en, this message translates to:
  /// **'Construction Supply'**
  String get storeTypeConstructionSupply;

  /// No description provided for @storeTypeHardwareStore.
  ///
  /// In en, this message translates to:
  /// **'Hardware Store'**
  String get storeTypeHardwareStore;

  /// No description provided for @storeTypeStationery.
  ///
  /// In en, this message translates to:
  /// **'Stationery'**
  String get storeTypeStationery;

  /// No description provided for @storeTypeGrocery.
  ///
  /// In en, this message translates to:
  /// **'Grocery'**
  String get storeTypeGrocery;

  /// No description provided for @storeTypePharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get storeTypePharmacy;

  /// No description provided for @storeTypeElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get storeTypeElectronics;

  /// No description provided for @storeTypeRestaurantCafe.
  ///
  /// In en, this message translates to:
  /// **'Restaurant / Café'**
  String get storeTypeRestaurantCafe;

  /// No description provided for @storeTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get storeTypeOther;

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

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @phoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0911 222 333'**
  String get phoneNumberHint;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify And Continue'**
  String get verifyAndContinue;

  /// No description provided for @otpCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpCode;

  /// No description provided for @otpHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit code from SMS'**
  String get otpHint;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Ethiopian phone number'**
  String get invalidPhone;

  /// No description provided for @invalidOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get invalidOtp;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Code sent to {phone}'**
  String codeSentTo(String phone);

  /// No description provided for @resendInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String resendInSeconds(int seconds);

  /// No description provided for @attemptsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Wrong code. {attempts} attempt(s) remaining.'**
  String attemptsRemaining(int attempts);

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Send a new code.'**
  String get tooManyAttempts;

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'The code expired. Send a new one.'**
  String get codeExpired;

  /// No description provided for @otpSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the code: {error}'**
  String otpSendFailed(String error);

  /// No description provided for @otpVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the code: {error}'**
  String otpVerifyFailed(String error);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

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

  /// No description provided for @itemsWithoutSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item without selling price} other{{count} items without selling price}}'**
  String itemsWithoutSellingPrice(int count);

  /// No description provided for @itemsNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item needs attention} other{{count} items need attention}}'**
  String itemsNeedAttention(int count);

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

  /// No description provided for @receivingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} receiving} other{{count} receivings}}'**
  String receivingsCount(int count);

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

  /// No description provided for @searchItemHint.
  ///
  /// In en, this message translates to:
  /// **'Search item name or code (SKU)'**
  String get searchItemHint;

  /// No description provided for @frequentlySold.
  ///
  /// In en, this message translates to:
  /// **'Frequently Sold'**
  String get frequentlySold;

  /// No description provided for @allItems.
  ///
  /// In en, this message translates to:
  /// **'All Items'**
  String get allItems;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Search results ({count})'**
  String searchResults(int count);

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noItemsFound;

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

  /// No description provided for @itemAndUnitCount.
  ///
  /// In en, this message translates to:
  /// **'{itemCount, plural, =1{{itemCount} Item} other{{itemCount} Items}} | {unitCount} Units'**
  String itemAndUnitCount(int itemCount, String unitCount);

  /// No description provided for @postReceiving.
  ///
  /// In en, this message translates to:
  /// **'Post Receiving'**
  String get postReceiving;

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

  /// No description provided for @receivingDate.
  ///
  /// In en, this message translates to:
  /// **'Receiving Date'**
  String get receivingDate;

  /// No description provided for @referenceFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Reference number and other receiving fields are not required in this version.'**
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

  /// No description provided for @noReceivingsYet.
  ///
  /// In en, this message translates to:
  /// **'No receiving yet'**
  String get noReceivingsYet;

  /// No description provided for @receivedItemsWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Received items will appear here'**
  String get receivedItemsWillAppear;

  /// No description provided for @newReceiving.
  ///
  /// In en, this message translates to:
  /// **'New Receiving'**
  String get newReceiving;

  /// No description provided for @searchItems.
  ///
  /// In en, this message translates to:
  /// **'Search items...'**
  String get searchItems;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @noItemsYet.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get noItemsYet;

  /// No description provided for @itemsAfterReceiving.
  ///
  /// In en, this message translates to:
  /// **'Items will appear after receiving'**
  String get itemsAfterReceiving;

  /// No description provided for @noPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get noPrice;

  /// No description provided for @expiredItem.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredItem;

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

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemName;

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

  /// No description provided for @createItem.
  ///
  /// In en, this message translates to:
  /// **'Create Item'**
  String get createItem;

  /// No description provided for @updateItem.
  ///
  /// In en, this message translates to:
  /// **'Update Item'**
  String get updateItem;

  /// No description provided for @activateItem.
  ///
  /// In en, this message translates to:
  /// **'Activate Item'**
  String get activateItem;

  /// No description provided for @deactivateItem.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Item'**
  String get deactivateItem;

  /// No description provided for @itemActivated.
  ///
  /// In en, this message translates to:
  /// **'Item activated'**
  String get itemActivated;

  /// No description provided for @itemDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Item deactivated'**
  String get itemDeactivated;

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

  /// No description provided for @noItemsInStock.
  ///
  /// In en, this message translates to:
  /// **'No items in stock'**
  String get noItemsInStock;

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

  /// No description provided for @eventItemCreated.
  ///
  /// In en, this message translates to:
  /// **'Item created'**
  String get eventItemCreated;

  /// No description provided for @eventItemUpdated.
  ///
  /// In en, this message translates to:
  /// **'Item updated'**
  String get eventItemUpdated;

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

  /// No description provided for @patchNumber.
  ///
  /// In en, this message translates to:
  /// **'Patch {number}'**
  String patchNumber(int number);

  /// No description provided for @chooseCustomerForCreditSale.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer for a credit sale'**
  String get chooseCustomerForCreditSale;

  /// No description provided for @saleCompletedExpiredWarning.
  ///
  /// In en, this message translates to:
  /// **'Sale completed. Warning: sold expired stock of {names}'**
  String saleCompletedExpiredWarning(String names);

  /// No description provided for @errorDetail.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorDetail(String error);

  /// No description provided for @onlyCountInStock.
  ///
  /// In en, this message translates to:
  /// **'Only {count} {unit} in stock'**
  String onlyCountInStock(num count, String unit);

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @cartIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cart is empty'**
  String get cartIsEmpty;

  /// No description provided for @tapItemsToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap items on the left to add them'**
  String get tapItemsToAdd;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @showZeroSalesDays.
  ///
  /// In en, this message translates to:
  /// **'Show zero-sales days'**
  String get showZeroSalesDays;

  /// No description provided for @noSales.
  ///
  /// In en, this message translates to:
  /// **'No sales'**
  String get noSales;

  /// No description provided for @itemsAndRevenue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item} other{{count} items}} · {revenue}'**
  String itemsAndRevenue(int count, String revenue);

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @invoiceVoided.
  ///
  /// In en, this message translates to:
  /// **'Invoice — VOIDED'**
  String get invoiceVoided;

  /// No description provided for @storeWithName.
  ///
  /// In en, this message translates to:
  /// **'Store: {name}'**
  String storeWithName(String name);

  /// No description provided for @invoiceRefNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice #: {refNo}'**
  String invoiceRefNo(String refNo);

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String dateLabel(String date);

  /// No description provided for @customerWithName.
  ///
  /// In en, this message translates to:
  /// **'Customer: {name}'**
  String customerWithName(String name);

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get unitPrice;

  /// No description provided for @lineTotal.
  ///
  /// In en, this message translates to:
  /// **'Line Total'**
  String get lineTotal;

  /// No description provided for @totalWithAmount.
  ///
  /// In en, this message translates to:
  /// **'Total: {amount}'**
  String totalWithAmount(String amount);

  /// No description provided for @voidedOnDate.
  ///
  /// In en, this message translates to:
  /// **'VOIDED on {date}'**
  String voidedOnDate(String date);

  /// No description provided for @sharePdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share PDF: {error}'**
  String sharePdfFailed(String error);

  /// No description provided for @getInvoice.
  ///
  /// In en, this message translates to:
  /// **'Get Invoice'**
  String get getInvoice;

  /// No description provided for @saleLineBreakdown.
  ///
  /// In en, this message translates to:
  /// **'{quantity} {unit} x {unitPrice} = {subtotal}  |  Cost: {cogs}'**
  String saleLineBreakdown(
    String quantity,
    String unit,
    String unitPrice,
    String subtotal,
    String cogs,
  );

  /// No description provided for @hideItems.
  ///
  /// In en, this message translates to:
  /// **'Hide items'**
  String get hideItems;

  /// No description provided for @showItems.
  ///
  /// In en, this message translates to:
  /// **'Show items'**
  String get showItems;

  /// No description provided for @showOlderDays.
  ///
  /// In en, this message translates to:
  /// **'Show older days'**
  String get showOlderDays;

  /// No description provided for @customerRequired.
  ///
  /// In en, this message translates to:
  /// **'Customer (required)'**
  String get customerRequired;

  /// No description provided for @customerOptional.
  ///
  /// In en, this message translates to:
  /// **'Customer (optional)'**
  String get customerOptional;

  /// No description provided for @pickCustomerForCredit.
  ///
  /// In en, this message translates to:
  /// **'Pick a customer to record the credit'**
  String get pickCustomerForCredit;

  /// No description provided for @creditBalanceNote.
  ///
  /// In en, this message translates to:
  /// **'The amount will be added to this customer\'s balance.'**
  String get creditBalanceNote;

  /// No description provided for @discountAndNotesSoon.
  ///
  /// In en, this message translates to:
  /// **'Discount and notes arrive soon.'**
  String get discountAndNotesSoon;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @credit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get credit;

  /// No description provided for @stockCountPrice.
  ///
  /// In en, this message translates to:
  /// **'Stock: {count} {unit}   {price}'**
  String stockCountPrice(num count, String unit, String price);

  /// No description provided for @stockAndAdded.
  ///
  /// In en, this message translates to:
  /// **'Stock: {count} {unit}   Added: +{addedQty} @ {cost}'**
  String stockAndAdded(String count, String unit, String addedQty, String cost);

  /// No description provided for @tapReceiveToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap Receive on items to add them'**
  String get tapReceiveToAdd;

  /// No description provided for @clearExpiry.
  ///
  /// In en, this message translates to:
  /// **'Clear expiry'**
  String get clearExpiry;

  /// No description provided for @setExpiry.
  ///
  /// In en, this message translates to:
  /// **'Set expiry'**
  String get setExpiry;

  /// No description provided for @receivings.
  ///
  /// In en, this message translates to:
  /// **'Receivings'**
  String get receivings;

  /// No description provided for @showZeroReceivingDays.
  ///
  /// In en, this message translates to:
  /// **'Show zero-receiving days'**
  String get showZeroReceivingDays;

  /// No description provided for @noReceiving.
  ///
  /// In en, this message translates to:
  /// **'No receiving'**
  String get noReceiving;

  /// No description provided for @receivingNotFound.
  ///
  /// In en, this message translates to:
  /// **'Receiving not found'**
  String get receivingNotFound;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @noStockCountApplied.
  ///
  /// In en, this message translates to:
  /// **'No stock count applied yet — showing all movement'**
  String get noStockCountApplied;

  /// No description provided for @sinceLastCount.
  ///
  /// In en, this message translates to:
  /// **'Since last count {date}'**
  String sinceLastCount(String date);

  /// No description provided for @countStock.
  ///
  /// In en, this message translates to:
  /// **'Count Stock'**
  String get countStock;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get to;

  /// No description provided for @batchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} batch} other{{count} batches}}'**
  String batchCount(int count);

  /// No description provided for @initial.
  ///
  /// In en, this message translates to:
  /// **'Initial'**
  String get initial;

  /// No description provided for @sold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get sold;

  /// No description provided for @adjusted.
  ///
  /// In en, this message translates to:
  /// **'Adjusted'**
  String get adjusted;

  /// No description provided for @sinceLastCountTitle.
  ///
  /// In en, this message translates to:
  /// **'Since Last Count'**
  String get sinceLastCountTitle;

  /// No description provided for @itemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found'**
  String get itemNotFound;

  /// No description provided for @onHandAcrossBatches.
  ///
  /// In en, this message translates to:
  /// **'{count} on hand across {batchCount, plural, =1{{batchCount} batch} other{{batchCount} batches}}'**
  String onHandAcrossBatches(String count, int batchCount);

  /// No description provided for @noOpenBatches.
  ///
  /// In en, this message translates to:
  /// **'No open batches'**
  String get noOpenBatches;

  /// No description provided for @qtyRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String qtyRemaining(String count);

  /// No description provided for @pricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'{price} / unit'**
  String pricePerUnit(String price);

  /// No description provided for @receivedOnDate.
  ///
  /// In en, this message translates to:
  /// **'Received {date}'**
  String receivedOnDate(String date);

  /// No description provided for @countShelfDescription.
  ///
  /// In en, this message translates to:
  /// **'Count what is physically on the shelf. The system quantity is hidden on purpose.'**
  String get countShelfDescription;

  /// No description provided for @countedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Counted quantity ({unit})'**
  String countedQuantity(String unit);

  /// No description provided for @reviewDifferences.
  ///
  /// In en, this message translates to:
  /// **'Review Differences'**
  String get reviewDifferences;

  /// No description provided for @countAppliedToStock.
  ///
  /// In en, this message translates to:
  /// **'Count applied to stock'**
  String get countAppliedToStock;

  /// No description provided for @countEverythingMatches.
  ///
  /// In en, this message translates to:
  /// **'Everything matches — the count agrees with stock.'**
  String get countEverythingMatches;

  /// No description provided for @countDifferencesDescription.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item differs} other{{count} items differ}} from stock. Applying will adjust stock to match your count.'**
  String countDifferencesDescription(int count);

  /// No description provided for @closeCount.
  ///
  /// In en, this message translates to:
  /// **'Close Count'**
  String get closeCount;

  /// No description provided for @applyCount.
  ///
  /// In en, this message translates to:
  /// **'Apply Count'**
  String get applyCount;

  /// No description provided for @systemQuantity.
  ///
  /// In en, this message translates to:
  /// **'System: {count} {unit}'**
  String systemQuantity(String count, String unit);

  /// No description provided for @countedQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Counted: {count} {unit}'**
  String countedQuantityLabel(String count, String unit);

  /// No description provided for @match.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get match;

  /// No description provided for @searchItemsToCount.
  ///
  /// In en, this message translates to:
  /// **'Search items to count...'**
  String get searchItemsToCount;

  /// No description provided for @onHandWithUnit.
  ///
  /// In en, this message translates to:
  /// **'On hand: {count} {unit}'**
  String onHandWithUnit(String count, String unit);

  /// No description provided for @startCounting.
  ///
  /// In en, this message translates to:
  /// **'Start Counting ({count})'**
  String startCounting(int count);

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @addNewCategory.
  ///
  /// In en, this message translates to:
  /// **'Add new category…'**
  String get addNewCategory;

  /// No description provided for @initialStockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Initial Stock (quantity)'**
  String get initialStockQuantity;

  /// No description provided for @initialStockHint.
  ///
  /// In en, this message translates to:
  /// **'Optional — opens a stock batch at cost'**
  String get initialStockHint;

  /// No description provided for @mustBeZeroOrMore.
  ///
  /// In en, this message translates to:
  /// **'Must be zero or more'**
  String get mustBeZeroOrMore;

  /// No description provided for @trackExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Track Expiry Date'**
  String get trackExpiryDate;

  /// No description provided for @trackExpiryDateDesc.
  ///
  /// In en, this message translates to:
  /// **'Ask for an expiry date when this item is received'**
  String get trackExpiryDateDesc;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @filterItems.
  ///
  /// In en, this message translates to:
  /// **'Filter items'**
  String get filterItems;

  /// No description provided for @downloadTemplate.
  ///
  /// In en, this message translates to:
  /// **'Download template'**
  String get downloadTemplate;

  /// No description provided for @importFromCsv.
  ///
  /// In en, this message translates to:
  /// **'Import from CSV'**
  String get importFromCsv;

  /// No description provided for @importItems.
  ///
  /// In en, this message translates to:
  /// **'Import Items'**
  String get importItems;

  /// No description provided for @importedSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported: {created} created, {updated} updated'**
  String importedSummary(int created, int updated);

  /// No description provided for @batchBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Batch Breakdown'**
  String get batchBreakdown;

  /// No description provided for @backupDetails.
  ///
  /// In en, this message translates to:
  /// **'Backup Details'**
  String get backupDetails;

  /// No description provided for @cashTransaction.
  ///
  /// In en, this message translates to:
  /// **'Cash Transaction'**
  String get cashTransaction;

  /// No description provided for @blindCount.
  ///
  /// In en, this message translates to:
  /// **'Blind Count'**
  String get blindCount;

  /// No description provided for @reviewCount.
  ///
  /// In en, this message translates to:
  /// **'Review Count'**
  String get reviewCount;

  /// No description provided for @movementReceiving.
  ///
  /// In en, this message translates to:
  /// **'Receiving'**
  String get movementReceiving;

  /// No description provided for @movementSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get movementSale;

  /// No description provided for @movementSaleVoid.
  ///
  /// In en, this message translates to:
  /// **'Sale void'**
  String get movementSaleVoid;

  /// No description provided for @movementAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get movementAdjustment;

  /// No description provided for @negativeStockError.
  ///
  /// In en, this message translates to:
  /// **'Adjustment would result in negative stock'**
  String get negativeStockError;

  /// No description provided for @saleAlreadyVoided.
  ///
  /// In en, this message translates to:
  /// **'Sale is already voided'**
  String get saleAlreadyVoided;

  /// No description provided for @insufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Insufficient stock for {name}: have {have} {unit}, need {need} {unit}'**
  String insufficientStock(String name, String have, String need, String unit);

  /// No description provided for @csvReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read this file as CSV'**
  String get csvReadFailed;

  /// No description provided for @csvEmptyFile.
  ///
  /// In en, this message translates to:
  /// **'The file is empty'**
  String get csvEmptyFile;

  /// No description provided for @csvHeaderNotRecognized.
  ///
  /// In en, this message translates to:
  /// **'Header row not recognized — use the template'**
  String get csvHeaderNotRecognized;

  /// No description provided for @csvNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get csvNameRequired;

  /// No description provided for @csvUnitRequired.
  ///
  /// In en, this message translates to:
  /// **'Unit is required'**
  String get csvUnitRequired;

  /// No description provided for @csvCostPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Cost Price (ETB) must be a number ≥ 0'**
  String get csvCostPriceInvalid;

  /// No description provided for @csvSellingPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Selling Price (ETB) must be a number ≥ 0'**
  String get csvSellingPriceInvalid;

  /// No description provided for @csvLowStockInvalid.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Threshold must be a whole number'**
  String get csvLowStockInvalid;

  /// No description provided for @csvTrackExpiryInvalid.
  ///
  /// In en, this message translates to:
  /// **'Track Expiry must be \"yes\" or \"no\"'**
  String get csvTrackExpiryInvalid;

  /// No description provided for @csvInitialStockInvalid.
  ///
  /// In en, this message translates to:
  /// **'Initial Stock Quantity must be a number ≥ 0'**
  String get csvInitialStockInvalid;

  /// No description provided for @csvAllowOverrideInvalid.
  ///
  /// In en, this message translates to:
  /// **'Allow Price Override must be \"yes\" or \"no\"'**
  String get csvAllowOverrideInvalid;

  /// No description provided for @vaultNotValidBackup.
  ///
  /// In en, this message translates to:
  /// **'This file is not a valid backup file'**
  String get vaultNotValidBackup;

  /// No description provided for @vaultNotStoryLite.
  ///
  /// In en, this message translates to:
  /// **'This file is not a StoryLite backup'**
  String get vaultNotStoryLite;

  /// No description provided for @vaultNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was created by a newer version of StoryLite. Please update the application first.'**
  String get vaultNewerVersion;

  /// No description provided for @vaultOlderVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was created by an older version of StoryLite and cannot be opened here.'**
  String get vaultOlderVersion;

  /// No description provided for @vaultNoteBeforeRestore.
  ///
  /// In en, this message translates to:
  /// **'Auto Snapshot — Before Restore'**
  String get vaultNoteBeforeRestore;

  /// No description provided for @vaultNoteBeforeImport.
  ///
  /// In en, this message translates to:
  /// **'Auto Snapshot — Before Import'**
  String get vaultNoteBeforeImport;

  /// No description provided for @vaultNoteBeforeUpdate.
  ///
  /// In en, this message translates to:
  /// **'Auto Snapshot — Before Update'**
  String get vaultNoteBeforeUpdate;

  /// No description provided for @vaultNoteBeforeItemImport.
  ///
  /// In en, this message translates to:
  /// **'Auto Snapshot — Before Item Import'**
  String get vaultNoteBeforeItemImport;

  /// No description provided for @vaultNoteImportedFrom.
  ///
  /// In en, this message translates to:
  /// **'Imported from {name}'**
  String vaultNoteImportedFrom(String name);

  /// No description provided for @noItemsMatch.
  ///
  /// In en, this message translates to:
  /// **'No items match \"{query}\"'**
  String noItemsMatch(String query);

  /// No description provided for @addItemWithThisName.
  ///
  /// In en, this message translates to:
  /// **'Add a new item with this name'**
  String get addItemWithThisName;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @statusWithLabel.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusWithLabel(String status);

  /// No description provided for @saveImportTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save item import template'**
  String get saveImportTemplate;

  /// No description provided for @saveTemplateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the template file'**
  String get saveTemplateFailed;

  /// No description provided for @fileSavingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'File saving is not available here'**
  String get fileSavingUnavailable;

  /// No description provided for @chooseCsv.
  ///
  /// In en, this message translates to:
  /// **'Choose items CSV'**
  String get chooseCsv;

  /// No description provided for @nothingToImport.
  ///
  /// In en, this message translates to:
  /// **'Nothing to import'**
  String get nothingToImport;

  /// No description provided for @fileCouldNotBeUsed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be used. Fix these rows and try again:'**
  String get fileCouldNotBeUsed;

  /// No description provided for @rowError.
  ///
  /// In en, this message translates to:
  /// **'Row {rowNumber}: {reason}'**
  String rowError(int rowNumber, String reason);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed — nothing was changed.'**
  String get importFailed;

  /// No description provided for @rowsSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} rows skipped'**
  String rowsSkipped(int count);

  /// No description provided for @itemsToImport.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item} other{{count} items}} to import'**
  String itemsToImport(int count);

  /// No description provided for @newItemLabel.
  ///
  /// In en, this message translates to:
  /// **'new item'**
  String get newItemLabel;

  /// No description provided for @updateExisting.
  ///
  /// In en, this message translates to:
  /// **'update existing'**
  String get updateExisting;

  /// No description provided for @importing.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get importing;

  /// No description provided for @importCount.
  ///
  /// In en, this message translates to:
  /// **'Import {count}'**
  String importCount(int count);

  /// No description provided for @createdCount.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String createdCount(int count);

  /// No description provided for @updatedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} update'**
  String updatedCount(int count);

  /// No description provided for @skippedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped'**
  String skippedCount(int count);

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get enterValidAmount;

  /// No description provided for @pickCustomerForMovement.
  ///
  /// In en, this message translates to:
  /// **'Pick a customer for this movement'**
  String get pickCustomerForMovement;

  /// No description provided for @movementRecorded.
  ///
  /// In en, this message translates to:
  /// **'Movement recorded'**
  String get movementRecorded;

  /// No description provided for @moneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money In'**
  String get moneyIn;

  /// No description provided for @moneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money Out'**
  String get moneyOut;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @amountEtb.
  ///
  /// In en, this message translates to:
  /// **'Amount (ETB)'**
  String get amountEtb;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @recordMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Record Money In'**
  String get recordMoneyIn;

  /// No description provided for @recordMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Record Money Out'**
  String get recordMoneyOut;

  /// No description provided for @sale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get sale;

  /// No description provided for @customerPayment.
  ///
  /// In en, this message translates to:
  /// **'Customer payment'**
  String get customerPayment;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @ownerWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Owner withdrawal'**
  String get ownerWithdrawal;

  /// No description provided for @ownerDeposit.
  ///
  /// In en, this message translates to:
  /// **'Owner deposit'**
  String get ownerDeposit;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @cashLedgerDescription.
  ///
  /// In en, this message translates to:
  /// **'Every movement updates the cash ledger and the cash balance. Credit payments and manual refunds also adjust the customer\'s outstanding balance.'**
  String get cashLedgerDescription;

  /// No description provided for @cashBalance.
  ///
  /// In en, this message translates to:
  /// **'Cash balance'**
  String get cashBalance;

  /// No description provided for @noCashMovementsYet.
  ///
  /// In en, this message translates to:
  /// **'No cash movements yet'**
  String get noCashMovementsYet;

  /// No description provided for @enterValidCountedAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid counted amount'**
  String get enterValidCountedAmount;

  /// No description provided for @countSaved.
  ///
  /// In en, this message translates to:
  /// **'Count saved'**
  String get countSaved;

  /// No description provided for @balanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get balanced;

  /// No description provided for @surplusAmount.
  ///
  /// In en, this message translates to:
  /// **'Surplus {amount}'**
  String surplusAmount(String amount);

  /// No description provided for @shortAmount.
  ///
  /// In en, this message translates to:
  /// **'Short {amount}'**
  String shortAmount(String amount);

  /// No description provided for @expectedCash.
  ///
  /// In en, this message translates to:
  /// **'Expected cash'**
  String get expectedCash;

  /// No description provided for @fromFirstMovement.
  ///
  /// In en, this message translates to:
  /// **'From the store\'s first movement'**
  String get fromFirstMovement;

  /// No description provided for @sinceLastCountDescription.
  ///
  /// In en, this message translates to:
  /// **'Since the last count ({date})\nExpected = money in minus money out in that window.'**
  String sinceLastCountDescription(String date);

  /// No description provided for @cashAvailableEtb.
  ///
  /// In en, this message translates to:
  /// **'Cash Available (ETB)'**
  String get cashAvailableEtb;

  /// No description provided for @differenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Difference:'**
  String get differenceLabel;

  /// No description provided for @saveCount.
  ///
  /// In en, this message translates to:
  /// **'Save Count'**
  String get saveCount;

  /// No description provided for @pastCounts.
  ///
  /// In en, this message translates to:
  /// **'Past counts'**
  String get pastCounts;

  /// No description provided for @noCountsYet.
  ///
  /// In en, this message translates to:
  /// **'No counts yet'**
  String get noCountsYet;

  /// No description provided for @expectedCounted.
  ///
  /// In en, this message translates to:
  /// **'Expected {expected} · Counted {counted}'**
  String expectedCounted(String expected, String counted);

  /// No description provided for @cashTransactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Cash transaction not found'**
  String get cashTransactionNotFound;

  /// No description provided for @direction.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get direction;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @recordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get recordedBy;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @document.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get document;

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomersYet;

  /// No description provided for @owesAmount.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String owesAmount(String amount);

  /// No description provided for @noOutstandingBalance.
  ///
  /// In en, this message translates to:
  /// **'No outstanding balance'**
  String get noOutstandingBalance;

  /// No description provided for @prepaidAmount.
  ///
  /// In en, this message translates to:
  /// **'Prepaid {amount}'**
  String prepaidAmount(String amount);

  /// No description provided for @creditSale.
  ///
  /// In en, this message translates to:
  /// **'Credit sale'**
  String get creditSale;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @refund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refund;

  /// No description provided for @settleBalanceFor.
  ///
  /// In en, this message translates to:
  /// **'Settle balance — {name}'**
  String settleBalanceFor(String name);

  /// No description provided for @settledAmount.
  ///
  /// In en, this message translates to:
  /// **'Settled {amount}'**
  String settledAmount(String amount);

  /// No description provided for @customerStatement.
  ///
  /// In en, this message translates to:
  /// **'Customer Statement'**
  String get customerStatement;

  /// No description provided for @generatedOnDate.
  ///
  /// In en, this message translates to:
  /// **'Generated: {date}'**
  String generatedOnDate(String date);

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @entry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entry;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @closingBalance.
  ///
  /// In en, this message translates to:
  /// **'Closing balance: {amount}'**
  String closingBalance(String amount);

  /// No description provided for @settleBalance.
  ///
  /// In en, this message translates to:
  /// **'Settle balance'**
  String get settleBalance;

  /// No description provided for @sharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get sharePdf;

  /// No description provided for @noCustomerActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity for this customer'**
  String get noCustomerActivity;

  /// No description provided for @amountGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero'**
  String get amountGreaterThanZero;

  /// No description provided for @cannotSettleMore.
  ///
  /// In en, this message translates to:
  /// **'Cannot settle more than the outstanding balance ({amount})'**
  String cannotSettleMore(String amount);

  /// No description provided for @outstandingAmount.
  ///
  /// In en, this message translates to:
  /// **'Outstanding {amount}'**
  String outstandingAmount(String amount);

  /// No description provided for @confirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm Payment'**
  String get confirmPayment;

  /// No description provided for @userRole.
  ///
  /// In en, this message translates to:
  /// **'{name} ({role})'**
  String userRole(String name, String role);

  /// No description provided for @bookCashTransaction.
  ///
  /// In en, this message translates to:
  /// **'Book Cash Transaction'**
  String get bookCashTransaction;

  /// No description provided for @cashLedger.
  ///
  /// In en, this message translates to:
  /// **'Cash Ledger'**
  String get cashLedger;

  /// No description provided for @reconcileCash.
  ///
  /// In en, this message translates to:
  /// **'Reconcile Cash'**
  String get reconcileCash;

  /// No description provided for @customerBalances.
  ///
  /// In en, this message translates to:
  /// **'Customer Balances'**
  String get customerBalances;

  /// No description provided for @dataVault.
  ///
  /// In en, this message translates to:
  /// **'Data Vault'**
  String get dataVault;

  /// No description provided for @expandSidebar.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get expandSidebar;

  /// No description provided for @collapseSidebar.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get collapseSidebar;

  /// No description provided for @todayCount.
  ///
  /// In en, this message translates to:
  /// **'{count} today'**
  String todayCount(int count);

  /// No description provided for @expiredOnDate.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED {date}'**
  String expiredOnDate(String date);

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} - {end}'**
  String dateRange(String start, String end);

  /// No description provided for @setupFailedDetail.
  ///
  /// In en, this message translates to:
  /// **'Setup failed: {error}'**
  String setupFailedDetail(String error);

  /// No description provided for @snapshotCreated.
  ///
  /// In en, this message translates to:
  /// **'Snapshot created'**
  String get snapshotCreated;

  /// No description provided for @snapshotCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the snapshot'**
  String get snapshotCreateFailed;

  /// No description provided for @createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create Backup'**
  String get createBackup;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Before Stock Count'**
  String get noteHint;

  /// No description provided for @saveBackup.
  ///
  /// In en, this message translates to:
  /// **'Save Backup'**
  String get saveBackup;

  /// No description provided for @chooseBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file'**
  String get chooseBackupFile;

  /// No description provided for @importingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Importing is not available here'**
  String get importingUnavailable;

  /// No description provided for @importedFile.
  ///
  /// In en, this message translates to:
  /// **'Imported {name}'**
  String importedFile(String name);

  /// No description provided for @importBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import this backup file'**
  String get importBackupFailed;

  /// No description provided for @vaultLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the vault'**
  String get vaultLoadFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noSnapshotsYet.
  ///
  /// In en, this message translates to:
  /// **'No snapshots yet'**
  String get noSnapshotsYet;

  /// No description provided for @createFirstBackup.
  ///
  /// In en, this message translates to:
  /// **'Create your first backup to protect your store data.'**
  String get createFirstBackup;

  /// No description provided for @totalVaultSize.
  ///
  /// In en, this message translates to:
  /// **'Total vault size: {size}'**
  String totalVaultSize(String size);

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get importBackup;

  /// No description provided for @openBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Open backup file'**
  String get openBackupFile;

  /// No description provided for @deviceIdentity.
  ///
  /// In en, this message translates to:
  /// **'Device identity'**
  String get deviceIdentity;

  /// No description provided for @deviceIdentityStore.
  ///
  /// In en, this message translates to:
  /// **'Store: {store} · {count} users'**
  String deviceIdentityStore(String store, String count);

  /// No description provided for @deviceIdentityDescription.
  ///
  /// In en, this message translates to:
  /// **'This store\'s documents are numbered with device {id}. Adopt it, or renumber this device.'**
  String deviceIdentityDescription(String id);

  /// No description provided for @deviceIdentityUnnumbered.
  ///
  /// In en, this message translates to:
  /// **'This backup carries no device identity. Enter one, or continue to adopt it as-is.'**
  String get deviceIdentityUnnumbered;

  /// No description provided for @deviceIdentitySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggested: {id}'**
  String deviceIdentitySuggestion(String id);

  /// No description provided for @deviceIdentityRenumberNote.
  ///
  /// In en, this message translates to:
  /// **'A renumbered device mints new references from 1; history keeps the old identity.'**
  String get deviceIdentityRenumberNote;

  /// No description provided for @vaultDeviceIdInUse.
  ///
  /// In en, this message translates to:
  /// **'This device ID is already used in the backup'**
  String get vaultDeviceIdInUse;

  /// No description provided for @verifyOwnerPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify owner PIN'**
  String get verifyOwnerPinTitle;

  /// No description provided for @verifyOwnerPinDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the owner PIN for {store}'**
  String verifyOwnerPinDescription(String store);

  /// No description provided for @invalidPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get invalidPin;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @unknownDate.
  ///
  /// In en, this message translates to:
  /// **'Unknown date'**
  String get unknownDate;

  /// No description provided for @versionPrefix.
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String versionPrefix(String version);

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created;

  /// No description provided for @device.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get device;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @schema.
  ///
  /// In en, this message translates to:
  /// **'Schema'**
  String get schema;

  /// No description provided for @kind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get kind;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Export snapshot'**
  String get exportSnapshot;

  /// No description provided for @exportSnapshotFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export the snapshot'**
  String get exportSnapshotFailed;

  /// No description provided for @exportingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Exporting is not available here'**
  String get exportingUnavailable;

  /// No description provided for @deleteSnapshotConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this snapshot?'**
  String get deleteSnapshotConfirm;

  /// No description provided for @deleteSnapshotDescription.
  ///
  /// In en, this message translates to:
  /// **'The snapshot file will be removed from the vault. This cannot be undone.'**
  String get deleteSnapshotDescription;

  /// No description provided for @snapshotDeleted.
  ///
  /// In en, this message translates to:
  /// **'Snapshot deleted'**
  String get snapshotDeleted;

  /// No description provided for @deleteSnapshotFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the snapshot'**
  String get deleteSnapshotFailed;

  /// No description provided for @restoreBackupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreBackupConfirm;

  /// No description provided for @restoreBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Current data will be replaced.\n\nA safety snapshot of the current state will be created automatically.'**
  String get restoreBackupDescription;

  /// No description provided for @snapshotRestored.
  ///
  /// In en, this message translates to:
  /// **'Snapshot restored'**
  String get snapshotRestored;

  /// No description provided for @restoreSnapshotFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore this snapshot'**
  String get restoreSnapshotFailed;

  /// No description provided for @autoSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Auto Snapshot'**
  String get autoSnapshot;

  /// No description provided for @manualBackup.
  ///
  /// In en, this message translates to:
  /// **'Manual Backup'**
  String get manualBackup;

  /// No description provided for @snapshot.
  ///
  /// In en, this message translates to:
  /// **'Snapshot'**
  String get snapshot;

  /// No description provided for @bytesLabel.
  ///
  /// In en, this message translates to:
  /// **'{bytes} B'**
  String bytesLabel(int bytes);

  /// No description provided for @kilobytesLabel.
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String kilobytesLabel(String size);

  /// No description provided for @megabytesLabel.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String megabytesLabel(String size);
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
