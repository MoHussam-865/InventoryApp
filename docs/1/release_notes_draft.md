# Release Notes Draft

Version: v1.0.0-rc1
Date: 2026-05-24
Status: Draft

## Highlights

- Introduced a premium desktop UI polish pass with a warm-neutral visual system.
- Improved consistency across Inventory, POS, and Invoices screens using whitespace-led grouping, subtle dividers, and hover feedback.
- Added smoother UI transitions for cart and invoice state changes.
- Localized exception handling now uses stable error codes and UI mapping.
- Invoice PDF labels are now supplied from localized UI strings.

## What Changed

### UI/UX

- Refined theme tokens (typography, scrollbars, focus style).
- Reduced card-heavy presentation in inventory and invoice lists.
- Added low-latency hover states for key desktop rows.
- Improved list/detail transitions with `AnimatedSwitcher` and animated row treatments.

### Reliability and Validation

- Fixed a theme/test baseline mismatch and restored clean analyzer output.
- Fixed product form dropdown initialization edge case under async category loading.
- Added targeted tests for:
  - category dialog behavior,
  - product dialog behavior,
  - POS cart panel behavior,
  - invoice detail panel rendering/actions,
  - invoice PDF service generation path.

### Localization

- Added new validation keys:
  - `validationCategoryHasSubcategories`
  - `validationCategoryHasProducts`
  - `validationCartNotEmpty`
- Regenerated localization delegates for English and Arabic.

## Known Follow-up

- PDF Unicode font embedding is recommended to guarantee full glyph support for Arabic content in generated PDFs.

## Upgrade / Migration Notes

- No schema migration required (`schemaVersion` remains unchanged).
- Existing local databases remain compatible.
