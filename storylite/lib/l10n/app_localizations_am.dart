// Generated code, do not edit.
import 'package:flutter/foundation.dart';

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appName => 'ስቶሪላይት';

  @override
  String get home => 'መነሻ';

  @override
  String get sales => 'ሽያጮች';

  @override
  String get receipts => 'ደረሰኞች';

  @override
  String get stock => 'ክምችት';

  @override
  String get products => 'ምርቶች';

  @override
  String get settings => 'ቅንብሮች';

  @override
  String get logout => 'ውጣ';

  @override
  String get newProduct => 'አዲስ ምርት';

  @override
  String get product => 'ምርት';

  @override
  String get categories => 'ምድቦች';

  @override
  String get units => 'መለኪያዎች';

  @override
  String get newSale => 'አዲስ ሽያጭ';

  @override
  String get saleDetails => 'የሽያጭ ዝርዝር';

  @override
  String get receiveItems => 'ዕቃ ተቀበል';

  @override
  String get receivingHistory => 'የመቀበያ ታሪክ';

  @override
  String get receiptDetails => 'የደረሰኝ ዝርዝር';

  @override
  String get adjustStock => 'ክምችት አስተካክል';

  @override
  String get manageUsers => 'ተጠቃሚዎችን ያስተዳድሩ';

  @override
  String get currency => 'ምንዛሬ';

  @override
  String get currencyValue => 'ETB (የኢትዮጵያ ብር)';

  @override
  String get deviceId => 'የመሳሪያ መለያ';

  @override
  String get store => 'ሱቅ';

  @override
  String get unknown => 'ያልታወቀ';

  @override
  String get welcomeToStoryLite => 'እንኳን ወደ ስቶሪላይት በደህና መጡ';

  @override
  String get setupYourStore => 'ሱቅዎን ያዘጋጁ';

  @override
  String get storeName => 'የሱቅ ስም';

  @override
  String get storeNameHint => 'ለምሳሌ፦ የኔ ሱቅ';

  @override
  String get yourName => 'ስምዎ';

  @override
  String get ownerNameHint => 'የባለቤቱ ስም';

  @override
  String get pin => 'ፒን';

  @override
  String get pinHint => 'ቢያንስ 4 አሃዝ ፒን ይምረጡ';

  @override
  String get deviceIdHint => 'የመጀመሪያ መሳሪያ = 1';

  @override
  String get deviceIdDescription => 'ይህ የመጀመሪያ መሳሪያ ከሆነ 1 ሆኖ ይቀጥል።';

  @override
  String get start => 'ጀምር';

  @override
  String get required => 'ያስፈልጋል';

  @override
  String get pinMinLength => 'ፒን ቢያንስ 4 አሃዝ መሆን አለበት';

  @override
  String get mustBePositiveNumber => 'አዎንታዊ ቁጥር መሆን አለበት';

  @override
  String get setupFailed => 'ማዋቀር አልተሳካም';

  @override
  String get user => 'ተጠቃሚ';

  @override
  String get unlock => 'ክፈት';

  @override
  String get enterPin => 'ፒን ያስገቡ';

  @override
  String get incorrectPin => 'የተሳሳተ ፒን';

  @override
  String get attention => 'ትኩረት';

  @override
  String get lowStock => 'ዝቅተኛ ክምችት';

  @override
  String get expiring => 'ጊዜው የሚያበቃ';

  @override
  String get expired => 'ጊዜው ያለፈ';

  @override
  String get expiredPrefix => 'ጊዜው ያለፈ';

  @override
  String productsWithoutSellingPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ምርቶች ያለ መሸጫ ዋጋ',
      one: '$count ምርት ያለ መሸጫ ዋጋ',
    );
    return '$_temp0';
  }

  @override
  String productsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ምርቶች ትኩረት ያስፈልጋቸዋል',
      one: '$count ምርት ትኩረት ያስፈልገዋል',
    );
    return '$_temp0';
  }

  @override
  String get overview => 'አጠቃላይ እይታ';

  @override
  String get todaysActivity => 'የዛሬ እንቅስቃሴ';

  @override
  String get recentActivity => 'የቅርብ ጊዜ እንቅስቃሴ';

  @override
  String get revenue => 'ገቢ';

  @override
  String get cogs => 'COGS';

  @override
  String get profit => 'ትርፍ';

  @override
  String transactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count እንቅስቃሴዎች',
      one: '$count እንቅስቃሴ',
    );
    return '$_temp0';
  }

  @override
  String get received => 'የተቀበለ';

  @override
  String receiptsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ደረሰኞች',
      one: '$count ደረሰኝ',
    );
    return '$_temp0';
  }

  @override
  String get adjustments => 'ማስተካከያዎች';

  @override
  String get viewStock => 'ክምችት ይመልከቱ';

  @override
  String get today => 'ዛሬ';

  @override
  String get yesterday => 'ትናንት';

  @override
  String get thisWeek => 'በዚህ ሳምንት';

  @override
  String get thisMonth => 'በዚህ ወር';

  @override
  String get custom => 'ብጁ';

  @override
  String get mon => 'ሰኞ';

  @override
  String get tue => 'ማ';

  @override
  String get wed => 'ረ';

  @override
  String get thu => 'ሐ';

  @override
  String get fri => 'ዓ';

  @override
  String get sat => 'ቅ';

  @override
  String get sun => 'እ';

  @override
  String daysAgo(int count) {
    return '$count ቀናት በፊት';
  }

  @override
  String get searchProductHint => 'የምርት ስም ወይም ኮድ ይፈልጉ';

  @override
  String get frequentlySold => 'በተደጋጋሚ የሚሸጡ';

  @override
  String get allProducts => 'ሁሉም ምርቶች';

  @override
  String searchResults(int count) {
    return 'የፍለጋ ውጤቶች ($count)';
  }

  @override
  String get noProductsFound => 'ምንም ምርት አልተገኘም';

  @override
  String stockCount(num count, String unit) {
    return 'ክምችት፦ $count $unit';
  }

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ዕቃዎች',
      one: '$count ዕቃ',
    );
    return '$_temp0';
  }

  @override
  String get completeSale => 'ሽያጩን ያጠናቅቁ';

  @override
  String get reviewSale => 'ሽያጭ ይገምግሙ';

  @override
  String get cartEmpty => 'ቅርጫቱ ባዶ ነው';

  @override
  String get total => 'ድምር';

  @override
  String get additionalOptions => 'ተጨማሪ አማራጮች';

  @override
  String get additionalOptionsDesc =>
      'ደንበኛ፣ የክፍያ ዘዴ፣ ቅናሽ እና ማስታወሻዎች በቅርቡ ይመጣሉ።';

  @override
  String get completing => 'በማጠናቀቅ ላይ...';

  @override
  String get enterValidQuantity => 'ትክክለኛ ብዛት ያስገቡ';

  @override
  String get enterValidPrice => 'ትክክለኛ ዋጋ ያስገቡ';

  @override
  String quantityWithUnit(String unit) {
    return 'ብዛት ($unit)';
  }

  @override
  String get unitPriceEtb => 'የአንዱ ዋጋ (ETB)';

  @override
  String get set => 'አስቀምጥ';

  @override
  String get setPrice => 'ዋጋ አስቀምጥ';

  @override
  String listPrice(String price) {
    return 'የዝርዝር ዋጋ፦ $price';
  }

  @override
  String get each => 'እያንዳንዱ';

  @override
  String get priceOverride => '(ተሻር)';

  @override
  String get saleCompleted => 'ሽያጭ ተጠናቋል';

  @override
  String get noSalesYet => 'እስካሁን ምንም ሽያጭ የለም';

  @override
  String get createFirstSale => 'ለመጀመር የመጀመሪያ ሽያጭዎን ይፍጠሩ';

  @override
  String saleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ሽያጮች',
      one: '$count ሽያጭ',
    );
    return '$_temp0';
  }

  @override
  String get voided => 'ተሰርዟል';

  @override
  String get voidSale => 'ሽያጭ ሰርዝ';

  @override
  String voidSaleConfirm(String refNo) {
    return 'ሽያጭ $refNo ይሰረዝ? ክምችቱ ይመለሳል።';
  }

  @override
  String get cancel => 'ይቅር';

  @override
  String get voidButton => 'ሰርዝ';

  @override
  String get saleVoidedStockRestored => 'ሽያጭ ተሰርዟል፣ ክምችት ተመልሷል';

  @override
  String get saleNotFound => 'ሽያጩ አልተገኘም';

  @override
  String get items => 'ዕቃዎች';

  @override
  String get frequentlyReceived => 'በተደጋጋሚ የሚቀርቡ';

  @override
  String addedStock(String qty, String price) {
    return 'ተጨምሯል፦ +$qty @ $price';
  }

  @override
  String get edit => 'አርትዕ';

  @override
  String get receive => 'ተቀበል';

  @override
  String productAndUnitCount(int productCount, String unitCount) {
    String _temp0 = intl.Intl.pluralLogic(
      productCount,
      locale: localeName,
      other: '$productCount ምርቶች',
      one: '$productCount ምርት',
    );
    return '$_temp0 | $unitCount ክፍሎች';
  }

  @override
  String get postReceipt => 'ደረሰኝ አስገባ';

  @override
  String get receivingSummary => 'የመቀበያ ማጠቃለያ';

  @override
  String get noItemsReceived => 'እስካሁን ምንም ዕቃ አልተቀበለም';

  @override
  String get posting => 'በማስገባት ላይ...';

  @override
  String get additionalDetails => 'ተጨማሪ ዝርዝሮች';

  @override
  String get supplierOptional => 'አቅራቢ (አማራጭ)';

  @override
  String get receiptDate => 'የደረሰኝ ቀን';

  @override
  String get referenceFieldNote =>
      'የማጣቀሻ ቁጥር እና ሌሎች የደረሰኝ መስኮች በዚህ ስሪት አያስፈልጉም።';

  @override
  String get unitsLabel => 'ክፍሎች';

  @override
  String get enterValidCostPrice => 'ትክክለኛ የዋጋ ዋጋ ያስገቡ';

  @override
  String receivedQuantity(String unit) {
    return 'የተቀበለው ብዛት ($unit)';
  }

  @override
  String get unitCostEtb => 'የአንዱ ዋጋ (ETB)';

  @override
  String get add => 'ጨምር';

  @override
  String currentStock(String qty, String unit) {
    return 'አሁን ያለ ክምችት፦ $qty $unit';
  }

  @override
  String get itemsReceivedSuccessfully => 'ዕቃዎች በተሳካ ሁኔታ ተቀብለዋል';

  @override
  String get noReceiptsYet => 'እስካሁን ምንም ደረሰኝ የለም';

  @override
  String get receivedItemsWillAppear => 'የተቀበሉት ዕቃዎች እዚህ ይታያሉ';

  @override
  String get newReceipt => 'አዲስ ደረሰኝ';

  @override
  String get searchProducts => 'ምርቶችን ይፈልጉ...';

  @override
  String get inactive => 'ያልነቃ';

  @override
  String get noProductsYet => 'እስካሁን ምንም ምርት የለም';

  @override
  String get productsAfterReceiving => 'ዕቃ ከተቀበሉ በኋላ ምርቶች ይታያሉ';

  @override
  String get noPrice => 'ዋጋ የለም';

  @override
  String get expiredProduct => 'ጊዜው ያለፈ';

  @override
  String expiresDate(String date) {
    return 'የሚያበቃው $date';
  }

  @override
  String expPrefix(String date) {
    return 'የሚያበቃ፦ $date';
  }

  @override
  String get productName => 'የምርት ስም';

  @override
  String get category => 'ምድብ';

  @override
  String get unit => 'መለኪያ';

  @override
  String get costPrice => 'የመግዣ ዋጋ (ETB)';

  @override
  String get sellingPrice => 'የመሸጫ ዋጋ (ETB)';

  @override
  String get lowStockThreshold => 'ዝቅተኛ ክምችት ደረጃ';

  @override
  String get optional => 'አማራጭ';

  @override
  String get allowPriceOverride => 'ዋጋ መሻር ፍቀድ';

  @override
  String get allowPriceOverrideDesc => 'ኦፕሬተር በሽያጭ ጊዜ ዋጋ መቀየር ይችላል';

  @override
  String get expiryDate => 'የሚያበቃበት ቀን';

  @override
  String get notSet => 'አልተቀመጠም';

  @override
  String get none => 'ምንም';

  @override
  String get createProduct => 'ምርት ይፍጠሩ';

  @override
  String get updateProduct => 'ምርት ያዘምኑ';

  @override
  String get activateProduct => 'ምርት ያንቁ';

  @override
  String get deactivateProduct => 'ምርት ያቦዝኑ';

  @override
  String get productActivated => 'ምርት ነቅቷል';

  @override
  String get productDeactivated => 'ምርት ቦዝኗል';

  @override
  String get newCategory => 'አዲስ ምድብ';

  @override
  String get categoryName => 'የምድብ ስም';

  @override
  String get addCategory => 'ምድብ ጨምር';

  @override
  String get noCategoriesYet => 'እስካሁን ምንም ምድብ የለም';

  @override
  String get newUnit => 'አዲስ መለኪያ';

  @override
  String get unitNameHint => 'የመለኪያ ስም (ለምሳሌ፦ ቦክስ)';

  @override
  String get symbolHint => 'ምልክት (ለምሳሌ፦ ቦ)';

  @override
  String get allowsDecimals => 'አስርዮሽ ይፈቀዳል';

  @override
  String get builtIn => 'አብሮ የተሰራ';

  @override
  String get customUnit => 'ብጁ';

  @override
  String get addCustomUnit => 'ብጁ መለኪያ ጨምር';

  @override
  String get search => 'ፈልግ...';

  @override
  String get noProductsInStock => 'በክምችት ውስጥ ምንም ምርት የለም';

  @override
  String currentStockCount(String count) {
    return 'አሁን ያለ ክምችት፦ $count';
  }

  @override
  String get quantityChange => 'የብዛት ለውጥ';

  @override
  String get quantityChangeHint => 'ለምሳሌ +5 ወይም -3';

  @override
  String get reason => 'ምክንያት';

  @override
  String get reasonHint => 'ለምሳሌ፦ ተበላሽቷል፣ እንደገና መቁጠር፣ ጊዜው አልፏል';

  @override
  String get movementHistory => 'የእንቅስቃሴ ታሪክ';

  @override
  String get noMovementsYet => 'እስካሁን ምንም እንቅስቃሴ የለም';

  @override
  String get enterQuantityChange => 'የብዛት ለውጥ ያስገቡ';

  @override
  String get enterValidNumber => 'ትክክለኛ ቁጥር ያስገቡ';

  @override
  String get enterReason => 'ምክንያት ያስገቡ';

  @override
  String get stockAdjusted => 'ክምችት ተስተካክሏል';

  @override
  String get owner => 'ባለቤት';

  @override
  String get operators => 'ኦፕሬተሮች';

  @override
  String get noOperatorsYet => 'እስካሁን ምንም ኦፕሬተር የለም';

  @override
  String get operator => 'ኦፕሬተር';

  @override
  String get addOperator => 'ኦፕሬተር ጨምር';

  @override
  String get name => 'ስም';

  @override
  String get pinWithDigits => 'ፒን (4+ አሃዞች)';

  @override
  String get confirmPin => 'ፒን ያረጋግጡ';

  @override
  String get pinsDoNotMatch => 'ፒኖቹ አይዛመዱም';

  @override
  String get deleteOperator => 'ኦፕሬተር ሰርዝ';

  @override
  String get areYouSure => 'እርግጠኛ ነዎት?';

  @override
  String get delete => 'ሰርዝ';

  @override
  String get language => 'ቋንቋ';

  @override
  String get theme => 'ገጽታ';

  @override
  String get themeSystem => 'ስርዓት';

  @override
  String get themeLight => 'ብርሃን';

  @override
  String get themeDark => 'ጨለማ';

  @override
  String get amharic => 'አማርኛ';

  @override
  String get english => 'English';

  @override
  String get saving => 'በማስቀመጥ ላይ...';

  @override
  String get save => 'አስቀምጥ';

  @override
  String get close => 'ዝጋ';

  @override
  String get ok => 'እሺ';

  @override
  String get error => 'ስህተት';

  @override
  String get success => 'ተሳክቷል';

  @override
  String get loading => 'በመጫን ላይ...';

  @override
  String get activity => 'እንቅስቃሴ';

  @override
  String get allEvents => 'ሁሉም';

  @override
  String get eventSaleCreated => 'ሽያጭ ተፈጠረ';

  @override
  String get eventSaleVoided => 'ሽያጭ ተሰርዟል';

  @override
  String get eventReceivingCreated => 'እቃዎች ተቀብለዋል';

  @override
  String get eventStockAdjusted => 'ክምችት ተስተካክሏል';

  @override
  String get eventProductCreated => 'ምርት ተፈጠረ';

  @override
  String get eventProductUpdated => 'ምርት ተሻሽሏል';

  @override
  String get eventCategoryCreated => 'ምድብ ተፈጠረ';

  @override
  String get eventUnitCreated => 'ክፍል ተፈጠረ';

  @override
  String get eventUserCreated => 'ተጠቃሚ ተፈጠረ';

  @override
  String get eventUserDeleted => 'ተጠቃሚ ተሰርዟል';

  @override
  String createdBy(String name) {
    return 'በ$name የተፈጠረ';
  }

  @override
  String get noActivityYet => 'እስካሁን እንቅስቃሴ የለም';

  @override
  String get noActivityMatches => 'ከዚህ ማጣሪያ ጋር የሚስማማ እንቅስቃሴ የለም';

  @override
  String deviceLabel(int id) {
    return 'መሣሪያ $id';
  }

  @override
  String get version => 'ስሪት';
}
