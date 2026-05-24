import 'package:flutter/material.dart';

import 'widgets/category_tree_panel.dart';
import 'widgets/product_list_panel.dart';

/// Main inventory management screen.
///
/// Uses a two-panel desktop layout:
///  - Left panel  (fixed 280 px): category tree navigation.
///  - Right panel (flexible):     product list filtered by the selected category.
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: 280, child: CategoryTreePanel()),
        VerticalDivider(thickness: 1, width: 1),
        Expanded(child: ProductListPanel()),
      ],
    );
  }
}
