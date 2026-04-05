import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:phonestore_manager/core/router/app_router.dart';
import 'package:printing/printing.dart';

import 'package:phonestore_manager/core/constants/app_constants.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';
import 'package:phonestore_manager/domain/entities/sale.dart';

@RoutePage()
class ReceiptScreen extends StatelessWidget {
  final String saleId;
  final Sale? sale;

  const ReceiptScreen({
    super.key,
    @PathParam('saleId') required this.saleId,
    this.sale,
  });

  @override
  Widget build(BuildContext context) {
    if (sale == null) {
      return const Scaffold(
        body: Center(child: Text('Receipt not available')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      body: Column(
        children: [
          _ReceiptHeader(sale: sale!),
          const Divider(height: 1),
          Expanded(
            child: Row(
              children: [
                // Left: on-screen receipt
                Expanded(
                  child: _ReceiptPreview(sale: sale!),
                ),
                Container(width: 1, color: AppColors.border),
                // Right: actions panel
                SizedBox(
                  width: 300,
                  child: _ReceiptActions(sale: sale!),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _ReceiptHeader extends StatelessWidget {
  final Sale sale;
  const _ReceiptHeader({required this.sale});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.successLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sale Complete', style: AppTextStyles.heading2),
              Text(
                'Receipt ${sale.receiptNumber}',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: () => context.router.replaceAll([const NewSaleRoute()]),
            icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
            label: const Text('New Sale'),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: () =>
                context.router.replaceAll([const DashboardRoute()]),
            icon: const Icon(Icons.dashboard_rounded, size: 18),
            label: const Text('Dashboard'),
          ),
        ],
      ),
    );
  }
}

// ─── Receipt Preview ──────────────────────────────────────────────────────────

class _ReceiptPreview extends StatelessWidget {
  final Sale sale;
  const _ReceiptPreview({required this.sale});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');
    final dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Store header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.phone_android_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        AppConstants.appName,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Official Receipt',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Receipt meta
                      _ReceiptMetaRow(
                        label: 'Receipt No.',
                        value: sale.receiptNumber,
                        isBold: true,
                      ),
                      const SizedBox(height: 8),
                      _ReceiptMetaRow(
                        label: 'Date',
                        value: dateFmt.format(sale.createdAt),
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Customer info
                      const Text('Bill To', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      _ReceiptMetaRow(label: 'Name', value: sale.customerName),
                      const SizedBox(height: 6),
                      _ReceiptMetaRow(
                          label: 'Phone', value: sale.customerPhone),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Items header
                      const Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text('Item', style: AppTextStyles.label),
                          ),
                          Expanded(
                            child: Text('Qty', style: AppTextStyles.label),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Price',
                              style: AppTextStyles.label,
                              textAlign: TextAlign.right,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Total',
                              style: AppTextStyles.label,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(),

                      // Items
                      ...sale.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.productName,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                          fontWeight: FontWeight.w500),
                                    ),
                                    Text(
                                      item.productBrand,
                                      style: AppTextStyles.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '×${item.quantity}',
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  '$currency${fmt.format(item.unitPrice)}',
                                  textAlign: TextAlign.right,
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  '$currency${fmt.format(item.subtotal)}',
                                  textAlign: TextAlign.right,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                      const Divider(),
                      const SizedBox(height: 10),

                      // Totals
                      _TotalRow(
                        label: 'Subtotal',
                        value: '$currency${fmt.format(sale.subtotal)}',
                      ),
                      if (sale.discount > 0) ...[
                        const SizedBox(height: 6),
                        _TotalRow(
                          label: 'Discount',
                          value: '-$currency${fmt.format(sale.discount)}',
                          valueColor: AppColors.error,
                        ),
                      ],
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Text(
                              'Total Paid',
                              style: AppTextStyles.heading3,
                            ),
                            const Spacer(),
                            Text(
                              '$currency${fmt.format(sale.totalAmount)}',
                              style: AppTextStyles.heading3.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (sale.notes != null && sale.notes!.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 12),
                        const Text('Notes', style: AppTextStyles.label),
                        const SizedBox(height: 6),
                        Text(sale.notes!, style: AppTextStyles.bodyMedium),
                      ],

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'Thank you for your purchase!',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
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

class _ReceiptMetaRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _ReceiptMetaRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(label, style: AppTextStyles.bodySmall),
        ),
        Expanded(
          child: Text(
            value,
            style: isBold
                ? AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700)
                : AppTextStyles.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _TotalRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppTextStyles.bodyMedium),
        const Spacer(),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

// ─── Receipt Actions Panel ────────────────────────────────────────────────────

class _ReceiptActions extends StatelessWidget {
  final Sale sale;
  const _ReceiptActions({required this.sale});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Actions', style: AppTextStyles.heading3),
          const SizedBox(height: 16),
          // Print / PDF export via `printing` package
          _ActionCard(
            icon: Icons.print_rounded,
            iconColor: AppColors.primary,
            title: 'Print Receipt',
            subtitle: 'Send to connected printer',
            onTap: () => _printReceipt(context),
          ),
          const SizedBox(height: 12),
          _ActionCard(
            icon: Icons.picture_as_pdf_rounded,
            iconColor: AppColors.error,
            title: 'Export PDF',
            subtitle: 'Save receipt as PDF file',
            onTap: () => _exportPdf(context),
          ),
          const SizedBox(height: 12),
          _ActionCard(
            icon: Icons.share_rounded,
            iconColor: AppColors.accent,
            title: 'Share Receipt',
            subtitle: 'Share via other apps',
            onTap: () => _shareReceipt(context),
          ),
          const SizedBox(height: 28),
          const Text('Sale Details', style: AppTextStyles.heading3),
          const SizedBox(height: 12),
          _DetailRow(label: 'Receipt No.', value: sale.receiptNumber),
          _DetailRow(
            label: 'Date',
            value: DateFormat('dd MMM yyyy').format(sale.createdAt),
          ),
          _DetailRow(label: 'Customer', value: sale.customerName),
          _DetailRow(label: 'Phone', value: sale.customerPhone),
          _DetailRow(
            label: 'Items',
            value: '${sale.items.length} product(s)',
          ),
          _DetailRow(
            label: 'Total',
            value:
                '${AppConstants.currencySymbol}${NumberFormat('#,##0.00').format(sale.totalAmount)}',
            isHighlighted: true,
          ),
        ],
      ),
    );
  }

  Future<void> _printReceipt(BuildContext context) async {
    final doc = await _buildPdfDocument(sale);
    await Printing.layoutPdf(
      onLayout: (_) async => doc.save(),
    );
  }

  Future<void> _exportPdf(BuildContext context) async {
    final doc = await _buildPdfDocument(sale);
    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: '${sale.receiptNumber}.pdf',
    );
  }

  Future<void> _shareReceipt(BuildContext context) async {
    final doc = await _buildPdfDocument(sale);
    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: '${sale.receiptNumber}.pdf',
    );
  }

  Future<pw.Document> _buildPdfDocument(Sale sale) async {
    final doc = pw.Document();
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');
    final dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      AppConstants.appName,
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text('Official Receipt',
                        style: const pw.TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Divider(),
              pw.SizedBox(height: 8),
              // Meta
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Receipt No:',
                      style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(sale.receiptNumber,
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Date:', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(dateFmt.format(sale.createdAt),
                      style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 8),
              // Customer
              pw.Text('Bill To:',
                  style: pw.TextStyle(
                      fontSize: 10, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text(sale.customerName,
                  style: const pw.TextStyle(fontSize: 10)),
              pw.Text(sale.customerPhone,
                  style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 8),
              // Items table header
              pw.Row(
                children: [
                  pw.Expanded(
                    flex: 4,
                    child: pw.Text('Item',
                        style: pw.TextStyle(
                            fontSize: 9, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Expanded(
                    child: pw.Text('Qty',
                        style: pw.TextStyle(
                            fontSize: 9, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text('Price',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                            fontSize: 9, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text('Total',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                            fontSize: 9, fontWeight: pw.FontWeight.bold)),
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Divider(),
              // Items
              ...sale.items.map(
                (item) => pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 4),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 4,
                        child: pw.Text(
                            '${item.productBrand} ${item.productName}',
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Expanded(
                        child: pw.Text('×${item.quantity}',
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text('$currency${fmt.format(item.unitPrice)}',
                            textAlign: pw.TextAlign.right,
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text('$currency${fmt.format(item.subtotal)}',
                            textAlign: pw.TextAlign.right,
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                    ],
                  ),
                ),
              ),
              pw.Divider(),
              pw.SizedBox(height: 6),
              // Totals
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal:', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('$currency${fmt.format(sale.subtotal)}',
                      style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              if (sale.discount > 0) ...[
                pw.SizedBox(height: 4),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Discount:',
                        style: const pw.TextStyle(fontSize: 10)),
                    pw.Text('-$currency${fmt.format(sale.discount)}',
                        style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],
              pw.SizedBox(height: 6),
              pw.Divider(),
              pw.SizedBox(height: 6),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL:',
                      style: pw.TextStyle(
                          fontSize: 13, fontWeight: pw.FontWeight.bold)),
                  pw.Text('$currency${fmt.format(sale.totalAmount)}',
                      style: pw.TextStyle(
                          fontSize: 13, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              if (sale.notes != null && sale.notes!.isNotEmpty) ...[
                pw.SizedBox(height: 12),
                pw.Text('Notes: ${sale.notes}',
                    style: pw.TextStyle(
                        fontSize: 9, fontStyle: pw.FontStyle.italic)),
              ],
              pw.SizedBox(height: 16),
              pw.Center(
                child: pw.Text(
                  'Thank you for your purchase!',
                  style: pw.TextStyle(
                      fontSize: 10, fontStyle: pw.FontStyle.italic),
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc;
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w600)),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlighted;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label, style: AppTextStyles.bodySmall),
          const Spacer(),
          Text(
            value,
            style: isHighlighted
                ? AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  )
                : AppTextStyles.bodyMedium
                    .copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
