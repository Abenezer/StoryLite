# 02 — Item description: form, list, search

**What to build:** Surface `Item.description` everywhere the design agreed. In the item
form (item_form.dart) add a multiline free-text field (no length cap, optional). In the
item list (item_list.dart) show it as a subtitle line on the row. Include it in item
search — `ItemService.getItems` currently matches name only (item_service.dart:149-151),
extend the match to description. Do NOT add description to sale/receiving line items or to
the on-the-fly receiving dialog — those stay minimal by design.

**Blocked by:** 01

**Status:** ready-for-agent

- [ ] Multiline `description` TextFormField in item_form.dart, persisted on create and update
- [ ] Item list row shows description as a subtitle line (when non-empty)
- [ ] Search matches description as well as name, case-insensitive
- [ ] `dart analyze lib/` clean

**Blocking:** 04