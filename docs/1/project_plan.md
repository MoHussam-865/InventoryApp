# InventoryApp Implementation Plan (Phased)

This document is a planning artifact only. No implementation code is included.

## Objectives

Build a minimalist, offline-first desktop inventory and invoice app with:
- Infinite nested categories (Adjacency List model)
- Product management and stock tracking
- POS checkout flow
- PDF invoice generation and printing
- Soft-delete behavior for historical integrity

All implementation must follow:
- MVVM architecture using Riverpod Notifiers
- Drift-based local database
- Localization-first UI (no hardcoded user-facing strings)
- Test coverage for data layer, ViewModels, and key widgets
- Desktop responsive behavior and keyboard-friendly workflows

## Phase 0 - Alignment and Technical Decisions

Goal: Lock down product rules and non-functional requirements before coding.

Deliverables:
- Confirmed functional decisions (pricing, taxes, invoice numbering, stock rules)
- Confirmed language and localization requirements
- Confirmed desktop target(s) and printing expectations
- Finalized folder and module boundaries for MVVM

Exit criteria:
- Open questions in this document are answered.

## Phase 1 - Project Foundations

Goal: Establish app skeleton and cross-cutting foundations.

Scope:
- Define folder structure by layers:
  - core (theme, localization setup, shared utils, error models)
  - data (drift db, tables, daos, repositories)
  - features (views, viewmodels, feature-specific models)
- Configure app bootstrap with Riverpod ProviderScope
- Establish centralized ThemeData and spacing/typography tokens
- Configure localization pipeline (ARB files, delegates, supported locales)
- Define app routing/navigation shell for desktop layout

Deliverables:
- Clean app shell with localized placeholder text only from ARB
- Shared error handling contract for async/database operations
- Baseline architecture docs and conventions

Exit criteria:
- App runs with architecture skeleton and localization wired.

## Phase 2 - Database Layer (Drift + SQLite)

Goal: Implement persistent storage and data access abstractions.

Scope:
- Create Drift database and table definitions:
  - categories (self-referencing parent_id)
  - products (category_id, price, stock_quantity, is_active)
  - invoices (client_name, date, total_amount)
  - invoice_items (invoice_id, product_id, product_name snapshot, unit_price, quantity, sub_total)
- Add foreign keys, indexes, and integrity constraints
- Define DAOs and repository interfaces/implementations
- Add migrations strategy for future schema changes
- Add transaction boundaries for checkout operations

Deliverables:
- Compilable Drift schema and generated code
- Repository methods used by features
- Seed/test fixtures for in-memory DB testing

Exit criteria:
- CRUD and relation queries pass unit tests.

## Phase 3 - Category and Product Management

Goal: Implement inventory administration workflows.

Scope:
- Category tree features:
  - create root/sub-category
  - rename category
  - soft-delete category behavior
  - nested tree retrieval and display
- Product features:
  - create/edit product
  - attach product to category
  - stock updates
  - soft-delete/restore visibility
- ViewModels using Notifier/AsyncNotifier only (no UI logic)

Deliverables:
- Inventory screens with responsive desktop layouts
- Validation and user-friendly error states
- Keyboard-assisted navigation where relevant

Exit criteria:
- Full category/product workflows function with persistence.

## Phase 4 - POS and Checkout Workflow

Goal: Build fast sales flow and stock-safe invoice creation.

Scope:
- Product search/select into cart
- Cart operations (add/remove/change quantity)
- Real-time totals calculation
- Checkout pipeline:
  - validate stock
  - create invoice + invoice items
  - deduct stock atomically in one transaction
- Handle failures with recoverable UI states

Deliverables:
- POS view and ViewModel with robust transaction handling
- Deterministic pricing/totals rules (including rounding strategy)

Exit criteria:
- Successful checkout updates all tables correctly and safely.

## Phase 5 - Invoice PDF and Printing

Goal: Produce and print/save invoices from persisted data.

Scope:
- PDF template generator service
- Printable invoice layout (header, items, totals, metadata)
- Print preview and save-to-file flow
- Locale-aware date/currency formatting in generated invoice

Deliverables:
- Stable PDF output for typical and edge-case invoices
- Print integration tested on target desktop platform(s)

Exit criteria:
- User can preview, print, and save invoices reliably.

## Phase 6 - Soft-Delete, History Integrity, and Edge Cases

Goal: Ensure historical correctness and safe record lifecycle behavior.

Scope:
- Confirm non-destructive deletion policy
- Ensure old invoices remain unchanged if product/category names change later
- Guardrails for archived entities in selection workflows
- Optional restore workflow for soft-deleted records

Deliverables:
- Consistent active/inactive filtering across all screens
- Documented behavior for edge conditions

Exit criteria:
- Historical invoice views are stable and auditable.

## Phase 7 - Testing and Quality Gates

Goal: Enforce reliability and maintainability.

Scope:
- Unit tests:
  - repositories and DAOs
  - ViewModels
  - total and stock calculation utilities
- Widget tests:
  - key inventory flows
  - POS interactions
  - error and loading states
- Static checks:
  - flutter analyze
  - format and lint compliance

Deliverables:
- Passing automated test suite with meaningful coverage
- Regression tests for transactional checkout

Exit criteria:
- No high-severity failures in CI-quality checks.

## Phase 8 - UX Polish and Desktop Hardening

Goal: Finish usability and desktop readiness.

Scope:
- Responsive tuning for resized windows
- Keyboard shortcuts for high-frequency POS actions
- Accessibility checks (contrast, focus traversal, readable sizing)
- Performance tuning for large category trees and product lists

Deliverables:
- Polished desktop user experience
- Measured responsiveness on target hardware

Exit criteria:
- UX is smooth and stable under normal and stress usage.

## Phase 9 - Release Readiness

Goal: Prepare a predictable handoff and release baseline.

Scope:
- Final manual QA pass against acceptance checklist
- Verify localization completeness
- Versioning and release notes draft
- Backup/restore guidance for local database file location

Deliverables:
- Release candidate build and validation checklist

Exit criteria:
- Project accepted against agreed requirements.

## Suggested Build Order (Feature Sequence)

1. Architecture and localization foundations
2. Drift schema and repositories
3. Category/product management
4. POS checkout with stock transaction safety
5. PDF generation and printing
6. Test hardening and UX polish

## Pre-Start Questions (Need Confirmation)

1. Invoice numbering: auto-increment integer from DB, or custom format (for example INV-2026-0001)?
2. Currency and locale defaults: which currency symbol/code and decimal precision should be used?
3. Tax model: no tax, fixed percent, or per-item tax rules?
4. Discounts: should invoice-level or item-level discounts be supported in v1?
5. Stock policy: should checkout block when stock is insufficient, or allow negative stock in specific cases?
6. Soft-delete policy for categories: if a category has active products/children, should delete be blocked or cascade to inactive?
7. Restore flow: do you want restore actions for inactive categories/products in v1?
8. Localization scope for v1: English only initially with ARB-ready structure, or English + Arabic from first delivery?
9. Target desktop platforms for v1: Windows only, or also Linux/macOS?
10. Invoice PDF branding: do you need logo, address, tax ID, and footer terms in v1?

## Definition of Done (Per Feature)

A feature is done only when:
- It follows MVVM boundaries and repository abstraction
- All user-facing text is localized via ARB
- Errors are surfaced safely via structured state
- Unit/widget tests are added and pass
- Desktop resizing and keyboard usability are validated
