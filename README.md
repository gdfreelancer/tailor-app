# Tailor Wala

Offline-first tailoring shop management app built with Flutter.

## Phase 1
- App foundation and warm Tailor Wala visual theme
- Animated splash and onboarding
- Shop profile setup
- Language, currency and measurement-unit preferences
- Business preferences and dashboard shell
- Secure local preference storage with flutter_secure_storage

Business records are intentionally in-memory only during the UI/functionality development phase. No database or sqflite is included yet.


## Phase 6 — Inventory and Staff Management
- Inventory catalog for fabric, thread, buttons, zippers, lining, accessories and other tailoring materials.
- Stock quantities, units, unit costs, suppliers, reorder thresholds and stock valuation.
- Stock-in / stock-out adjustments with reasons, notes and movement history.
- Low-stock alerts, category filters and inventory search.
- Staff directory with role, contact details, pay basis, pay amount, joining date and active/inactive status.
- Daily attendance marking (Present, Absent, Half day, Leave) with attendance history.
- Inventory and staff access from the shop finance hub and dashboard.
- All inventory, staff and attendance records remain in temporary in-memory state; no database or backend is used.
