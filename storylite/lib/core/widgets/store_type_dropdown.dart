import 'package:material_ui/material_ui.dart';

import '../models/store_type.dart';
import '../../l10n/app_localizations.dart';

/// The localized display label for a [StoreType] (CONTEXT.md, "Store type").
String storeTypeLabel(AppLocalizations l10n, StoreType type) {
  switch (type) {
    case StoreType.shop:
      return l10n.storeTypeShop;
    case StoreType.boutique:
      return l10n.storeTypeBoutique;
    case StoreType.constructionSupply:
      return l10n.storeTypeConstructionSupply;
    case StoreType.hardwareStore:
      return l10n.storeTypeHardwareStore;
    case StoreType.stationery:
      return l10n.storeTypeStationery;
    case StoreType.grocery:
      return l10n.storeTypeGrocery;
    case StoreType.pharmacy:
      return l10n.storeTypePharmacy;
    case StoreType.electronics:
      return l10n.storeTypeElectronics;
    case StoreType.restaurantCafe:
      return l10n.storeTypeRestaurantCafe;
    case StoreType.other:
      return l10n.storeTypeOther;
  }
}

/// The onboarding/settings store-type picker — a closed, localized dropdown of
/// the stable [StoreType] codes.
class StoreTypeDropdown extends StatelessWidget {
  const StoreTypeDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final StoreType? value;
  final ValueChanged<StoreType?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DropdownButtonFormField<StoreType>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: l10n.storeType),
      items: [
        for (final type in StoreType.values)
          DropdownMenuItem(
            value: type,
            child: Text(storeTypeLabel(l10n, type)),
          ),
      ],
      validator: (v) => v == null ? l10n.required : null,
      onChanged: onChanged,
    );
  }
}