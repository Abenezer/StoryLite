/// The kind of business a store is (see CONTEXT.md, "Store type").
///
/// A fixed, closed list of stable codes — informational in V1 and localized
/// for display. The codes are stable so a future feature (e.g. expiry defaults)
/// can key behavior off them without a migration.
enum StoreType {
  shop('shop'),
  boutique('boutique'),
  constructionSupply('construction_supply'),
  hardwareStore('hardware_store'),
  stationery('stationery'),
  grocery('grocery'),
  pharmacy('pharmacy'),
  electronics('electronics'),
  restaurantCafe('restaurant_cafe'),
  other('other');

  const StoreType(this.code);

  final String code;

  static StoreType? fromCode(String? code) {
    if (code == null) return null;
    for (final type in StoreType.values) {
      if (type.code == code) return type;
    }
    return null;
  }
}