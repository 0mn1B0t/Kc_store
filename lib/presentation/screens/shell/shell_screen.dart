import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:phonestore_manager/core/constants/app_constants.dart';
import 'package:phonestore_manager/core/router/app_router.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';

@RoutePage()
class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: const [
        // AuthRoute(),
        DashboardRoute(),
        InventoryRoute(),
        NewSaleRoute(),
        SalesHistoryRoute(),
        ReportsRoute(),
        SettingsRoute(),
      ],
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);
        return _AppShell(
          tabsRouter: tabsRouter,
          child: child,
        );
      },
    );
  }
}

class _AppShell extends StatelessWidget {
  final TabsRouter tabsRouter;
  final Widget child;

  const _AppShell({
    required this.tabsRouter,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 1100;

    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      body: Row(
        children: [
          // ── Side Navigation ────────────────────────────────
          _SideNav(
            selectedIndex: tabsRouter.activeIndex,
            onDestinationSelected: tabsRouter.setActiveIndex,
            extended: isWide,
          ),
          // ── Vertical divider ──────────────────────────────
          Container(width: 1, color: AppColors.border),
          // ── Main content ──────────────────────────────────
          Expanded(child: child),
        ],
      ),
    );
  }
}

// ─── Side Navigation ─────────────────────────────────────────────────────────

class _NavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

const _navItems = [
  _NavItem(
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
    label: 'Dashboard',
  ),
  _NavItem(
    icon: Icons.inventory_2_outlined,
    selectedIcon: Icons.inventory_2_rounded,
    label: 'Inventory',
  ),
  _NavItem(
    icon: Icons.add_shopping_cart_outlined,
    selectedIcon: Icons.add_shopping_cart_rounded,
    label: 'New Sale',
  ),
  _NavItem(
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long_rounded,
    label: 'History',
  ),
  _NavItem(
    icon: Icons.bar_chart_outlined,
    selectedIcon: Icons.bar_chart_rounded,
    label: 'Reports',
  ),
  _NavItem(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
    label: 'Settings',
  ),
];

class _SideNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final bool extended;

  const _SideNav({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.extended,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      width: extended ? 220 : 72,
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand logo area
          SizedBox(
            height: 200,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
              child: Column(
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.asset(
                      'assets/images/app_icon.jpeg',
                      width: 100,
                      height: 100,
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Text(
                    AppConstants.appName,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 8),
          // Nav items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
              ),
              itemCount: _navItems.length,
              itemBuilder: (context, index) {
                final item = _navItems[index];
                final isSelected = selectedIndex == index;
                return _NavTile(
                  icon: isSelected ? item.selectedIcon : item.icon,
                  label: item.label,
                  isSelected: isSelected,
                  extended: extended,
                  onTap: () => onDestinationSelected(index),
                );
              },
            ),
          ),
          // Version badge
          Padding(
            padding: const EdgeInsets.all(20),
            child: extended
                ? Text(
                    'v1.0.0  made by jaybee',
                    style:
                        AppTextStyles.bodySmall.copyWith(color: AppColors.info),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool extended;
  final VoidCallback onTap;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.extended,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selectedBg = AppColors.primary.withValues(alpha: 0.1);
    const selectedFg = AppColors.primary;
    const unselectedFg = AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.symmetric(
            horizontal: extended ? 12 : 0,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: extended
              ? Row(
                  children: [
                    Icon(
                      icon,
                      color: isSelected ? selectedFg : unselectedFg,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isSelected ? selectedFg : unselectedFg,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : Center(
                  child: Tooltip(
                    message: label,
                    child: Icon(
                      icon,
                      color: isSelected ? selectedFg : unselectedFg,
                      size: 22,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
