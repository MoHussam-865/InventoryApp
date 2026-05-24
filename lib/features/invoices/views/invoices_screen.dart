import 'package:flutter/material.dart';
import 'package:inventory_app/features/invoices/views/widgets/invoice_detail_panel.dart';
import 'package:inventory_app/features/invoices/views/widgets/invoice_list_panel.dart';

/// Invoices screen: left panel lists all invoices, right panel shows the
/// selected invoice's details along with print / save-as-PDF actions.
class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        // List panel — 35 % width
        Expanded(flex: 2, child: InvoiceListPanel()),
        VerticalDivider(width: 1),
        // Detail panel — 65 % width
        Expanded(flex: 3, child: InvoiceDetailPanel()),
      ],
    );
  }
}
