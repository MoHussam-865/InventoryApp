import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/invoices/viewmodels/invoice_list_notifier.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

/// Left panel of the invoices screen: scrollable list of all invoices,
/// newest first.  Tapping an invoice selects it for detail view.
class InvoiceListPanel extends ConsumerWidget {
  const InvoiceListPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final invoicesAsync = ref.watch(invoiceListNotifierProvider);
    final selectedId = ref.watch(selectedInvoiceIdProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(
            l10n.navInvoices,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: invoicesAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (_, _) => Center(
              child: Text(l10n.errorDatabase),
            ),
            data: (invoices) {
              if (invoices.isEmpty) {
                return Center(child: Text(l10n.invoicesEmpty));
              }
              return ListView.separated(
                itemCount: invoices.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, index) {
                  final inv = invoices[index];
                  return _InvoiceTile(
                    invoice: inv,
                    isSelected: inv.id == selectedId,
                    onTap: () => ref
                        .read(selectedInvoiceIdProvider.notifier)
                        .state = inv.id,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

class _InvoiceTile extends StatelessWidget {
  const _InvoiceTile({
    required this.invoice,
    required this.isSelected,
    required this.onTap,
  });

  final Invoice invoice;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dateFormatter = DateFormat.yMMMd(
      Localizations.localeOf(context).languageCode,
    );

    return ListTile(
      selected: isSelected,
      selectedTileColor:
          theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
      leading: CircleAvatar(
        backgroundColor: isSelected
            ? theme.colorScheme.primary
            : theme.colorScheme.surfaceContainerHighest,
        child: Text(
          '#${invoice.id}',
          style: TextStyle(
            fontSize: 11,
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      title: Text(
        invoice.clientName ?? l10n.invoiceAnonymousClient,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(dateFormatter.format(invoice.date)),
      trailing: Text(
        '${l10n.currencySymbol}${invoice.totalAmount.toStringAsFixed(2)}',
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
      onTap: onTap,
    );
  }
}
