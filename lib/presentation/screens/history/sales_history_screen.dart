import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:phonestore_manager/core/di/injection.dart';
import 'package:phonestore_manager/core/router/app_router.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';
import 'package:phonestore_manager/domain/entities/sale.dart';
import 'package:phonestore_manager/domain/usecases/sale_usecases.dart';
import 'package:phonestore_manager/presentation/cubit/sales_history_cubit.dart';
import 'package:phonestore_manager/presentation/cubit/sales_history_state.dart';
import 'package:phonestore_manager/presentation/widgets/app_card.dart';
import 'package:phonestore_manager/presentation/widgets/empty_state.dart';
import 'package:phonestore_manager/core/constants/app_constants.dart';


@RoutePage()
class SalesHistoryScreen extends StatelessWidget {
  const SalesHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SalesHistoryCubit(
        getAllSales: getIt<GetAllSalesUseCase>(),
      )..loadSales(),
      child: const _SalesHistoryView(),
    );
  }
}

class _SalesHistoryView extends StatelessWidget {
  const _SalesHistoryView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalesHistoryCubit, SalesHistoryState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.surfaceVariant,
          body: Column(
            children: [
              _HistoryHeader(state: state),
              const Divider(height: 1),
              _SearchAndFilterBar(state: state),
              const Divider(height: 1),
              // Summary strip
              if (!state.isLoading && state.filteredSales.isNotEmpty)
                _SummaryStrip(state: state),
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state.filteredSales.isEmpty
                        ? EmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: state.searchQuery.isNotEmpty
                                ? 'No results found'
                                : 'No sales yet',
                            subtitle: state.searchQuery.isNotEmpty
                                ? 'Try adjusting search or date filter'
                                : 'Completed sales will appear here',
                          )
                        : _SalesList(sales: state.filteredSales),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _HistoryHeader extends StatelessWidget {
  final SalesHistoryState state;
  const _HistoryHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sales History', style: AppTextStyles.heading2),
              Text(
                '${state.filteredSales.length} of ${state.allSales.length} transactions',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: () => context.read<SalesHistoryCubit>().refresh(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Refresh'),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: () => context.router.push(const NewSaleRoute()),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('New Sale'),
          ),
        ],
      ),
    );
  }
}

// ─── Search & Filter ──────────────────────────────────────────────────────────

class _SearchAndFilterBar extends StatelessWidget {
  final SalesHistoryState state;
  const _SearchAndFilterBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SalesHistoryCubit>();

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 280,
            child: TextField(
              onChanged: cubit.onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search customer, receipt…',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...HistoryDateFilter.values
                      .where((f) => f != HistoryDateFilter.custom)
                      .map((filter) {
                    final isSelected = state.activeDateFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(_filterLabel(filter)),
                        selected: isSelected,
                        onSelected: (_) => cubit.onDateFilterChanged(filter),
                        selectedColor: AppColors.primary.withValues(alpha: 0.12),
                        checkmarkColor: AppColors.primary,
                        labelStyle: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    );
                  }),
                  // Custom date range picker
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        state.activeDateFilter == HistoryDateFilter.custom &&
                                state.customFrom != null
                            ? '${DateFormat('dd/MM').format(state.customFrom!)} – ${DateFormat('dd/MM').format(state.customTo!)}'
                            : 'Custom',
                      ),
                      selected:
                          state.activeDateFilter == HistoryDateFilter.custom,
                      onSelected: (_) => _pickCustomRange(context, cubit),
                      selectedColor: AppColors.primary.withValues(alpha: 0.12),
                      checkmarkColor: AppColors.primary,
                      avatar: const Icon(
                        Icons.date_range_rounded,
                        size: 14,
                      ),
                      labelStyle: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color:
                            state.activeDateFilter == HistoryDateFilter.custom
                                ? AppColors.primary
                                : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _filterLabel(HistoryDateFilter filter) => switch (filter) {
        HistoryDateFilter.today => 'Today',
        HistoryDateFilter.thisWeek => 'This Week',
        HistoryDateFilter.thisMonth => 'This Month',
        HistoryDateFilter.allTime => 'All Time',
        HistoryDateFilter.custom => 'Custom',
      };

  Future<void> _pickCustomRange(
      BuildContext context, SalesHistoryCubit cubit) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx),
        child: child!,
      ),
    );
    if (range != null) {
      cubit.onCustomDateRange(range.start, range.end);
    }
  }
}

// ─── Summary Strip ────────────────────────────────────────────────────────────

