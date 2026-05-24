import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/app.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/providers/database_providers.dart';
import 'package:inventory_app/features/inventory/viewmodels/category_list_notifier.dart';
import 'package:inventory_app/features/inventory/viewmodels/product_list_notifier.dart';
import 'package:inventory_app/features/invoices/viewmodels/invoice_list_notifier.dart';
import 'package:inventory_app/features/pos/viewmodels/pos_notifier.dart';

// ---------------------------------------------------------------------------
// Fake notifiers: return static empty data and never open a Drift stream,
// so Drift's StreamQueryStore.markAsClosed timer is never scheduled during
// ProviderContainer disposal.
// ---------------------------------------------------------------------------

class _FakeProductListNotifier extends ProductListNotifier {
  @override
  Future<List<Product>> build() async => const [];
}

class _FakeCategoryListNotifier extends CategoryListNotifier {
  @override
  Future<List<Category>> build() async => const [];
}

class _FakeInvoiceListNotifier extends InvoiceListNotifier {
  @override
  Future<List<Invoice>> build() async => const [];
}

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    final db = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          // Override every Drift-stream-backed provider so no live QueryStream
          // is opened during the test, preventing the !timersPending assertion.
          productListNotifierProvider.overrideWith(
            () => _FakeProductListNotifier(),
          ),
          categoryListNotifierProvider.overrideWith(
            () => _FakeCategoryListNotifier(),
          ),
          posProductsProvider.overrideWith((ref) => Stream.value([])),
          invoiceListNotifierProvider.overrideWith(
            () => _FakeInvoiceListNotifier(),
          ),
        ],
        child: const InventoryApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('app boots and renders the navigation rail', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    expect(find.byType(NavigationRail), findsOneWidget);
  });

  testWidgets('navigation rail has exactly three destinations', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    final NavigationRail rail = tester.widget(find.byType(NavigationRail));
    expect(rail.destinations.length, 3);
  });

  testWidgets('tapping second destination switches the visible screen', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    // Tap the POS destination (unselected icon of the second rail item).
    await tester.tap(find.byIcon(Icons.point_of_sale_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final NavigationRail rail = tester.widget(find.byType(NavigationRail));
    expect(rail.selectedIndex, 1);
  });
}

