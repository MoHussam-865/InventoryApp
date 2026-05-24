# Phase 0 — Technical Decisions

Recorded before Phase 1 implementation starts. These defaults were chosen based on
the README scope and the architecture guidelines in `docs/instructions.md`.
They can be revised before the affected phase begins.

| # | Question | Decision |
|---|----------|----------|
| 1 | Invoice numbering | Auto-increment integer from the DB (matches the README schema `id` field). No custom format in v1. |
| 2 | Currency & precision | No hardcoded currency symbol. Format strings live in ARB files so each locale defines its own. Display with 2 decimal places. |
| 3 | Tax model | **None in v1.** `total_amount` = sum of item sub-totals only. |
| 4 | Discounts | **None in v1.** No invoice-level or item-level discount fields. |
| 5 | Stock policy | **Block checkout** when requested quantity exceeds `stock_quantity`. Return `InsufficientStockException`; never allow negative stock. |
| 6 | Category soft-delete | **Blocked** if the category has any active children or active products. User must deactivate/move children first. |
| 7 | Restore flow | **Included in v1.** Both categories and products expose a restore (re-activate) action in the UI. |
| 8 | Localization scope | **English + Arabic from the first commit.** All ARB keys defined in both files from day one. |
| 9 | Desktop targets | **Windows primary.** Code remains cross-platform (linux/macos runners stay), but only Windows is QA-tested in v1. |
| 10 | Invoice PDF branding | **Minimal in v1.** Header shows app name, date, and client name. No logo, tax ID, or footer terms. These are ARB strings so they can be extended later. |
