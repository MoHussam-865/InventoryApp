# Testing Issues Log

Date: 2026-05-24
Owner: Engineering
Scope: Track test gaps, flaky behavior, and recently resolved test defects.

## Current Status

- `flutter analyze`: passing (no issues).
- `flutter test`: expected to pass after latest fixes in this phase.
- New coverage added for inventory dialogs, POS cart UI, invoice detail UI, and invoice PDF service.

## Resolved Today

1. Product dialog dropdown startup assertion
- Symptom: `DropdownButtonFormField` asserted when initial category id was not available during first async render.
- Root cause: `initialValue` used before category list was loaded.
- Fix: Guarded dropdown initial value against available ids and enabled `isExpanded` to avoid overflow.
- Files: `lib/features/inventory/views/dialogs/product_form_dialog.dart`, `test/features/inventory/views/dialogs/product_form_dialog_test.dart`.

2. Cart panel UI test expectation mismatch
- Symptom: Test expected one `"$50.00"` text but UI correctly rendered subtotal and total.
- Root cause: Over-strict finder assertion in test.
- Fix: Updated assertion to accept multiple matches.
- Files: `test/features/pos/views/cart_panel_test.dart`.

3. Invoice PDF service tests failing on locale initialization
- Symptom: `LocaleDataException` from `DateFormat` during unit tests.
- Root cause: `intl` date symbols not initialized in test process.
- Fix: Added `initializeDateFormatting('en')` in `setUpAll`.
- Files: `test/features/invoices/services/invoice_pdf_service_test.dart`.

## Open Risks (Non-Blocking)

1. PDF Unicode font coverage
- Observation: test runs print warnings that default Helvetica fonts do not fully support Unicode glyphs.
- Impact: Non-Latin invoice content (especially Arabic PDF text rendering) may require explicit Unicode font embedding for guaranteed output fidelity.
- Suggested follow-up: Embed a bundled Unicode TTF and switch PDF text style to that font for multilingual invoices.

## Regression Commands

Run these before release:

```bash
flutter analyze
flutter test
```
