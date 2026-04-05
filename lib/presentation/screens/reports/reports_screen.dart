import 'package:auto_route/auto_route.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:phonestore_manager/core/constants/app_constants.dart';
import 'package:phonestore_manager/core/di/injection.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';
import 'package:phonestore_manager/domain/usecases/product_usecases.dart';
import 'package:phonestore_manager/domain/usecases/sale_usecases.dart';
import 'package:phonestore_manager/presentation/cubit/reports_cubit.dart';
import 'package:phonestore_manager/presentation/cubit/reports_state.dart';
import 'package:phonestore_manager/presentation/widgets/app_card.dart';
import 'package:phonestore_manager/presentation/widgets/empty_state.dart';


@RoutePage()
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportsCubit(
        getAllSales: getIt<GetAllSalesUseCase>(),
        getAllProducts: getIt<GetAllProductsUseCase>(),
      )..loadReports(),
      child: const _ReportsView(),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.surfaceVariant,
          body: Column(
            children: [
              _ReportsHeader(state: state),
              const Divider(height: 1),
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state.errorMessage != null
                        ? EmptyState(
                            icon: Icons.error_outline,
                            title: 'Failed to load reports',
                            subtitle: state.errorMessage!,
                            actionLabel: 'Retry',
                            onAction: () =>
                                context.read<ReportsCubit>().loadReports(),
                          )
                        : state.totalTransactions == 0
                            ? const EmptyState(
                                icon: Icons.bar_chart_outlined,
                                title: 'No sales data',
                                subtitle:
                                    'Complete some sales to see your reports',
                              )
                            : _ReportsBody(state: state),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _ReportsHeader extends StatelessWidget {
  final ReportsState state;
  const _ReportsHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reports', style: AppTextStyles.heading2),
              Text('Business performance overview',
                  style: AppTextStyles.bodySmall),
            ],
          ),
          const Spacer(),
          // Period selector
          ...ReportsPeriod.values.map((p) {
            final isSelected = state.period == p;
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: FilterChip(
                label: Text(_periodLabel(p)),
                selected: isSelected,
                onSelected: (_) => context.read<ReportsCubit>().changePeriod(p),
                selectedColor: AppColors.primary.withValues(alpha:  0.12),
                checkmarkColor: AppColors.primary,
                labelStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color:
                      isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _periodLabel(ReportsPeriod p) => switch (p) {
        ReportsPeriod.thisWeek => 'This Week',
        ReportsPeriod.thisMonth => 'This Month',
        ReportsPeriod.last3Months => '3 Months',
        ReportsPeriod.thisYear => 'This Year',
      };
}

// ─── Body ─────────────────────────────────────────────────────────────────────

class _ReportsBody extends StatelessWidget {
  final ReportsState state;
  const _ReportsBody({required this.state});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _KpiRow(state: state),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: _RevenueChart(data: state.revenueOverTime),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 2,
                child: _TopProductsChart(products: state.topProducts),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _CategoryBreakdown(categories: state.revenueByCategory),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _ProfitSummaryCard(state: state),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── KPI Cards ────────────────────────────────────────────────────────────────

class _KpiRow extends StatelessWidget {
  final ReportsState state;
  const _KpiRow({required this.state});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');
    final fmtInt = NumberFormat('#,##0');

    return Row(
      children: [
        _KpiCard(
          title: 'Total Revenue',
          value: '$currency${fmt.format(state.totalRevenue)}',
          icon: Icons.payments_rounded,
          color: AppColors.primary,
        ),
        const SizedBox(width: 16),
        _KpiCard(
          title: 'Gross Profit',
          value: '$currency${fmt.format(state.grossProfit)}',
          icon: Icons.trending_up_rounded,
          color: AppColors.success,
          subtitle: '${state.profitMargin.toStringAsFixed(1)}% margin',
        ),
        const SizedBox(width: 16),
        _KpiCard(
          title: 'Transactions',
          value: fmtInt.format(state.totalTransactions),
          icon: Icons.receipt_long_rounded,
          color: AppColors.accent,
        ),
        const SizedBox(width: 16),
        _KpiCard(
          title: 'Units Sold',
          value: fmtInt.format(state.totalUnitsSold),
          icon: Icons.inventory_rounded,
          color: AppColors.warning,
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha:  0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: AppTextStyles.statValue.copyWith(fontSize: 24),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(title, style: AppTextStyles.bodyMedium),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style:
                    AppTextStyles.bodySmall.copyWith(color: AppColors.success),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Revenue Line Chart ───────────────────────────────────────────────────────

class _RevenueChart extends StatelessWidget {
  final List<DailyRevenue> data;
  const _RevenueChart({required this.data});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final maxY = data.isEmpty
        ? 100.0
        : data.map((d) => d.amount).reduce((a, b) => a > b ? a : b) * 1.2;

    final spots = data
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.amount))
        .toList();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Revenue Over Time', style: AppTextStyles.heading3),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: AppColors.border,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 56,
                      getTitlesWidget: (value, _) => Text(
                        '$currency${NumberFormat('#,##0').format(value)}',
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: (data.length / 5).ceilToDouble(),
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= data.length) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          DateFormat('d MMM').format(data[idx].date),
                          style: AppTextStyles.bodySmall,
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withValues(alpha:  0.08),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    // tooltipBgColor: AppColors.surface,
                    tooltipBorder: const BorderSide(color: AppColors.border),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((s) {
                        final idx = s.x.toInt();
                        final date = idx < data.length
                            ? DateFormat('d MMM').format(data[idx].date)
                            : '';
                        return LineTooltipItem(
                          '$date\n$currency${NumberFormat('#,##0.00').format(s.y)}',
                          AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }).toList();
                    },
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

// ─── Top Products Bar Chart ───────────────────────────────────────────────────

class _TopProductsChart extends StatelessWidget {
  final List<TopProduct> products;
  const _TopProductsChart({required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Top Products', style: AppTextStyles.heading3),
            SizedBox(height: 24),
            Center(child: Text('No data')),
          ],
        ),
      );
    }

    final maxVal = products
        .map((p) => p.unitsSold)
        .reduce((a, b) => a > b ? a : b)
        .toDouble();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Top Products', style: AppTextStyles.heading3),
          const SizedBox(height: 20),
          ...products.take(6).map((product) {
            final ratio = maxVal == 0 ? 0.0 : product.unitsSold / maxVal;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${product.unitsSold} units',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      backgroundColor: AppColors.surfaceContainer,
                      color: AppColors.primary,
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Category Breakdown ───────────────────────────────────────────────────────

class _CategoryBreakdown extends StatelessWidget {
  final Map<String, double> categories;
  const _CategoryBreakdown({required this.categories});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');
    final total = categories.values.fold(0.0, (sum, v) => sum + v);

    final colors = [
      AppColors.primary,
      AppColors.success,
      AppColors.warning,
      AppColors.accent,
      AppColors.error,
      AppColors.info,
    ];

    final entries = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Revenue by Category', style: AppTextStyles.heading3),
          const SizedBox(height: 20),
          if (entries.isEmpty)
            const Center(child: Text('No data'))
          else
            ...entries.asMap().entries.map((entry) {
              final color = colors[entry.key % colors.length];
              final cat = entry.value;
              final pct = total == 0 ? 0.0 : cat.value / total;
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(cat.key, style: AppTextStyles.bodyMedium),
                        ),
                        Text(
                          '$currency${fmt.format(cat.value)}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 44,
                          child: Text(
                            '${(pct * 100).toStringAsFixed(1)}%',
                            textAlign: TextAlign.right,
                            style: AppTextStyles.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: AppColors.surfaceContainer,
                        color: color,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ─── Profit Summary Card ──────────────────────────────────────────────────────

class _ProfitSummaryCard extends StatelessWidget {
  final ReportsState state;
  const _ProfitSummaryCard({required this.state});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Profit Summary', style: AppTextStyles.heading3),
          const SizedBox(height: 20),
          _ProfitRow(
            label: 'Total Revenue',
            value: '$currency${fmt.format(state.totalRevenue)}',
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          _ProfitRow(
            label: 'Estimated Cost',
            value: '-$currency${fmt.format(state.totalCost)}',
            color: AppColors.error,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          _ProfitRow(
            label: 'Gross Profit',
            value: '$currency${fmt.format(state.grossProfit)}',
            color: AppColors.success,
            isBold: true,
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.successLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  '${state.profitMargin.toStringAsFixed(1)}%',
                  style: AppTextStyles.statValue.copyWith(
                    color: AppColors.success,
                    fontSize: 36,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Profit Margin',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfitRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isBold;

  const _ProfitRow({
    required this.label,
    required this.value,
    required this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppTextStyles.bodyMedium),
        const Spacer(),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            color: color,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            fontSize: isBold ? 16 : 14,
          ),
        ),
      ],
    );
  }
}
