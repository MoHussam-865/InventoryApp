import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/app.dart';

void main() {
  testWidgets('app boots and renders the navigation rail', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: InventoryApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
  });

  testWidgets('navigation rail has exactly three destinations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: InventoryApp()));
    await tester.pumpAndSettle();

    final NavigationRail rail = tester.widget(find.byType(NavigationRail));
    expect(rail.destinations.length, 3);
  });

  testWidgets('tapping second destination switches the visible screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: InventoryApp()));
    await tester.pumpAndSettle();

    // Tap the POS destination (unselected icon of the second rail item).
    await tester.tap(find.byIcon(Icons.point_of_sale_outlined));
    await tester.pumpAndSettle();

    final NavigationRail rail = tester.widget(find.byType(NavigationRail));
    expect(rail.selectedIndex, 1);
  });
}
