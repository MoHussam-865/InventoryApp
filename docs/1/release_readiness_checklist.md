# Release Readiness Checklist

Target: v1.0.0-rc1
Date: 2026-05-24

## Quality Gates

- [x] `flutter analyze` passes with no issues.
- [x] `flutter test` passes.
- [x] Critical checkout transaction tests pass.
- [x] New widget coverage added for key desktop UI surfaces.

## Core Functionality

- [x] Category management supports create/rename/archive/restore.
- [x] Product management supports create/edit/archive/restore.
- [x] POS checkout validates stock and updates inventory atomically.
- [x] Invoice history view loads and selects invoice details.
- [x] Invoice PDF generation and print/share actions are available.

## Data Integrity

- [x] Soft-delete is implemented for categories/products.
- [x] Category archive guards enforce no active children/products.
- [x] Invoice item snapshot fields preserve historical values.
- [x] Foreign keys are enabled in SQLite connection.

## Localization

- [x] English and Arabic ARB files are present.
- [x] UI strings are localized through generated delegates.
- [x] Repository error handling uses stable localization codes.
- [x] Invoice PDF labels are parameterized and passed from localized UI.
- [ ] Unicode font embedding for multilingual PDF output is verified (recommended follow-up).

## UX and Desktop Polish

- [x] Warm neutral theme and typography hierarchy applied.
- [x] Heavy card/elevation usage reduced in key screens.
- [x] Hover feedback present for major interactive rows.
- [x] Slim scrollbars are enabled and visible.
- [x] Smooth transitions added for cart and detail/list state changes.
- [x] Keyboard shortcut for checkout (`Ctrl+Enter`) present.

## Operational Readiness

- [x] Backup/restore guide exists.
- [x] Testing issues log exists.
- [x] Project structure documentation exists.
- [x] Draft release notes exist.

## Sign-off

- Engineering: [ ]
- Product: [ ]
- QA: [ ]
