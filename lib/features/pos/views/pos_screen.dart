import 'package:flutter/material.dart';
import 'package:inventory_app/features/pos/views/widgets/cart_panel.dart';
import 'package:inventory_app/features/pos/views/widgets/product_search_panel.dart';

/// Full POS screen: left panel shows the searchable product list, right panel
/// shows the cart, client name field, totals, and checkout button.
class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        // Products panel — 60 % width
        Expanded(flex: 3, child: ProductSearchPanel()),
        VerticalDivider(width: 1),
        // Cart panel — 40 % width
        Expanded(flex: 2, child: CartPanel()),
      ],
    );
  }
}
