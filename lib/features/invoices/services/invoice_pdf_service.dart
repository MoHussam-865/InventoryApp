import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:inventory_app/data/database/app_database.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Service that builds a PDF document for a completed invoice.
///
/// Follows the v1 branding spec (decisions.md §10):
/// header with app name, date, client name; no logo or tax fields.
///
/// Call [generatePdf] to obtain raw PDF bytes, then pass them to the
/// `printing` package for preview / printing / saving.
class InvoicePdfService {
  /// Builds a PDF for [invoice] with its [items] and returns the raw bytes.
  ///
  /// [appName]   — shown as the company / app name in the header.
  /// [locale]    — ISO language code used for date and number formatting.
  /// [currencySymbol] — currency prefix (from [AppLocalizations.currencySymbol]).
  Future<Uint8List> generatePdf({
    required Invoice invoice,
    required List<InvoiceItem> items,
    String appName = 'Inventory & Invoice Manager',
    String locale = 'en',
    String currencySymbol = '\$',
    String anonymousClientLabel = 'Walk-in Customer',
  }) async {
    final doc = pw.Document();

    final dateFormatter = DateFormat.yMMMd(locale);
    final priceFormat =
        NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: 2);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context ctx) => [
          _buildHeader(
            invoice: invoice,
            appName: appName,
            dateFormatter: dateFormatter,
            anonymousClientLabel: anonymousClientLabel,
          ),
          pw.SizedBox(height: 20),
          _buildItemsTable(items: items, priceFormat: priceFormat,
              currencySymbol: currencySymbol),
          pw.SizedBox(height: 16),
          _buildTotalRow(
            total: invoice.totalAmount,
            priceFormat: priceFormat,
            currencySymbol: currencySymbol,
          ),
        ],
      ),
    );

    return doc.save();
  }

  // ── Section builders ────────────────────────────────────────────────────────

  pw.Widget _buildHeader({
    required Invoice invoice,
    required String appName,
    required DateFormat dateFormatter,
    required String anonymousClientLabel,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              appName,
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              'Invoice #${invoice.id}',
              style: const pw.TextStyle(fontSize: 14),
            ),
          ],
        ),
        pw.Divider(color: PdfColors.grey400),
        pw.SizedBox(height: 4),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Client: ${invoice.clientName ?? anonymousClientLabel}',
              style: const pw.TextStyle(fontSize: 11),
            ),
            pw.Text(
              'Date: ${dateFormatter.format(invoice.date)}',
              style: const pw.TextStyle(fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildItemsTable({
    required List<InvoiceItem> items,
    required NumberFormat priceFormat,
    required String currencySymbol,
  }) {
    final headerStyle =
        pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10);
    final cellStyle = pw.TextStyle(fontSize: 10);

    pw.Widget cell(String text, {pw.TextStyle? style, pw.Alignment? align}) =>
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          child: pw.Align(
            alignment: align ?? pw.Alignment.centerLeft,
            child: pw.Text(text, style: style ?? cellStyle),
          ),
        );

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(4), // product name
        1: pw.FixedColumnWidth(45), // qty
        2: pw.FixedColumnWidth(75), // unit price
        3: pw.FixedColumnWidth(75), // subtotal
      },
      children: [
        // Header row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            cell('Product', style: headerStyle),
            cell('Qty', style: headerStyle, align: pw.Alignment.center),
            cell('Unit Price', style: headerStyle, align: pw.Alignment.centerRight),
            cell('Subtotal', style: headerStyle, align: pw.Alignment.centerRight),
          ],
        ),
        // Data rows
        ...items.map(
          (item) => pw.TableRow(
            children: [
              cell(item.productName),
              cell('${item.quantity}', align: pw.Alignment.center),
              cell(
                '$currencySymbol${priceFormat.format(item.unitPrice)}',
                align: pw.Alignment.centerRight,
              ),
              cell(
                '$currencySymbol${priceFormat.format(item.subTotal)}',
                align: pw.Alignment.centerRight,
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _buildTotalRow({
    required double total,
    required NumberFormat priceFormat,
    required String currencySymbol,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Text(
          'Total:  ',
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: 13,
          ),
        ),
        pw.Text(
          '$currencySymbol${priceFormat.format(total)}',
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

/// Riverpod provider for [InvoicePdfService].
final invoicePdfServiceProvider = Provider<InvoicePdfService>(
  (_) => InvoicePdfService(),
);
