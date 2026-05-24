import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/features/pos/viewmodels/cart_item.dart';
import 'package:inventory_app/features/pos/viewmodels/pos_notifier.dart';
import 'package:inventory_app/features/pos/views/widgets/cart_panel.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

class _FakePosNotifier extends PosNotifier {
  _FakePosNotifier(this._seedState);

  final PosState _seedState;
  int checkoutCalls = 0;
  int? removedProductId;

  @override
  PosState build() => _seedState;

  @override
  Future<void> checkout({String? clientName}) async {
    checkoutCalls++;
    state = state.copyWith(isCheckingOut: true);
  }

  @override
  void removeFromCart(int productId) {
    removedProductId = productId;
    state = state.copyWith(
      cartItems: state.cartItems
          .where((item) => item.productId != productId)
          .toList(),
    );
  }
}

Future<void> _pumpCartPanel(
  WidgetTester tester,
  _FakePosNotifier fakePosNotifier,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [posNotifierProvider.overrideWith(() => fakePosNotifier)],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: CartPanel()),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows empty-state text when cart is empty', (tester) async {
    final fakePosNotifier = _FakePosNotifier(const PosState());

    await _pumpCartPanel(tester, fakePosNotifier);

    expect(find.text('Cart is empty. Add products to begin.'), findsOneWidget);
  });

  testWidgets('renders cart item and removes it on close icon tap', (
    tester,
  ) async {
    final fakePosNotifier = _FakePosNotifier(
      const PosState(
        cartItems: [
          CartItem(
            productId: 1,
            productName: 'Keyboard',
            unitPrice: 25.0,
            quantity: 2,
            availableStock: 10,
          ),
        ],
      ),
    );

    await _pumpCartPanel(tester, fakePosNotifier);

    expect(find.text('Keyboard'), findsOneWidget);
    expect(find.text('\$50.00'), findsWidgets);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(fakePosNotifier.removedProductId, 1);
  });

  testWidgets('tapping checkout triggers notifier checkout', (tester) async {
    final fakePosNotifier = _FakePosNotifier(
      const PosState(
        cartItems: [
          CartItem(
            productId: 1,
            productName: 'Mouse',
            unitPrice: 10.0,
            quantity: 1,
            availableStock: 4,
          ),
        ],
      ),
    );

    await _pumpCartPanel(tester, fakePosNotifier);

    await tester.tap(find.text('Checkout'));
    await tester.pump();

    expect(fakePosNotifier.checkoutCalls, 1);
  });

  testWidgets('shows loading indicator while checkout is in progress', (
    tester,
  ) async {
    final fakePosNotifier = _FakePosNotifier(
      const PosState(
        cartItems: [
          CartItem(
            productId: 1,
            productName: 'Mouse',
            unitPrice: 10.0,
            quantity: 1,
            availableStock: 4,
          ),
        ],
        isCheckingOut: true,
      ),
    );

    await _pumpCartPanel(tester, fakePosNotifier);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
