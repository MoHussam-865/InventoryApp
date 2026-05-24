import 'package:flutter/material.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        AppLocalizations.of(context)!.navInventory,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}
