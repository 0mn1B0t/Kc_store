import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phonestore_manager/core/router/app_router.dart';

import 'package:phonestore_manager/core/constants/app_constants.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';
import 'package:phonestore_manager/domain/entities/sale.dart';
import 'package:phonestore_manager/presentation/widgets/app_card.dart';

@RoutePage()
class SaleDetailScreen extends StatelessWidget {
  final String saleId;
  final Sale? sale;

  const SaleDetailScreen({
    super.key,
    @PathParam('saleId') required this.saleId,
    this.sale,
  });

  @override
  Widget build(BuildContext context) {
    if (sale == null) {
      return const Scaffold(
        body: Center(child: Text('Sale not found')),
      );
    }

    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');
    final dateFmt = DateFormat('EEEE, dd MMMM yyyy – hh:mm a');

    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      body: Column(
        children: [
          // Header
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.router.pop(),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Sale Detail', style: AppTextStyles.heading2),
                    Text(sale!.receiptNumber, style: AppTextStyles.bodySmall),
                  ],
                ),
                const Spacer(),
                // Re-view receipt (navigate to receipt screen)
                ElevatedButton.icon(
                  onPressed: () => context.router.push(
                    ReceiptRoute(saleId: sale!.id, sale: sale),
                  ),
                  icon: const Icon(Icons.receipt_long_rounded, size: 18),
                  label: const Text('Print / Export'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: items breakdown
                      Expanded(
                        flex: 3,
                        child: Column(
                          children: [
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Items Purchased',
                                      style: AppTextStyles.heading3),
                                  const SizedBox(height: 16),
                                  // Items header
                                  const Row(
                                    children: [
                                      Expanded(
                                          flex: 4,
                                          child: _ColHeader('Product')),
                                      Expanded(child: _ColHeader('Qty')),
                                      Expanded(
                                          flex: 2,
                                          child: _ColHeader('Unit Price',
                                              align: TextAlign.right)),
                                      Expanded(
                                          flex: 2,
                                          child: _ColHeader('Subtotal',
                                              align: TextAlign.right)),
                                    ],
                                  ),
                                  const Divider(height: 16),
                                  ...sale!.items.map((item) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 4,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.productName,
                                                  style: AppTextStyles
                                                      .bodyMedium
                                                      .copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Text(item.productBrand,
                                                    style: AppTextStyles
                                                        .bodySmall),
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
                                              style: AppTextStyles.bodyMedium
                                                  .copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                  const Divider(height: 24),
                                  // Totals
                                  _TotalLine(
                                    label: 'Subtotal',
                                    value:
                                        '$currency${fmt.format(sale!.subtotal)}',
                                  ),
                                  if (sale!.discount > 0) ...[
                                    const SizedBox(height: 8),
                                    _TotalLine(
                                      label: 'Discount',
                                      value:
                                          '-$currency${fmt.format(sale!.discount)}',
                                      valueColor: AppColors.error,
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      color:
                                          AppColors.primary.withValues(alpha: 0.06),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Text('Total Paid',
                                            style: AppTextStyles.heading3),
                                        const Spacer(),
                                        Text(
                                          '$currency${fmt.format(sale!.totalAmount)}',
                                          style:
                                              AppTextStyles.heading3.copyWith(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (sale!.notes != null &&
                                sale!.notes!.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              AppCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Notes',
                                        style: AppTextStyles.heading3),
                                    const SizedBox(height: 8),
                                    Text(sale!.notes!,
                                        style: AppTextStyles.bodyMedium),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      // Right: sale & customer info
                      SizedBox(
                        width: 280,
                        child: Column(
                          children: [
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Sale Information',
                                      style: AppTextStyles.heading3),
                                  const SizedBox(height: 14),
                                  _InfoRow(
                                      label: 'Receipt No.',
                                      value: sale!.receiptNumber),
                                  _InfoRow(
                                      label: 'Date',
                                      value: dateFmt.format(sale!.createdAt)),
                                  const _InfoRow(
                                    label: 'Status',
                                    widget: StatusBadge(
                                      label: 'Completed',
                                      type: BadgeType.success,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Customer',
                                      style: AppTextStyles.heading3),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: AppColors.infoLight,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Center(
                                          child: Text(
                                            sale!.customerName
                                                .substring(0, 1)
                                                .toUpperCase(),
                                            style: const TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.info,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              sale!.customerName,
                                              style: AppTextStyles.bodyMedium
                                                  .copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              sale!.customerPhone,
                                              style: AppTextStyles.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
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
          ),
        ],
      ),
    );
  }
}

class _ColHeader extends StatelessWidget {
  final String label;
  final TextAlign align;
  const _ColHeader(this.label, {this.align = TextAlign.left});

  @override
  Widget build(BuildContext context) => Text(
        label.toUpperCase(),
        textAlign: align,
        style: AppTextStyles.label,
      );
}

class _TotalLine extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _TotalLine({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) => Row(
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? widget;
  const _InfoRow({required this.label, this.value, this.widget});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 90,
              child: Text(label, style: AppTextStyles.bodySmall),
            ),
            Expanded(
              child: widget ??
                  Text(
                    value ?? '—',
                    style: AppTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w500),
                  ),
            ),
          ],
        ),
      );
}
