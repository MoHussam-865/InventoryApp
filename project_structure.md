# Project Structure

Updated: 2026-05-24

## Tree

```text
lib/
  app.dart
  main.dart
  core/
    error/
      app_exception.dart
      app_exception_localization.dart
    routing/
      app_shell.dart
    theme/
      app_theme.dart
  data/
    database/
      app_database.dart
      app_database.g.dart
      daos/
        categories_dao.dart
        categories_dao.g.dart
        invoices_dao.dart
        invoices_dao.g.dart
        products_dao.dart
        products_dao.g.dart
      tables/
        categories_table.dart
        invoice_items_table.dart
        invoices_table.dart
        products_table.dart
    providers/
      database_providers.dart
    repositories/
      category_repository_impl.dart
      i_category_repository.dart
      i_invoice_repository.dart
      i_product_repository.dart
      invoice_repository_impl.dart
      new_invoice_item.dart
      product_repository_impl.dart
  features/
    inventory/
      viewmodels/
        category_list_notifier.dart
        product_list_notifier.dart
      views/
        inventory_screen.dart
        dialogs/
          category_form_dialog.dart
          product_form_dialog.dart
        widgets/
          category_tree_panel.dart
          product_list_panel.dart
    invoices/
      services/
        invoice_pdf_service.dart
      viewmodels/
        invoice_list_notifier.dart
      views/
        invoices_screen.dart
        widgets/
          invoice_detail_panel.dart
          invoice_list_panel.dart
    pos/
      viewmodels/
        cart_item.dart
        pos_notifier.dart
      views/
        pos_screen.dart
        widgets/
          cart_panel.dart
          product_search_panel.dart
  l10n/
    app_ar.arb
    app_en.arb
    app_localizations.dart
    app_localizations_ar.dart
    app_localizations_en.dart

test/
  widget_test.dart
  core/
    theme/
      app_theme_test.dart
  data/
    repositories/
      category_repository_test.dart
      invoice_repository_test.dart
      product_repository_test.dart
  features/
    inventory/
      viewmodels/
        category_list_notifier_test.dart
        product_list_notifier_test.dart
      views/
        dialogs/
          category_form_dialog_test.dart
          product_form_dialog_test.dart
    invoices/
      services/
        invoice_pdf_service_test.dart
      viewmodels/
        invoice_list_notifier_test.dart
      views/
        invoice_detail_panel_test.dart
    pos/
      viewmodels/
        pos_notifier_test.dart
      views/
        cart_panel_test.dart
```

## File Responsibilities

- `lib/main.dart`: Launches Flutter app inside Riverpod `ProviderScope`.
- `lib/app.dart`: Configures `MaterialApp` theme, localization delegates, and root shell.

- `lib/core/error/app_exception.dart`: Defines typed application exceptions with stable error codes.
- `lib/core/error/app_exception_localization.dart`: Maps exception codes to localized UI strings.
- `lib/core/routing/app_shell.dart`: Hosts desktop navigation rail and per-feature screen switching.
- `lib/core/theme/app_theme.dart`: Centralizes theme tokens, typography, input style, and scrollbar styling.

- `lib/data/database/app_database.dart`: Declares Drift database, migrations, and SQLite connection setup.
- `lib/data/database/app_database.g.dart`: Generated Drift database wiring and table metadata.

- `lib/data/database/daos/categories_dao.dart`: Encapsulates category queries and persistence operations.
- `lib/data/database/daos/categories_dao.g.dart`: Generated mixin for category DAO table access.
- `lib/data/database/daos/invoices_dao.dart`: Encapsulates invoice and invoice-item read/write queries.
- `lib/data/database/daos/invoices_dao.g.dart`: Generated mixin for invoice DAO table access.
- `lib/data/database/daos/products_dao.dart`: Encapsulates product query/search/stock mutation operations.
- `lib/data/database/daos/products_dao.g.dart`: Generated mixin for product DAO table access.

- `lib/data/database/tables/categories_table.dart`: Drift schema for self-referencing category hierarchy.
- `lib/data/database/tables/invoice_items_table.dart`: Drift schema for invoice line-item snapshots.
- `lib/data/database/tables/invoices_table.dart`: Drift schema for invoice header records.
- `lib/data/database/tables/products_table.dart`: Drift schema for products and stock state.

- `lib/data/providers/database_providers.dart`: Riverpod providers for database, DAOs, and repositories.

