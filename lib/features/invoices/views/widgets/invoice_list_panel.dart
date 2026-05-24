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
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: invoicesAsync.when(
              loading: () => const Center(
                key: ValueKey('invoices-loading'),
                child: CircularProgressIndicator.adaptive(),
              ),
              error: (_, _) => Center(
                key: const ValueKey('invoices-error'),
                child: Text(l10n.errorDatabase),
              ),
              data: (invoices) {
                if (invoices.isEmpty) {
                  return Center(
                    key: const ValueKey('invoices-empty'),
                    child: Text(l10n.invoicesEmpty),
                  );
                }
                return Scrollbar(
                  thumbVisibility: true,
                  child: ListView.separated(
                    key: ValueKey(
                      'invoices-list-${invoices.length}-$selectedId',
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: invoices.length,
                    separatorBuilder: (_, index) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final inv = invoices[index];
                      return _InvoiceRow(
                        invoice: inv,
                        isSelected: inv.id == selectedId,
                        onTap: () =>
                            ref.read(selectedInvoiceIdProvider.notifier).state =
                                inv.id,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

class _InvoiceRow extends StatefulWidget {
  const _InvoiceRow({
    required this.invoice,
    required this.isSelected,
    required this.onTap,
  });

  final Invoice invoice;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_InvoiceRow> createState() => _InvoiceRowState();
}

class _InvoiceRowState extends State<_InvoiceRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dateFormatter = DateFormat.yMMMd(
      Localizations.localeOf(context).languageCode,
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        color: widget.isSelected
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.42)
            : _isHovered
            ? theme.colorScheme.onSurface.withValues(alpha: 0.03)
            : Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.invoice.clientName ??
                            l10n.invoiceAnonymousClient,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${l10n.invoiceNumberLabel} #${widget.invoice.id} · ${dateFormatter.format(widget.invoice.date)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '${l10n.currencySymbol}${widget.invoice.totalAmount.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
