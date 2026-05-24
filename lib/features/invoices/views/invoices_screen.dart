import 'package:flutter/material.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        AppLocalizations.of(context)!.navInvoices,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}