- `lib/data/repositories/i_category_repository.dart`: Category repository abstraction for viewmodels.
- `lib/data/repositories/i_product_repository.dart`: Product repository abstraction for viewmodels.
- `lib/data/repositories/i_invoice_repository.dart`: Invoice/checkout repository abstraction.
- `lib/data/repositories/new_invoice_item.dart`: Immutable DTO used to submit checkout line items.
- `lib/data/repositories/category_repository_impl.dart`: Category repository implementation with archive guards.
- `lib/data/repositories/product_repository_impl.dart`: Product repository implementation with field validation.
- `lib/data/repositories/invoice_repository_impl.dart`: Transactional checkout implementation and invoice persistence.

- `lib/features/inventory/viewmodels/category_list_notifier.dart`: Reactive category tree state and mutations.
- `lib/features/inventory/viewmodels/product_list_notifier.dart`: Reactive product list state and mutations.
- `lib/features/inventory/views/inventory_screen.dart`: Two-panel inventory desktop layout container.
- `lib/features/inventory/views/dialogs/category_form_dialog.dart`: Category create/rename dialog UI and submit flow.
- `lib/features/inventory/views/dialogs/product_form_dialog.dart`: Product create/edit dialog UI and validation flow.
- `lib/features/inventory/views/widgets/category_tree_panel.dart`: Category hierarchy panel with archive/restore actions.
- `lib/features/inventory/views/widgets/product_list_panel.dart`: Product list panel with row actions and archive states.

- `lib/features/invoices/services/invoice_pdf_service.dart`: Builds printable/shareable PDF invoice bytes.
- `lib/features/invoices/viewmodels/invoice_list_notifier.dart`: Streams invoice list and selected invoice items.
- `lib/features/invoices/views/invoices_screen.dart`: Two-panel invoices layout container.
- `lib/features/invoices/views/widgets/invoice_list_panel.dart`: Invoice summary list with selection behavior.
- `lib/features/invoices/views/widgets/invoice_detail_panel.dart`: Invoice details, item table, and print/save actions.

- `lib/features/pos/viewmodels/cart_item.dart`: Immutable cart line model with computed subtotal.
- `lib/features/pos/viewmodels/pos_notifier.dart`: POS cart state machine and checkout orchestration.
- `lib/features/pos/views/pos_screen.dart`: Split layout for product search and cart panels.
- `lib/features/pos/views/widgets/product_search_panel.dart`: Searchable POS product list with add-to-cart interaction.
- `lib/features/pos/views/widgets/cart_panel.dart`: Cart editor, totals, checkout trigger, and status banners.

- `lib/l10n/app_en.arb`: English source localization strings.
- `lib/l10n/app_ar.arb`: Arabic source localization strings.
- `lib/l10n/app_localizations.dart`: Generated localization API and delegates.
- `lib/l10n/app_localizations_en.dart`: Generated English localization implementation.
- `lib/l10n/app_localizations_ar.dart`: Generated Arabic localization implementation.

- `test/widget_test.dart`: App bootstrap/navigation smoke tests with provider overrides.
- `test/core/theme/app_theme_test.dart`: Theme-level unit tests for core theme invariants.
- `test/data/repositories/category_repository_test.dart`: Category repository CRUD/archive rule tests.
- `test/data/repositories/product_repository_test.dart`: Product repository validation and lifecycle tests.
- `test/data/repositories/invoice_repository_test.dart`: Checkout transaction and invoice integrity tests.
- `test/features/inventory/viewmodels/category_list_notifier_test.dart`: Category viewmodel behavior tests.
- `test/features/inventory/viewmodels/product_list_notifier_test.dart`: Product viewmodel behavior tests.
- `test/features/inventory/views/dialogs/category_form_dialog_test.dart`: Category dialog widget interaction tests.
- `test/features/inventory/views/dialogs/product_form_dialog_test.dart`: Product dialog widget interaction tests.
- `test/features/invoices/services/invoice_pdf_service_test.dart`: Invoice PDF service generation path tests.
- `test/features/invoices/viewmodels/invoice_list_notifier_test.dart`: Invoice list/selection provider tests.
- `test/features/invoices/views/invoice_detail_panel_test.dart`: Invoice detail widget rendering/action visibility tests.
- `test/features/pos/viewmodels/pos_notifier_test.dart`: POS viewmodel cart and checkout logic tests.
- `test/features/pos/views/cart_panel_test.dart`: POS cart panel widget behavior tests.