class _SummaryStrip extends StatelessWidget {
  final SalesHistoryState state;
  const _SummaryStrip({required this.state});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');

    final totalItems = state.filteredSales
        .fold(0, (sum, s) => sum + s.items.fold(0, (a, i) => a + i.quantity));

    return Container(
      color: AppColors.primary.withValues(alpha: 0.04),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          _StripStat(
            label: 'Transactions',
            value: state.filteredSales.length.toString(),
          ),
          _StripDivider(),
          _StripStat(
            label: 'Items Sold',
            value: totalItems.toString(),
          ),
          _StripDivider(),
          _StripStat(
            label: 'Total Revenue',
            value: '$currency${fmt.format(state.totalRevenue)}',
            highlight: true,
          ),
          _StripDivider(),
          _StripStat(
            label: 'Avg. Sale',
            value: state.filteredSales.isEmpty
                ? '$currency 0.00'
                : '$currency${fmt.format(state.totalRevenue / state.filteredSales.length)}',
          ),
        ],
      ),
    );
  }
}

class _StripStat extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StripStat({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 2),
        Text(
          value,
          style: highlight
              ? AppTextStyles.heading3.copyWith(color: AppColors.primary)
              : AppTextStyles.heading3,
        ),
      ],
    );
  }
}

class _StripDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        height: 36,
        width: 1,
        color: AppColors.border,
        margin: const EdgeInsets.symmetric(horizontal: 24),
      );
}

// ─── Sales List ───────────────────────────────────────────────────────────────

class _SalesList extends StatelessWidget {
  final List<Sale> sales;
  const _SalesList({required this.sales});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            // Table header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: const Row(
                children: [
                  _TH(label: 'Receipt No.', flex: 2),
                  _TH(label: 'Customer', flex: 3),
                  _TH(label: 'Date', flex: 3),
                  _TH(label: 'Items', align: TextAlign.center),
                  _TH(label: 'Discount', align: TextAlign.right),
                  _TH(label: 'Total', align: TextAlign.right),
                  SizedBox(width: 48),
                ],
              ),
            ),
            const Divider(height: 1),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sales.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 20, endIndent: 20),
              itemBuilder: (context, index) => _SaleRow(sale: sales[index]),
            ),
          ],
        ),
      ),
    );
  }
}

class _TH extends StatelessWidget {
  final String label;
  final int flex;
  final TextAlign align;
  const _TH({required this.label, this.flex = 2, this.align = TextAlign.left});

  @override
  Widget build(BuildContext context) => Expanded(
        flex: flex,
        child: Text(
          label.toUpperCase(),
          textAlign: align,
          style: AppTextStyles.label,
        ),
      );
}

class _SaleRow extends StatelessWidget {
  final Sale sale;
  const _SaleRow({required this.sale});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');
    final dateFmt = DateFormat('dd MMM yyyy, hh:mm a');
    final totalQty = sale.items.fold(0, (sum, i) => sum + i.quantity);

    return InkWell(
      onTap: () =>
          context.router.push(SaleDetailRoute(saleId: sale.id, sale: sale)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            // Receipt number
            Expanded(
              flex: 2,
              child: Text(
                sale.receiptNumber,
                style: AppTextStyles.bodySmall.copyWith(
                  fontFamily: 'monospace',
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Customer
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sale.customerName,
                    style: AppTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(sale.customerPhone, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            // Date
            Expanded(
              flex: 3,
              child: Text(
                dateFmt.format(sale.createdAt),
                style: AppTextStyles.bodySmall,
              ),
            ),
            // Items count
            Expanded(
              flex: 2,
              child: Text(
                '$totalQty item${totalQty == 1 ? '' : 's'}',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium,
              ),
            ),
            // Discount
            Expanded(
              flex: 2,
              child: Text(
                sale.discount > 0
                    ? '-$currency${fmt.format(sale.discount)}'
                    : '—',
                textAlign: TextAlign.right,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: sale.discount > 0
                      ? AppColors.error
                      : AppColors.textTertiary,
                ),
              ),
            ),
            // Total
            Expanded(
              flex: 2,
              child: Text(
                '$currency${fmt.format(sale.totalAmount)}',
                textAlign: TextAlign.right,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            // View arrow
            const SizedBox(
                width: 48,
                child: Icon(Icons.chevron_right_rounded,
                    color: AppColors.textTertiary, size: 20)),
          ],
        ),
      ),
    );
  }
}
