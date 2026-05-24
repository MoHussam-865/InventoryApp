import 'package:flutter/material.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

import '../../features/inventory/views/inventory_screen.dart';
import '../../features/invoices/views/invoices_screen.dart';
import '../../features/pos/views/pos_screen.dart';

/// Root navigation shell for the desktop layout.
///
/// Uses a [NavigationRail] on the left and an [IndexedStack] on the right
/// so every screen keeps its state when the user switches destinations.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    InventoryScreen(),
    PosScreen(),
    InvoicesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            labelType: NavigationRailLabelType.all,
            destinations: [
              NavigationRailDestination(
                icon: const Icon(Icons.inventory_2_outlined),
                selectedIcon: const Icon(Icons.inventory_2),
                label: Text(l10n.navInventory),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.point_of_sale_outlined),
                selectedIcon: const Icon(Icons.point_of_sale),
                label: Text(l10n.navPos),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.receipt_long_outlined),
                selectedIcon: const Icon(Icons.receipt_long),
                label: Text(l10n.navInvoices),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: IndexedStack(index: _selectedIndex, children: _screens),
          ),
        ],
      ),
    );
  }
}
