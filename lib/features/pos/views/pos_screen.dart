import 'package:flutter/material.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        AppLocalizations.of(context)!.navPos,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}
