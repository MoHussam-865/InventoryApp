import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/app.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/data/providers/database_providers.dart';

void main() {
  // Pump helper: uses an in-memory SQLite database so Drift's change-detection
  // uses synchronous hooks rather than Timer.periodic polling.  Without this
  // override, pumpAndSettle never settles (file-based SQLite keeps rescheduling
  // timers) and pump(Duration) leaves pending timers, failing the assertion.
  Future<void> pumpApp(WidgetTester tester) async {
    final db = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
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
