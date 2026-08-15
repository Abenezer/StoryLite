// Generated code, do not edit.
import 'package:flutter/foundation.dart';

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'StoryLite';

  @override
  String get home => 'Home';

  @override
  String get sales => 'Sales';

  @override
  String get receipts => 'Receipts';

  @override
  String get stock => 'Stock';

  @override
  String get products => 'Products';

  @override
  String get settings => 'Settings';

  @override
  String get logout => 'Logout';

  @override
  String get newProduct => 'New Product';

  @override
  String get product => 'Product';

  @override
  String get categories => 'Categories';

  @override
  String get units => 'Units';

  @override
  String get newSale => 'New Sale';

  @override
  String get saleDetails => 'Sale Details';

  @override
  String get receiveItems => 'Receive Items';

  @override
  String get receivingHistory => 'Receiving History';

  @override
  String get receiptDetails => 'Receipt Details';

  @override
  String get adjustStock => 'Adjust Stock';

  @override
  String get manageUsers => 'Manage Users';

  @override
  String get currency => 'Currency';

  @override
  String get currencyValue => 'ETB (Ethiopian Birr)';

  @override
  String get deviceId => 'Device ID';

  @override
  String get store => 'Store';

  @override
  String get unknown => 'Unknown';

  @override
  String get welcomeToStoryLite => 'Welcome to StoryLite';

  @override
  String get setupYourStore => 'Set up your store';

  @override
  String get storeName => 'Store Name';

  @override
  String get storeNameHint => 'e.g. My Shop';

  @override
  String get yourName => 'Your Name';

  @override
  String get ownerNameHint => 'Owner name';

  @override
  String get pin => 'PIN';

  @override
  String get pinHint => 'Choose a 4+ digit PIN';

  @override
  String get deviceIdHint => 'First device = 1';

  @override
  String get deviceIdDescription =>
      'If this is the first device, keep it as 1.';

  @override
  String get start => 'Start';

  @override
  String get required => 'Required';

  @override
  String get pinMinLength => 'PIN must be at least 4 digits';

  @override
  String get mustBePositiveNumber => 'Must be a positive number';

  @override
  String get setupFailed => 'Setup failed';

  @override
  String get user => 'User';

  @override
  String get unlock => 'Unlock';

  @override
  String get enterPin => 'Enter PIN';

  @override
  String get incorrectPin => 'Incorrect PIN';

  @override
  String get attention => 'Attention';

  @override
  String get lowStock => 'Low Stock';

  @override
  String get expiring => 'Expiring';

  @override
  String get expired => 'EXPIRED';

  @override
  String get expiredPrefix => 'EXPIRED';

  @override
  String productsWithoutSellingPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products without selling price',
      one: '$count product without selling price',
    );
    return '$_temp0';
  }

  @override
  String productsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products need attention',
      one: '$count product needs attention',
    );
    return '$_temp0';
  }

  @override
  String get overview => 'Overview';

  @override
  String get todaysActivity => 'Today\'s activity';

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get revenue => 'Revenue';

  @override
  String get cogs => 'COGS';

  @override
  String get profit => 'Profit';

  @override
  String transactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '$count transaction',
    );
    return '$_temp0';
  }

  @override
  String get received => 'Received';

  @override
  String receiptsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count receipts',
      one: '$count receipt',
    );
    return '$_temp0';
  }

  @override
  String get adjustments => 'Adjustments';

  @override
  String get viewStock => 'View Stock';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get thisWeek => 'This Week';

  @override
  String get thisMonth => 'This Month';

  @override
  String get custom => 'Custom';

  @override
  String get mon => 'Mon';

  @override
  String get tue => 'Tue';

  @override
  String get wed => 'Wed';

  @override
  String get thu => 'Thu';

  @override
  String get fri => 'Fri';

  @override
  String get sat => 'Sat';

  @override
  String get sun => 'Sun';

  @override
  String daysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get searchProductHint => 'Search product name or code (SKU)';

  @override
  String get frequentlySold => 'Frequently Sold';

  @override
  String get allProducts => 'All Products';

  @override
  String searchResults(int count) {
    return 'Search results ($count)';
  }

  @override
  String get noProductsFound => 'No products found';

  @override
  String stockCount(num count, String unit) {
    return 'Stock: $count $unit';
  }

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Items',
      one: '$count Item',
    );
    return '$_temp0';
  }

  @override
  String get completeSale => 'Complete Sale';

  @override
  String get reviewSale => 'Review sale';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get total => 'Total';

  @override
  String get additionalOptions => 'Additional options';

  @override
  String get additionalOptionsDesc =>
      'Customer, payment method, discount, and notes arrive soon.';

  @override
  String get completing => 'Completing...';

  @override
  String get enterValidQuantity => 'Enter a valid quantity';

  @override
  String get enterValidPrice => 'Enter a valid price';

  @override
  String quantityWithUnit(String unit) {
    return 'Quantity ($unit)';
  }

  @override
  String get unitPriceEtb => 'Unit Price (ETB)';

  @override
  String get set => 'Set';

  @override
  String get setPrice => 'Set Price';

  @override
  String listPrice(String price) {
    return 'List price: $price';
  }

  @override
  String get each => 'each';

  @override
  String get priceOverride => '(override)';

  @override
  String get saleCompleted => 'Sale completed';

  @override
  String get noSalesYet => 'No sales yet';

  @override
  String get createFirstSale => 'Create your first sale to get started';

  @override
  String saleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '$count sale',
    );
    return '$_temp0';
  }

  @override
  String get voided => 'Voided';

  @override
  String get voidSale => 'Void Sale';

  @override
  String voidSaleConfirm(String refNo) {
    return 'Void sale $refNo? Stock will be restored.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get voidButton => 'Void';

  @override
  String get saleVoidedStockRestored => 'Sale voided, stock restored';

  @override
  String get saleNotFound => 'Sale not found';

  @override
  String get items => 'Items';

  @override
  String get frequentlyReceived => 'Frequently Received';

  @override
  String addedStock(String qty, String price) {
    return 'Added: +$qty @ $price';
  }

  @override
  String get edit => 'Edit';

  @override
  String get receive => 'Receive';

  @override
  String productAndUnitCount(int productCount, String unitCount) {
    String _temp0 = intl.Intl.pluralLogic(
      productCount,
      locale: localeName,
      other: '$productCount Products',
      one: '$productCount Product',
    );
    return '$_temp0 | $unitCount Units';
  }

  @override
  String get postReceipt => 'Post Receipt';

  @override
  String get receivingSummary => 'Receiving Summary';

  @override
  String get noItemsReceived => 'No items received yet';

  @override
  String get posting => 'Posting...';

  @override
  String get additionalDetails => 'Additional Details';

  @override
  String get supplierOptional => 'Supplier (optional)';

  @override
  String get receiptDate => 'Receipt Date';

  @override
  String get referenceFieldNote =>
      'Reference number and other receipt fields are not required in this version.';

  @override
  String get unitsLabel => 'Units';

  @override
  String get enterValidCostPrice => 'Enter a valid cost price';

  @override
  String receivedQuantity(String unit) {
    return 'Received Quantity ($unit)';
  }

  @override
  String get unitCostEtb => 'Unit Cost (ETB)';

  @override
  String get add => 'Add';

  @override
  String currentStock(String qty, String unit) {
    return 'Current Stock: $qty $unit';
  }

  @override
  String get itemsReceivedSuccessfully => 'Items received successfully';

  @override
  String get noReceiptsYet => 'No receipts yet';

  @override
  String get receivedItemsWillAppear => 'Received items will appear here';

  @override
  String get newReceipt => 'New Receipt';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get inactive => 'Inactive';

  @override
  String get noProductsYet => 'No products yet';

  @override
  String get productsAfterReceiving =>
      'Products will appear after receiving items';

  @override
  String get noPrice => 'No price';

  @override
  String get expiredProduct => 'Expired';

  @override
  String expiresDate(String date) {
    return 'Expires $date';
  }

  @override
  String expPrefix(String date) {
    return 'Exp: $date';
  }

  @override
  String get productName => 'Product Name';

  @override
  String get category => 'Category';

  @override
  String get unit => 'Unit';

  @override
  String get costPrice => 'Cost Price (ETB)';

  @override
  String get sellingPrice => 'Selling Price (ETB)';

  @override
  String get lowStockThreshold => 'Low Stock Threshold';

  @override
  String get optional => 'Optional';

  @override
  String get allowPriceOverride => 'Allow Price Override';

  @override
  String get allowPriceOverrideDesc =>
      'Operator can change price at point of sale';

  @override
  String get expiryDate => 'Expiry Date';

  @override
  String get notSet => 'Not set';

  @override
  String get none => 'None';

  @override
  String get createProduct => 'Create Product';

  @override
  String get updateProduct => 'Update Product';

  @override
  String get activateProduct => 'Activate Product';

  @override
  String get deactivateProduct => 'Deactivate Product';

  @override
  String get productActivated => 'Product activated';

  @override
  String get productDeactivated => 'Product deactivated';

  @override
  String get newCategory => 'New Category';

  @override
  String get categoryName => 'Category name';

  @override
  String get addCategory => 'Add Category';

  @override
  String get noCategoriesYet => 'No categories yet';

  @override
  String get newUnit => 'New Unit';

  @override
  String get unitNameHint => 'Unit name (e.g. Box)';

  @override
  String get symbolHint => 'Symbol (e.g. bx)';

  @override
  String get allowsDecimals => 'Allows Decimals';

  @override
  String get builtIn => 'Built-in';

  @override
  String get customUnit => 'Custom';

  @override
  String get addCustomUnit => 'Add Custom Unit';

  @override
  String get search => 'Search...';

  @override
  String get noProductsInStock => 'No products in stock';

  @override
  String currentStockCount(String count) {
    return 'Current stock: $count';
  }

  @override
  String get quantityChange => 'Quantity Change';

  @override
  String get quantityChangeHint => 'e.g. +5 or -3';

  @override
  String get reason => 'Reason';

  @override
  String get reasonHint => 'e.g. Damaged, recount, expired';

  @override
  String get movementHistory => 'Movement History';

  @override
  String get noMovementsYet => 'No movements yet';

  @override
  String get enterQuantityChange => 'Enter a quantity change';

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String get enterReason => 'Enter a reason';

  @override
  String get stockAdjusted => 'Stock adjusted';

  @override
  String get owner => 'Owner';

  @override
  String get operators => 'Operators';

  @override
  String get noOperatorsYet => 'No operators yet';

  @override
  String get operator => 'Operator';

  @override
  String get addOperator => 'Add Operator';

  @override
  String get name => 'Name';

  @override
  String get pinWithDigits => 'PIN (4+ digits)';

  @override
  String get confirmPin => 'Confirm PIN';

  @override
  String get pinsDoNotMatch => 'PINs do not match';

  @override
  String get deleteOperator => 'Delete Operator';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get delete => 'Delete';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get amharic => 'አማርኛ';

  @override
  String get english => 'English';

  @override
  String get saving => 'Saving...';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get loading => 'Loading...';

  @override
  String get activity => 'Activity';

  @override
  String get allEvents => 'All';

  @override
  String get eventSaleCreated => 'Sale created';

  @override
  String get eventSaleVoided => 'Sale voided';

  @override
  String get eventReceivingCreated => 'Items received';

  @override
  String get eventStockAdjusted => 'Stock adjusted';

  @override
  String get eventProductCreated => 'Product created';

  @override
  String get eventProductUpdated => 'Product updated';

  @override
  String get eventCategoryCreated => 'Category created';

  @override
  String get eventUnitCreated => 'Unit created';

  @override
  String get eventUserCreated => 'User created';

  @override
  String get eventUserDeleted => 'User deleted';

  @override
  String createdBy(String name) {
    return 'Created by $name';
  }

  @override
  String get noActivityYet => 'No activity yet';

  @override
  String get noActivityMatches => 'No activity matches this filter';

  @override
  String deviceLabel(int id) {
    return 'Device $id';
  }

  @override
  String get version => 'Version';
}
