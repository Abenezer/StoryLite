# Relative day headers for sales list

## Problem

The sales list in `lib/features/sales/presentation/sale_list.dart` currently shows absolute dates (`DD/MM/YYYY`) in day-group headers. The user wants relative labels for recent days (today, yesterday, weekday with days ago) with a fallback to exact dates for older sales.

## Proposed change

In `_buildDayHeader`, replace `formatDate(date)` with a new localized function that returns:

- **0 days old** (same calendar day as now) → `Today`
- **1 day old** → `Yesterday`
- **2–6 days old** → `{Weekday} ({n} days ago)` (e.g. `Wed (2 days ago)`, `Tue (3 days ago)`)
- **7+ days old** → exact date `DD/MM/YYYY` (existing `formatDate`)

### Example sequence
```
Today     ·  3 sales  ·  ETB 12,400
Yesterday ·  1 sale   ·  ETB 2,500
Wed (2 days ago) ·  2 sales  ·  ETB 5,000
Tue (3 days ago) ·  1 sale   ·  ETB 1,200
Sat (6 days ago) ·  4 sales  ·  ETB 8,700
13/08/2026       ·  2 sales  ·  ETB 3,100
```

## Files to modify

| File | Change |
|------|--------|
| `storylite/lib/l10n/app_en.arb` | Add `mon`…`sun`, `daysAgo` strings |
| `storylite/lib/l10n/app_am.arb` | Add `mon`…`sun`, `daysAgo` strings (translator fill-in needed) |
| `storylite/lib/core/utils/date_format.dart` | Add `formatDayHeader(BuildContext context, DateTime dt)` |
| `storylite/lib/features/sales/presentation/sale_list.dart` | Replace `formatDate(date)` with `formatDayHeader(context, date)` |
| `storylite/lib/l10n/app_localizations_en.dart` | Regenerate via `flutter gen-l10n` |
| `storylite/lib/l10n/app_localizations_am.dart` | Regenerate via `flutter gen-l10n` |
| `storylite/lib/l10n/app_localizations.dart` | Regenerate via `flutter gen-l10n` |

## Exact edits

### `lib/l10n/app_en.arb`

Add after line 88 (`"custom": "Custom"`):

```json
  "mon": "Mon",
  "tue": "Tue",
  "wed": "Wed",
  "thu": "Thu",
  "fri": "Fri",
  "sat": "Sat",
  "sun": "Sun",
  "daysAgo": "{count} days ago",
  "@daysAgo": {
    "placeholders": {
      "count": {"type": "int"}
    }
  }
```

### `lib/l10n/app_am.arb`

Add after line 88 (`"custom": "ብጁ"`) with placeholder values (native translator should replace):

```json
  "mon": "ሰኞ",
  "tue": "ማ",
  "wed": "ረ",
  "thu": "ሐ",
  "fri": "ዓ",
  "sat": "ቅ",
  "sun": "እ",
  "daysAgo": "{count} ቀናት በፊት",
  "@daysAgo": {
    "placeholders": {
      "count": {"type": "int"}
    }
  }
```

### `lib/core/utils/date_format.dart`

Add before the existing functions:

```dart
import 'package:flutter/widgets.dart';
import '../l10n/app_localizations.dart';

String formatDayHeader(BuildContext context, DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dt.year, dt.month, dt.day);
  final diffDays = today.difference(target).inDays;

  if (diffDays == 0) return AppLocalizations.of(context).today;
  if (diffDays == 1) return AppLocalizations.of(context).yesterday;
  if (diffDays >= 2 && diffDays <= 6) {
    final weekday = dt.weekday;
    final l10n = AppLocalizations.of(context);
    String weekdayStr;
    switch (weekday) {
      case DateTime.monday:    weekdayStr = l10n.mon; break;
      case DateTime.tuesday:   weekdayStr = l10n.tue; break;
      case DateTime.wednesday: weekdayStr = l10n.wed; break;
      case DateTime.thursday:  weekdayStr = l10n.thu; break;
      case DateTime.friday:    weekdayStr = l10n.fri; break;
      case DateTime.saturday:  weekdayStr = l10n.sat; break;
      case DateTime.sunday:    weekdayStr = l10n.sun; break;
      default:                 weekdayStr = '';
    }
    return '$weekdayStr (${l10n.daysAgo(diffDays)})';
  }
  return formatDate(dt);
}
```

### `lib/features/sales/presentation/sale_list.dart`

Line 116: replace

```dart
Expanded(child: Text(formatDate(date), style: const TextStyle(fontWeight: FontWeight.bold))),
```

with

```dart
Expanded(child: Text(formatDayHeader(context, date), style: const TextStyle(fontWeight: FontWeight.bold))),
```

## Regeneration

After editing ARB files:

```bash
flutter gen-l10n
```

Or if the project uses build_runner for l10n (check `pubspec.yaml`):

```bash
flutter run build_runner build
```

## Validation

1. `dart analyze lib/` — zero errors
2. Manual check: build+serve web, create sales with dates spanning today, yesterday, 2–6 days ago, and 7+ days ago. Verify headers.
3. Run `flutter test` to ensure no regressions.
4. Toggle app locale to Amharic and verify weekday labels render correctly.

## Open question

**Cutoff threshold**: The plan uses a hard cutoff of 6 days ago for weekday+days ago labels (i.e. 7+ days → exact date). This keeps the current week readable and drops to exact dates once a sale is a week or older.

- **Recommended**: 6 days (matches the user's "gradually" wording and the natural week boundary).
- **Alternative**: 13 days (two full weeks of weekday+days ago labels).

Which cutoff do you prefer?
