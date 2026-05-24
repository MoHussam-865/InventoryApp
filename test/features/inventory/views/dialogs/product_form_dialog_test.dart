import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/inventory/viewmodels/category_list_notifier.dart';
import 'package:inventory_app/features/inventory/viewmodels/product_list_notifier.dart';
import 'package:inventory_app/features/inventory/views/dialogs/product_form_dialog.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

class _FakeCategoryListNotifier extends CategoryListNotifier {
  @override
  Future<List<Category>> build() async => const [
    Category(id: 7, name: 'Electronics', parentId: null, isActive: true),
  ];
}

class _FakeProductListNotifier extends ProductListNotifier {
  String? createdName;
  double? createdPrice;
  int? createdStock;
  int? createdCategoryId;

  @override
  Future<List<Product>> build() async => const [];

  @override
  Future<void> create({
    required String name,
    required double price,
    required int stockQuantity,
    int? categoryId,
  }) async {
    createdName = name;
    createdPrice = price;
    createdStock = stockQuantity;
    createdCategoryId = categoryId;
  }
}

Future<void> _pumpDialog(
  WidgetTester tester,
  _FakeCategoryListNotifier fakeCategoryNotifier,
  _FakeProductListNotifier fakeProductNotifier,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoryListNotifierProvider.overrideWith(() => fakeCategoryNotifier),
        productListNotifierProvider.overrideWith(() => fakeProductNotifier),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => ProductFormDialog.create(categoryId: 7),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows required validation when submitting empty form', (
    tester,
  ) async {
    final fakeCategoryNotifier = _FakeCategoryListNotifier();
    final fakeProductNotifier = _FakeProductListNotifier();

    await _pumpDialog(tester, fakeCategoryNotifier, fakeProductNotifier);

    await tester.tap(find.text('Create'));
    await tester.pump();

    expect(find.text('This field is required.'), findsWidgets);
  });

  testWidgets('submits valid product fields', (tester) async {
    final fakeCategoryNotifier = _FakeCategoryListNotifier();
    final fakeProductNotifier = _FakeProductListNotifier();

    await _pumpDialog(tester, fakeCategoryNotifier, fakeProductNotifier);

    await tester.enterText(find.byType(TextFormField).at(0), 'Mouse');
    await tester.enterText(find.byType(TextFormField).at(1), '29.99');
    await tester.enterText(find.byType(TextFormField).at(2), '5');

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(fakeProductNotifier.createdName, 'Mouse');
    expect(fakeProductNotifier.createdPrice, 29.99);
    expect(fakeProductNotifier.createdStock, 5);
    expect(fakeProductNotifier.createdCategoryId, 7);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
