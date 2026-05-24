import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/inventory/viewmodels/category_list_notifier.dart';
import 'package:inventory_app/features/inventory/views/dialogs/category_form_dialog.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

class _FakeCategoryListNotifier extends CategoryListNotifier {
  String? createdName;
  int? createdParentId;

  @override
  Future<List<Category>> build() async => const [];

  @override
  Future<void> create({required String name, int? parentId}) async {
    createdName = name;
    createdParentId = parentId;
  }
}

Future<void> _pumpDialog(
  WidgetTester tester,
  _FakeCategoryListNotifier fakeNotifier,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoryListNotifierProvider.overrideWith(() => fakeNotifier),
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
                    builder: (_) => CategoryFormDialog.create(parentId: 42),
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
  testWidgets('shows required validation on empty submit', (tester) async {
    final fakeNotifier = _FakeCategoryListNotifier();
    await _pumpDialog(tester, fakeNotifier);

    await tester.tap(find.text('Create'));
    await tester.pump();

    expect(find.text('This field is required.'), findsOneWidget);
  });

  testWidgets('submits valid category and closes dialog', (tester) async {
    final fakeNotifier = _FakeCategoryListNotifier();
    await _pumpDialog(tester, fakeNotifier);

    await tester.enterText(find.byType(TextFormField), 'Electronics');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(fakeNotifier.createdName, 'Electronics');
    expect(fakeNotifier.createdParentId, 42);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
