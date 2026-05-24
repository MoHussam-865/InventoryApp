import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:inventory_app/features/invoices/services/invoice_pdf_service.dart';
import 'package:inventory_app/features/invoices/viewmodels/invoice_list_notifier.dart';
import 'package:inventory_app/l10n/app_localizations.dart';

/// Right panel of the invoices screen.
///
/// Shows full invoice details (header, items table, total) for the currently
/// selected invoice, along with Print/Preview and Save-as-PDF actions.
class InvoiceDetailPanel extends ConsumerWidget {
  const InvoiceDetailPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final selectedId = ref.watch(selectedInvoiceIdProvider);

    if (selectedId == null) {
      return Center(
        child: Text(
          l10n.invoiceNoSelection,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      );
    }

    // Look up the invoice object from the already-loaded list.
    final invoicesAsync = ref.watch(invoiceListNotifierProvider);
    final invoice = invoicesAsync.valueOrNull
        ?.where((inv) => inv.id == selectedId)
        .firstOrNull;

    if (invoice == null) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    final itemsAsync = ref.watch(selectedInvoiceItemsProvider);

    return itemsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator.adaptive()),
      error: (_, _) => Center(child: Text(l10n.errorDatabase)),
      data: (items) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: _DetailContent(
          key: ValueKey('invoice-detail-${invoice.id}-${items.length}'),
          invoice: invoice,
          items: items,
        ),
      ),
    );
  }
}

// ── Detail content ────────────────────────────────────────────────────────────

class _DetailContent extends ConsumerWidget {
  const _DetailContent({super.key, required this.invoice, required this.items});

  final Invoice invoice;
  final List<InvoiceItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final dateFormatter = DateFormat.yMMMd(locale);
    final priceFormat = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 2,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${l10n.invoiceNumberLabel} #${invoice.id}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // Action buttons
                  Row(
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.print_outlined, size: 18),
                        label: Text(l10n.invoicePrint),
                        onPressed: () =>
                            _printOrPreview(context, ref, locale, l10n),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        icon: const Icon(Icons.save_alt, size: 18),
                        label: Text(l10n.invoiceSavePdf),
                        onPressed: () => _savePdf(context, ref, locale, l10n),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                children: [
                  Text(
                    '${l10n.invoiceClientLabel}: ${invoice.clientName ?? l10n.invoiceAnonymousClient}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    '${l10n.invoiceDateLabel}: ${dateFormatter.format(invoice.date)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    l10n.invoiceItemCount(items.length),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // ── Items table ─────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            l10n.invoiceItemsTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Scrollbar(
            thumbVisibility: true,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(4),
                  1: FixedColumnWidth(60),
                  2: FixedColumnWidth(100),
                  3: FixedColumnWidth(100),
                },
                children: [
                  // Header
                  TableRow(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                    children: [
                      _th(l10n.invoiceProductLabel, theme),
                      _th(l10n.invoiceQuantityLabel, theme),
                      _th(l10n.invoiceUnitPriceLabel, theme),
                      _th(l10n.invoiceSubtotalLabel, theme),
                    ],
                  ),
                  // Data rows
                  ...items.map(
                    (item) => TableRow(
                      children: [
                        _td(item.productName, theme),
                        _td('${item.quantity}', theme),
                        _td(
                          '${l10n.currencySymbol}${priceFormat.format(item.unitPrice)}',
                          theme,
                        ),
                        _td(
                          '${l10n.currencySymbol}${priceFormat.format(item.subTotal)}',
                          theme,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Total row ───────────────────────────────────────────────────────
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '${l10n.invoiceTotalLabel}:  ',
                style: theme.textTheme.titleMedium,
              ),
              Text(
                '${l10n.currencySymbol}${priceFormat.format(invoice.totalAmount)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Table cell helpers ────────────────────────────────────────────────────

  Widget _th(String text, ThemeData theme) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    child: Text(
      text,
      style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
    ),
  );

  Widget _td(String text, ThemeData theme) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    child: Text(text, style: theme.textTheme.bodySmall),
  );

  // ── PDF actions ───────────────────────────────────────────────────────────

  Future<void> _printOrPreview(
    BuildContext context,
    WidgetRef ref,
    String locale,
    AppLocalizations l10n,
  ) async {
    final pdfService = ref.read(invoicePdfServiceProvider);
    await Printing.layoutPdf(
      onLayout: (_) => pdfService.generatePdf(
        invoice: invoice,
        items: items,
        appName: l10n.appTitle,
        locale: locale,
        currencySymbol: l10n.currencySymbol,
        anonymousClientLabel: l10n.invoiceAnonymousClient,
        invoiceNumberLabel: l10n.invoiceNumberLabel,
        clientLabel: l10n.invoiceClientLabel,
        dateLabel: l10n.invoiceDateLabel,
        productLabel: l10n.invoiceProductLabel,
        quantityLabel: l10n.invoiceQuantityLabel,
        unitPriceLabel: l10n.invoiceUnitPriceLabel,
        subtotalLabel: l10n.invoiceSubtotalLabel,
        totalLabel: l10n.invoiceTotalLabel,
      ),
    );
  }

  Future<void> _savePdf(
    BuildContext context,
    WidgetRef ref,
    String locale,
    AppLocalizations l10n,
  ) async {
    final pdfService = ref.read(invoicePdfServiceProvider);
    final bytes = await pdfService.generatePdf(
      invoice: invoice,
      items: items,
      appName: l10n.appTitle,
      locale: locale,
      currencySymbol: l10n.currencySymbol,
      anonymousClientLabel: l10n.invoiceAnonymousClient,
      invoiceNumberLabel: l10n.invoiceNumberLabel,
      clientLabel: l10n.invoiceClientLabel,
      dateLabel: l10n.invoiceDateLabel,
      productLabel: l10n.invoiceProductLabel,
      quantityLabel: l10n.invoiceQuantityLabel,
      unitPriceLabel: l10n.invoiceUnitPriceLabel,
      subtotalLabel: l10n.invoiceSubtotalLabel,
      totalLabel: l10n.invoiceTotalLabel,
    );
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'invoice_${invoice.id}.pdf',
    );
  }
}
