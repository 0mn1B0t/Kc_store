import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:phonestore_manager/core/auth/auth_guard.dart';
import 'package:phonestore_manager/core/di/injection.dart';
import 'package:phonestore_manager/domain/entities/sale.dart';
import 'package:phonestore_manager/presentation/screens/auth/auth_screen.dart';
import 'package:phonestore_manager/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:phonestore_manager/presentation/screens/history/sale_detail_screen.dart';
import 'package:phonestore_manager/presentation/screens/history/sales_history_screen.dart';
import 'package:phonestore_manager/presentation/screens/inventory/add_edit_product_screen.dart';
import 'package:phonestore_manager/presentation/screens/inventory/inventory_screen.dart';
import 'package:phonestore_manager/presentation/screens/reports/reports_screen.dart';
import 'package:phonestore_manager/presentation/screens/sales/new_sale_screen.dart';
import 'package:phonestore_manager/presentation/screens/sales/receipt_screen.dart';
import 'package:phonestore_manager/presentation/screens/settings/settings_screen.dart';
import 'package:phonestore_manager/presentation/screens/shell/shell_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(
          path: '/auth',
          page: AuthRoute.page,
          initial: true,
        ),

        // Main shell with side nav
        AutoRoute(
          path: '/',
          page: ShellRoute.page,
          guards: [getIt<AuthGuard>()],
          children: [
            AutoRoute(
              path: 'dashboard',
              page: DashboardRoute.page,
              initial: true,
            ),
            AutoRoute(path: 'inventory', page: InventoryRoute.page),
            AutoRoute(path: 'new-sale', page: NewSaleRoute.page),
            AutoRoute(path: 'history', page: SalesHistoryRoute.page),
            AutoRoute(path: 'reports', page: ReportsRoute.page),
            AutoRoute(path: 'settings', page: SettingsRoute.page),
          ],
        ),

        AutoRoute(
            path: '/product',
            guards: [getIt<AuthGuard>()],
            page: AddEditProductRoute.page),
        AutoRoute(
            path: '/sale-detail',
            guards: [getIt<AuthGuard>()],
            page: SaleDetailRoute.page),
        AutoRoute(
          path: '/receipt',
          guards: [getIt<AuthGuard>()],
          page: ReceiptRoute.page,
          fullscreenDialog: true,
        ),
      ];
}
