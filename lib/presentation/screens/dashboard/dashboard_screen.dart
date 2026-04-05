import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:phonestore_manager/core/router/app_router.dart';
import 'package:phonestore_manager/presentation/cubit/dashboard_cubit.dart';
import 'package:phonestore_manager/presentation/cubit/dashboard_state.dart';

import 'package:phonestore_manager/core/constants/app_constants.dart';
import 'package:phonestore_manager/core/di/injection.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';
import 'package:phonestore_manager/domain/usecases/product_usecases.dart';
import 'package:phonestore_manager/domain/usecases/sale_usecases.dart';

@RoutePage()
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardCubit(
        getAllProducts: getIt<GetAllProductsUseCase>(),
        getLowStock: getIt<GetLowStockProductsUseCase>(),
        getRevenue: getIt<GetRevenueForPeriodUseCase>(),
        getSalesByDate: getIt<GetSalesByDateRangeUseCase>(),
      )..loadDashboard(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => context.read<DashboardCubit>().refresh(),
            child: CustomScrollView(
              slivers: [
                _DashboardAppBar(state: state),
                if (state is DashboardLoading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state is DashboardError)
                  SliverFillRemaining(
                    child: _ErrorView(
                      message: state.message,
                      onRetry: () =>
                          context.read<DashboardCubit>().loadDashboard(),
                    ),
                  )
                else if (state is DashboardLoaded)
                  SliverPadding(
                    padding: const EdgeInsets.all(24),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _QuickActions(),
                        const SizedBox(height: 24),
                        _StatCardsGrid(stats: state.stats),
                        const SizedBox(height: 24),
                        _LowStockPanel(items: state.stats.lowStockItems),
                        const SizedBox(height: 24),
                      ]),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─── App Bar ─────────────────────────────────────────────────────────────────

class _DashboardAppBar extends StatelessWidget {
  final DashboardState state;
  const _DashboardAppBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, d MMMM yyyy').format(now);

    return SliverAppBar(
      floating: true,
      pinned: false,
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      expandedHeight: 88,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good ${_greeting()}, Manager',
                  style: AppTextStyles.heading3,
                ),
                Text(dateStr, style: AppTextStyles.bodySmall),
              ],
            ),
            const Spacer(),
            if (state is DashboardLoaded)
              IconButton(
                onPressed: () => context.read<DashboardCubit>().refresh(),
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh',
              ),
          ],
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.border),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }
}

// ─── Quick Actions ────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _QuickActionButton(
          icon: Icons.add_shopping_cart_rounded,
          label: 'New Sale',
          color: AppColors.primary,
          onTap: () => context.router.navigate(const NewSaleRoute()),
        ),
        const SizedBox(width: 12),
        _QuickActionButton(
          icon: Icons.inventory_2_rounded,
          label: 'Add Product',
          color: AppColors.success,
          onTap: () => context.router.push(AddEditProductRoute()),
        ),
        const SizedBox(width: 12),
        _QuickActionButton(
          icon: Icons.receipt_long_rounded,
          label: 'Sales History',
          color: AppColors.warning,
          onTap: () => context.router.navigate(const SalesHistoryRoute()),
        ),
        const SizedBox(width: 12),
        _QuickActionButton(
          icon: Icons.bar_chart_rounded,
          label: 'Reports',
          color: AppColors.accent,
          onTap: () => context.router.navigate(const ReportsRoute()),
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Stat Cards ───────────────────────────────────────────────────────────────

class _StatCardsGrid extends StatelessWidget {
  final DashboardStats stats;
  const _StatCardsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Today's Overview", style: AppTextStyles.heading3),
        const SizedBox(height: 16),
        // Row 1: Revenue stats
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: "Today's Revenue",
                value: '$currency${fmt.format(stats.todayRevenue)}',
                icon: Icons.payments_rounded,
                iconColor: AppColors.success,
                subtitle: '${stats.todaySalesCount} sales today',
                trend: null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _StatCard(
                title: 'Monthly Revenue',
                value: '$currency${fmt.format(stats.monthRevenue)}',
                icon: Icons.trending_up_rounded,
                iconColor: AppColors.primary,
                subtitle: DateFormat('MMMM yyyy').format(DateTime.now()),
                trend: null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Row 2: Stock stats
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Total Products',
                value: stats.totalProducts.toString(),
                icon: Icons.inventory_2_rounded,
                iconColor: AppColors.info,
                subtitle: 'across all categories',
                trend: null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _StatCard(
                title: 'Low Stock',
                value: stats.lowStockCount.toString(),
                icon: Icons.warning_amber_rounded,
                iconColor: AppColors.warning,
                subtitle: '${stats.outOfStockCount} out of stock',
                isAlert: stats.lowStockCount > 0,
                trend: null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final String subtitle;
  final bool isAlert;
  final String? trend;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.subtitle,
    this.isAlert = false,
    this.trend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAlert
              ? AppColors.warning.withValues(alpha: 0.4)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              const Spacer(),
              if (isAlert)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Alert',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: AppTextStyles.statValue,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(title, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 4),
          Text(subtitle, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

// ─── Low Stock Panel ──────────────────────────────────────────────────────────

class _LowStockPanel extends StatelessWidget {
  final List<LowStockItem> items;
  const _LowStockPanel({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.successLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              'All products are sufficiently stocked',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.warning,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Low Stock Alert',
                  style: AppTextStyles.heading3,
                ),
                const Spacer(),
                TextButton(
                  onPressed: () =>
                      context.router.navigate(const InventoryRoute()),
                  child: const Text('View All'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          // Items list
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length > 5 ? 5 : items.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, indent: 20, endIndent: 20),
            itemBuilder: (context, index) {
              final item = items[index];
              final isOutOfStock = item.quantity == 0;
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isOutOfStock
                        ? AppColors.errorLight
                        : AppColors.warningLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      item.quantity.toString(),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color:
                            isOutOfStock ? AppColors.error : AppColors.warning,
                      ),
                    ),
                  ),
                ),
                title: Text(
                  '${item.brand} ${item.name}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  '${item.category} · Min: ${item.threshold} units',
                  style: AppTextStyles.bodySmall,
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isOutOfStock
                        ? AppColors.errorLight
                        : AppColors.warningLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isOutOfStock ? 'Out of stock' : 'Low stock',
                    style: AppTextStyles.label.copyWith(
                      color: isOutOfStock ? AppColors.error : AppColors.warning,
                    ),
                  ),
                ),
                onTap: () => context.router.navigate(const InventoryRoute()),
              );
            },
          ),
          if (items.length > 5)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Text(
                  '+${items.length - 5} more items need attention',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Error View ───────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: 16),
          const Text('Something went wrong', style: AppTextStyles.heading3),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
