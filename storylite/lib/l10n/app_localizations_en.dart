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
  String get receiving => 'Receiving';

  @override
  String get stock => 'Stock';

  @override
  String get settings => 'Settings';

  @override
  String get logout => 'Logout';

  @override
  String get newItem => 'New Item';

  @override
  String get item => 'Item';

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
  String get receivingDetails => 'Receiving Details';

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
  String get storeType => 'Store Type';

  @override
  String get storeTypeShop => 'Shop';

  @override
  String get storeTypeBoutique => 'Boutique';

  @override
  String get storeTypeConstructionSupply => 'Construction Supply';

  @override
  String get storeTypeHardwareStore => 'Hardware Store';

  @override
  String get storeTypeStationery => 'Stationery';

  @override
  String get storeTypeGrocery => 'Grocery';

  @override
  String get storeTypePharmacy => 'Pharmacy';

  @override
  String get storeTypeElectronics => 'Electronics';

  @override
  String get storeTypeRestaurantCafe => 'Restaurant / Café';

  @override
  String get storeTypeOther => 'Other';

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
  String get phoneNumber => 'Phone Number';

  @override
  String get phoneNumberHint => 'e.g. 0911 222 333';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get verifyAndContinue => 'Verify And Continue';

  @override
  String get otpCode => 'Verification code';

  @override
  String get otpHint => '6-digit code from SMS';

  @override
  String get invalidPhone => 'Enter a valid Ethiopian phone number';

  @override
  String get invalidOtp => 'Enter the 6-digit code';

  @override
  String codeSentTo(String phone) {
    return 'Code sent to $phone';
  }

  @override
  String resendInSeconds(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String attemptsRemaining(int attempts) {
    return 'Wrong code. $attempts attempt(s) remaining.';
  }

  @override
  String get tooManyAttempts => 'Too many attempts. Send a new code.';

  @override
  String get codeExpired => 'The code expired. Send a new one.';

  @override
  String otpSendFailed(String error) {
    return 'Could not send the code: $error';
  }

  @override
  String otpVerifyFailed(String error) {
    return 'Could not verify the code: $error';
  }

  @override
  String get back => 'Back';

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
  String itemsWithoutSellingPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items without selling price',
      one: '$count item without selling price',
    );
    return '$_temp0';
  }

  @override
  String itemsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items need attention',
      one: '$count item needs attention',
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
  String receivingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count receivings',
      one: '$count receiving',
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
  String get searchItemHint => 'Search item name or code (SKU)';

  @override
  String get frequentlySold => 'Frequently Sold';

  @override
  String get allItems => 'All Items';

  @override
  String searchResults(int count) {
    return 'Search results ($count)';
  }

  @override
  String get noItemsFound => 'No items found';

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
  String itemAndUnitCount(int itemCount, String unitCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount Items',
      one: '$itemCount Item',
    );
    return '$_temp0 | $unitCount Units';
  }

  @override
  String get postReceiving => 'Post Receiving';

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
  String get receivingDate => 'Receiving Date';

  @override
  String get referenceFieldNote =>
      'Reference number and other receiving fields are not required in this version.';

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
  String get noReceivingsYet => 'No receiving yet';

  @override
  String get receivedItemsWillAppear => 'Received items will appear here';

  @override
  String get newReceiving => 'New Receiving';

  @override
  String get searchItems => 'Search items...';

  @override
  String get inactive => 'Inactive';

  @override
  String get noItemsYet => 'No items yet';

  @override
  String get itemsAfterReceiving => 'Items will appear after receiving';

  @override
  String get noPrice => 'No price';

  @override
  String get expiredItem => 'Expired';

  @override
  String expiresDate(String date) {
    return 'Expires $date';
  }

  @override
  String expPrefix(String date) {
    return 'Exp: $date';
  }

  @override
  String get itemName => 'Item Name';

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
  String get createItem => 'Create Item';

  @override
  String get updateItem => 'Update Item';

  @override
  String get activateItem => 'Activate Item';

  @override
  String get deactivateItem => 'Deactivate Item';

  @override
  String get itemActivated => 'Item activated';

  @override
  String get itemDeactivated => 'Item deactivated';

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
  String get noItemsInStock => 'No items in stock';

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
  String get eventItemCreated => 'Item created';

  @override
  String get eventItemUpdated => 'Item updated';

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

  @override
  String patchNumber(int number) {
    return 'Patch $number';
  }

  @override
  String get chooseCustomerForCreditSale =>
      'Choose a customer for a credit sale';

  @override
  String saleCompletedExpiredWarning(String names) {
    return 'Sale completed. Warning: sold expired stock of $names';
  }

  @override
  String errorDetail(String error) {
    return 'Error: $error';
  }

  @override
  String onlyCountInStock(num count, String unit) {
    return 'Only $count $unit in stock';
  }

  @override
  String get cart => 'Cart';

  @override
  String get cartIsEmpty => 'Cart is empty';

  @override
  String get tapItemsToAdd => 'Tap items on the left to add them';

  @override
  String get remove => 'Remove';

  @override
  String get showZeroSalesDays => 'Show zero-sales days';

  @override
  String get noSales => 'No sales';

  @override
  String itemsAndRevenue(int count, String revenue) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0 · $revenue';
  }

  @override
  String get invoice => 'Invoice';

  @override
  String get invoiceVoided => 'Invoice — VOIDED';

  @override
  String storeWithName(String name) {
    return 'Store: $name';
  }

  @override
  String invoiceRefNo(String refNo) {
    return 'Invoice #: $refNo';
  }

  @override
  String dateLabel(String date) {
    return 'Date: $date';
  }

  @override
  String customerWithName(String name) {
    return 'Customer: $name';
  }

  @override
  String get qty => 'Qty';

  @override
  String get unitPrice => 'Unit Price';

  @override
  String get lineTotal => 'Line Total';

  @override
  String totalWithAmount(String amount) {
    return 'Total: $amount';
  }

  @override
  String voidedOnDate(String date) {
    return 'VOIDED on $date';
  }

  @override
  String sharePdfFailed(String error) {
    return 'Could not share PDF: $error';
  }

  @override
  String get getInvoice => 'Get Invoice';

  @override
  String saleLineBreakdown(
    String quantity,
    String unit,
    String unitPrice,
    String subtotal,
    String cogs,
  ) {
    return '$quantity $unit x $unitPrice = $subtotal  |  Cost: $cogs';
  }

  @override
  String get hideItems => 'Hide items';

  @override
  String get showItems => 'Show items';

  @override
  String get showOlderDays => 'Show older days';

  @override
  String get customerRequired => 'Customer (required)';

  @override
  String get customerOptional => 'Customer (optional)';

  @override
  String get pickCustomerForCredit => 'Pick a customer to record the credit';

  @override
  String get creditBalanceNote =>
      'The amount will be added to this customer\'s balance.';

  @override
  String get discountAndNotesSoon => 'Discount and notes arrive soon.';

  @override
  String get cash => 'Cash';

  @override
  String get credit => 'Credit';

  @override
  String stockCountPrice(num count, String unit, String price) {
    return 'Stock: $count $unit   $price';
  }

  @override
  String stockAndAdded(
    String count,
    String unit,
    String addedQty,
    String cost,
  ) {
    return 'Stock: $count $unit   Added: +$addedQty @ $cost';
  }

  @override
  String get tapReceiveToAdd => 'Tap Receive on items to add them';

  @override
  String get clearExpiry => 'Clear expiry';

  @override
  String get setExpiry => 'Set expiry';

  @override
  String get receivings => 'Receivings';

  @override
  String get showZeroReceivingDays => 'Show zero-receiving days';

  @override
  String get noReceiving => 'No receiving';

  @override
  String get receivingNotFound => 'Receiving not found';

  @override
  String get cost => 'Cost';

  @override
  String get noStockCountApplied =>
      'No stock count applied yet — showing all movement';

  @override
  String sinceLastCount(String date) {
    return 'Since last count $date';
  }

  @override
  String get countStock => 'Count Stock';

  @override
  String get to => 'to';

  @override
  String batchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count batches',
      one: '$count batch',
    );
    return '$_temp0';
  }

  @override
  String get initial => 'Initial';

  @override
  String get sold => 'Sold';

  @override
  String get adjusted => 'Adjusted';

  @override
  String get sinceLastCountTitle => 'Since Last Count';

  @override
  String get itemNotFound => 'Item not found';

  @override
  String onHandAcrossBatches(String count, int batchCount) {
    String _temp0 = intl.Intl.pluralLogic(
      batchCount,
      locale: localeName,
      other: '$batchCount batches',
      one: '$batchCount batch',
    );
    return '$count on hand across $_temp0';
  }

  @override
  String get noOpenBatches => 'No open batches';

  @override
  String qtyRemaining(String count) {
    return '$count remaining';
  }

  @override
  String pricePerUnit(String price) {
    return '$price / unit';
  }

  @override
  String receivedOnDate(String date) {
    return 'Received $date';
  }

  @override
  String get countShelfDescription =>
      'Count what is physically on the shelf. The system quantity is hidden on purpose.';

  @override
  String countedQuantity(String unit) {
    return 'Counted quantity ($unit)';
  }

  @override
  String get reviewDifferences => 'Review Differences';

  @override
  String get countAppliedToStock => 'Count applied to stock';

  @override
  String get countEverythingMatches =>
      'Everything matches — the count agrees with stock.';

  @override
  String countDifferencesDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items differ',
      one: '$count item differs',
    );
    return '$_temp0 from stock. Applying will adjust stock to match your count.';
  }

  @override
  String get closeCount => 'Close Count';

  @override
  String get applyCount => 'Apply Count';

  @override
  String systemQuantity(String count, String unit) {
    return 'System: $count $unit';
  }

  @override
  String countedQuantityLabel(String count, String unit) {
    return 'Counted: $count $unit';
  }

  @override
  String get match => 'Match';

  @override
  String get searchItemsToCount => 'Search items to count...';

  @override
  String onHandWithUnit(String count, String unit) {
    return 'On hand: $count $unit';
  }

  @override
  String startCounting(int count) {
    return 'Start Counting ($count)';
  }

  @override
  String get description => 'Description';

  @override
  String get addNewCategory => 'Add new category…';

  @override
  String get initialStockQuantity => 'Initial Stock (quantity)';

  @override
  String get initialStockHint => 'Optional — opens a stock batch at cost';

  @override
  String get mustBeZeroOrMore => 'Must be zero or more';

  @override
  String get trackExpiryDate => 'Track Expiry Date';

  @override
  String get trackExpiryDateDesc =>
      'Ask for an expiry date when this item is received';

  @override
  String get create => 'Create';

  @override
  String get all => 'All';

  @override
  String get active => 'Active';

  @override
  String get filterItems => 'Filter items';

  @override
  String get downloadTemplate => 'Download template';

  @override
  String get importFromCsv => 'Import from CSV';

  @override
  String get importItems => 'Import Items';

  @override
  String importedSummary(int created, int updated) {
    return 'Imported: $created created, $updated updated';
  }

  @override
  String get batchBreakdown => 'Batch Breakdown';

  @override
  String get backupDetails => 'Backup Details';

  @override
  String get cashTransaction => 'Cash Transaction';

  @override
  String get blindCount => 'Blind Count';

  @override
  String get reviewCount => 'Review Count';

  @override
  String get movementReceiving => 'Receiving';

  @override
  String get movementSale => 'Sale';

  @override
  String get movementSaleVoid => 'Sale void';

  @override
  String get movementAdjustment => 'Adjustment';

  @override
  String get negativeStockError => 'Adjustment would result in negative stock';

  @override
  String get saleAlreadyVoided => 'Sale is already voided';

  @override
  String insufficientStock(String name, String have, String need, String unit) {
    return 'Insufficient stock for $name: have $have $unit, need $need $unit';
  }

  @override
  String get csvReadFailed => 'Could not read this file as CSV';

  @override
  String get csvEmptyFile => 'The file is empty';

  @override
  String get csvHeaderNotRecognized =>
      'Header row not recognized — use the template';

  @override
  String get csvNameRequired => 'Name is required';

  @override
  String get csvUnitRequired => 'Unit is required';

  @override
  String get csvCostPriceInvalid => 'Cost Price (ETB) must be a number ≥ 0';

  @override
  String get csvSellingPriceInvalid =>
      'Selling Price (ETB) must be a number ≥ 0';

  @override
  String get csvLowStockInvalid => 'Low Stock Threshold must be a whole number';

  @override
  String get csvTrackExpiryInvalid => 'Track Expiry must be \"yes\" or \"no\"';

  @override
  String get csvInitialStockInvalid =>
      'Initial Stock Quantity must be a number ≥ 0';

  @override
  String get csvAllowOverrideInvalid =>
      'Allow Price Override must be \"yes\" or \"no\"';

  @override
  String get vaultNotValidBackup => 'This file is not a valid backup file';

  @override
  String get vaultNotStoryLite => 'This file is not a StoryLite backup';

  @override
  String get vaultNewerVersion =>
      'This backup was created by a newer version of StoryLite. Please update the application first.';

  @override
  String get vaultOlderVersion =>
      'This backup was created by an older version of StoryLite and cannot be opened here.';

  @override
  String get vaultNoteBeforeRestore => 'Auto Snapshot — Before Restore';

  @override
  String get vaultNoteBeforeImport => 'Auto Snapshot — Before Import';

  @override
  String get vaultNoteBeforeUpdate => 'Auto Snapshot — Before Update';

  @override
  String get vaultNoteBeforeItemImport => 'Auto Snapshot — Before Item Import';

  @override
  String vaultNoteImportedFrom(String name) {
    return 'Imported from $name';
  }

  @override
  String noItemsMatch(String query) {
    return 'No items match \"$query\"';
  }

  @override
  String get addItemWithThisName => 'Add a new item with this name';

  @override
  String get addItem => 'Add item';

  @override
  String statusWithLabel(String status) {
    return 'Status: $status';
  }

  @override
  String get saveImportTemplate => 'Save item import template';

  @override
  String get saveTemplateFailed => 'Could not save the template file';

  @override
  String get fileSavingUnavailable => 'File saving is not available here';

  @override
  String get chooseCsv => 'Choose items CSV';

  @override
  String get nothingToImport => 'Nothing to import';

  @override
  String get fileCouldNotBeUsed =>
      'The file could not be used. Fix these rows and try again:';

  @override
  String rowError(int rowNumber, String reason) {
    return 'Row $rowNumber: $reason';
  }

  @override
  String get importFailed => 'Import failed — nothing was changed.';

  @override
  String rowsSkipped(int count) {
    return '$count rows skipped';
  }

  @override
  String itemsToImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0 to import';
  }

  @override
  String get newItemLabel => 'new item';

  @override
  String get updateExisting => 'update existing';

  @override
  String get importing => 'Importing…';

  @override
  String importCount(int count) {
    return 'Import $count';
  }

  @override
  String createdCount(int count) {
    return '$count new';
  }

  @override
  String updatedCount(int count) {
    return '$count update';
  }

  @override
  String skippedCount(int count) {
    return '$count skipped';
  }

  @override
  String get enterValidAmount => 'Enter a valid amount';

  @override
  String get pickCustomerForMovement => 'Pick a customer for this movement';

  @override
  String get movementRecorded => 'Movement recorded';

  @override
  String get moneyIn => 'Money In';

  @override
  String get moneyOut => 'Money Out';

  @override
  String get type => 'Type';

  @override
  String get amountEtb => 'Amount (ETB)';

  @override
  String get customer => 'Customer';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get recordMoneyIn => 'Record Money In';

  @override
  String get recordMoneyOut => 'Record Money Out';

  @override
  String get sale => 'Sale';

  @override
  String get customerPayment => 'Customer payment';

  @override
  String get expense => 'Expense';

  @override
  String get ownerWithdrawal => 'Owner withdrawal';

  @override
  String get ownerDeposit => 'Owner deposit';

  @override
  String get other => 'Other';

  @override
  String get cashLedgerDescription =>
      'Every movement updates the cash ledger and the cash balance. Credit payments and manual refunds also adjust the customer\'s outstanding balance.';

  @override
  String get cashBalance => 'Cash balance';

  @override
  String get noCashMovementsYet => 'No cash movements yet';

  @override
  String get enterValidCountedAmount => 'Enter a valid counted amount';

  @override
  String get countSaved => 'Count saved';

  @override
  String get balanced => 'Balanced';

  @override
  String surplusAmount(String amount) {
    return 'Surplus $amount';
  }

  @override
  String shortAmount(String amount) {
    return 'Short $amount';
  }

  @override
  String get expectedCash => 'Expected cash';

  @override
  String get fromFirstMovement => 'From the store\'s first movement';

  @override
  String sinceLastCountDescription(String date) {
    return 'Since the last count ($date)\nExpected = money in minus money out in that window.';
  }

  @override
  String get cashAvailableEtb => 'Cash Available (ETB)';

  @override
  String get differenceLabel => 'Difference:';

  @override
  String get saveCount => 'Save Count';

  @override
  String get pastCounts => 'Past counts';

  @override
  String get noCountsYet => 'No counts yet';

  @override
  String expectedCounted(String expected, String counted) {
    return 'Expected $expected · Counted $counted';
  }

  @override
  String get cashTransactionNotFound => 'Cash transaction not found';

  @override
  String get direction => 'Direction';

  @override
  String get amount => 'Amount';

  @override
  String get note => 'Note';

  @override
  String get recordedBy => 'Recorded by';

  @override
  String get reference => 'Reference';

  @override
  String get document => 'Document';

  @override
  String get noCustomersYet => 'No customers yet';

  @override
  String owesAmount(String amount) {
    return 'Owes $amount';
  }

  @override
  String get noOutstandingBalance => 'No outstanding balance';

  @override
  String prepaidAmount(String amount) {
    return 'Prepaid $amount';
  }

  @override
  String get creditSale => 'Credit sale';

  @override
  String get payment => 'Payment';

  @override
  String get refund => 'Refund';

  @override
  String settleBalanceFor(String name) {
    return 'Settle balance — $name';
  }

  @override
  String settledAmount(String amount) {
    return 'Settled $amount';
  }

  @override
  String get customerStatement => 'Customer Statement';

  @override
  String generatedOnDate(String date) {
    return 'Generated: $date';
  }

  @override
  String get date => 'Date';

  @override
  String get entry => 'Entry';

  @override
  String get balance => 'Balance';

  @override
  String closingBalance(String amount) {
    return 'Closing balance: $amount';
  }

  @override
  String get settleBalance => 'Settle balance';

  @override
  String get sharePdf => 'Share PDF';

  @override
  String get noCustomerActivity => 'No activity for this customer';

  @override
  String get amountGreaterThanZero => 'Enter an amount greater than zero';

  @override
  String cannotSettleMore(String amount) {
    return 'Cannot settle more than the outstanding balance ($amount)';
  }

  @override
  String outstandingAmount(String amount) {
    return 'Outstanding $amount';
  }

  @override
  String get confirmPayment => 'Confirm Payment';

  @override
  String userRole(String name, String role) {
    return '$name ($role)';
  }

  @override
  String get bookCashTransaction => 'Book Cash Transaction';

  @override
  String get cashLedger => 'Cash Ledger';

  @override
  String get reconcileCash => 'Reconcile Cash';

  @override
  String get customerBalances => 'Customer Balances';

  @override
  String get dataVault => 'Data Vault';

  @override
  String get expandSidebar => 'Expand sidebar';

  @override
  String get collapseSidebar => 'Collapse sidebar';

  @override
  String todayCount(int count) {
    return '$count today';
  }

  @override
  String expiredOnDate(String date) {
    return 'EXPIRED $date';
  }

  @override
  String dateRange(String start, String end) {
    return '$start - $end';
  }

  @override
  String setupFailedDetail(String error) {
    return 'Setup failed: $error';
  }

  @override
  String get snapshotCreated => 'Snapshot created';

  @override
  String get snapshotCreateFailed => 'Could not create the snapshot';

  @override
  String get createBackup => 'Create Backup';

  @override
  String get noteHint => 'e.g. Before Stock Count';

  @override
  String get saveBackup => 'Save Backup';

  @override
  String get chooseBackupFile => 'Choose a backup file';

  @override
  String get importingUnavailable => 'Importing is not available here';

  @override
  String importedFile(String name) {
    return 'Imported $name';
  }

  @override
  String get importBackupFailed => 'Could not import this backup file';

  @override
  String get vaultLoadFailed => 'Could not load the vault';

  @override
  String get retry => 'Retry';

  @override
  String get noSnapshotsYet => 'No snapshots yet';

  @override
  String get createFirstBackup =>
      'Create your first backup to protect your store data.';

  @override
  String totalVaultSize(String size) {
    return 'Total vault size: $size';
  }

  @override
  String get importBackup => 'Import Backup';

  @override
  String get openBackupFile => 'Open backup file';

  @override
  String get deviceIdentity => 'Device identity';

  @override
  String deviceIdentityStore(String store, String count) {
    return 'Store: $store · $count users';
  }

  @override
  String deviceIdentityDescription(String id) {
    return 'This store\'s documents are numbered with device $id. Adopt it, or renumber this device.';
  }

  @override
  String get deviceIdentityUnnumbered =>
      'This backup carries no device identity. Enter one, or continue to adopt it as-is.';

  @override
  String deviceIdentitySuggestion(String id) {
    return 'Suggested: $id';
  }

  @override
  String get deviceIdentityRenumberNote =>
      'A renumbered device mints new references from 1; history keeps the old identity.';

  @override
  String get vaultDeviceIdInUse =>
      'This device ID is already used in the backup';

  @override
  String get verifyOwnerPinTitle => 'Verify owner PIN';

  @override
  String verifyOwnerPinDescription(String store) {
    return 'Enter the owner PIN for $store';
  }

  @override
  String get invalidPin => 'Incorrect PIN';

  @override
  String get continueText => 'Continue';

  @override
  String get or => 'or';

  @override
  String get unknownDate => 'Unknown date';

  @override
  String versionPrefix(String version) {
    return 'v$version';
  }

  @override
  String get business => 'Business';

  @override
  String get created => 'Created';

  @override
  String get device => 'Device';

  @override
  String get appVersion => 'App Version';

  @override
  String get schema => 'Schema';

  @override
  String get kind => 'Kind';

  @override
  String get size => 'Size';

  @override
  String get restore => 'Restore';

  @override
  String get export => 'Export';

  @override
  String get exportSnapshot => 'Export snapshot';

  @override
  String get exportSnapshotFailed => 'Could not export the snapshot';

  @override
  String get exportingUnavailable => 'Exporting is not available here';

  @override
  String get deleteSnapshotConfirm => 'Delete this snapshot?';

  @override
  String get deleteSnapshotDescription =>
      'The snapshot file will be removed from the vault. This cannot be undone.';

  @override
  String get snapshotDeleted => 'Snapshot deleted';

  @override
  String get deleteSnapshotFailed => 'Could not delete the snapshot';

  @override
  String get restoreBackupConfirm => 'Restore this backup?';

  @override
  String get restoreBackupDescription =>
      'Current data will be replaced.\n\nA safety snapshot of the current state will be created automatically.';

  @override
  String get snapshotRestored => 'Snapshot restored';

  @override
  String get restoreSnapshotFailed => 'Could not restore this snapshot';

  @override
  String get autoSnapshot => 'Auto Snapshot';

  @override
  String get manualBackup => 'Manual Backup';

  @override
  String get snapshot => 'Snapshot';

  @override
  String bytesLabel(int bytes) {
    return '$bytes B';
  }

  @override
  String kilobytesLabel(String size) {
    return '$size KB';
  }

  @override
  String megabytesLabel(String size) {
    return '$size MB';
  }
}
