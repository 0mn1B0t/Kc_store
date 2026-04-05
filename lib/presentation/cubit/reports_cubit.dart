import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:phonestore_manager/domain/usecases/product_usecases.dart';
import 'package:phonestore_manager/domain/usecases/sale_usecases.dart';
import 'reports_state.dart';

@injectable
class ReportsCubit extends Cubit<ReportsState> {
  final GetAllSalesUseCase _getAllSales;
  final GetAllProductsUseCase _getAllProducts;

  ReportsCubit({
    required GetAllSalesUseCase getAllSales,
    required GetAllProductsUseCase getAllProducts,
  })  : _getAllSales = getAllSales,
        _getAllProducts = getAllProducts,
        super(const ReportsState());

  Future<void> loadReports([ReportsPeriod? period]) async {
    final activePeriod = period ?? state.period;
    emit(state.copyWith(
        isLoading: true, period: activePeriod, clearError: true));

    final now = DateTime.now();
    final (from, to) = _periodRange(activePeriod, now);

    final salesResult = await _getAllSales();
    final productsResult = await _getAllProducts();

    if (salesResult.isLeft()) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: salesResult.fold((f) => f.message, (_) => ''),
      ));
      return;
    }

    final allSales = salesResult.getOrElse(() => []);
    final allProducts = productsResult.getOrElse(() => []);

    // Filter to period
    final sales = allSales
        .where((s) => s.createdAt.isAfter(from) && s.createdAt.isBefore(to))
        .toList();

    // Build cost lookup
    final costMap = {for (final p in allProducts) p.id: p.costPrice};

    // Totals
    final totalRevenue = sales.fold(0.0, (sum, s) => sum + s.totalAmount);
    int totalUnits = 0;
    double totalCost = 0;

    // Revenue over time (group by day)
    final revenueByDay = <String, double>{};
    // Revenue by category
    final revByCat = <String, double>{};
    // Top products count
    final productUnits = <String, int>{};

    for (final sale in sales) {
      final dayKey =
          '${sale.createdAt.year}-${sale.createdAt.month.toString().padLeft(2, '0')}-${sale.createdAt.day.toString().padLeft(2, '0')}';
      revenueByDay[dayKey] = (revenueByDay[dayKey] ?? 0) + sale.totalAmount;

      for (final item in sale.items) {
        totalUnits += item.quantity;
        totalCost +=
            (costMap[item.productId] ?? item.unitPrice * 0.7) * item.quantity;

        productUnits[item.productName] =
            (productUnits[item.productName] ?? 0) + item.quantity;
      }
    }

    // Sales by category (approximate from product list)
    for (final sale in sales) {
      for (final item in sale.items) {
        final product =
            allProducts.where((p) => p.id == item.productId).firstOrNull;
        final cat = product?.category ?? 'Other';
        revByCat[cat] = (revByCat[cat] ?? 0) + item.subtotal;
      }
    }

    // Sort top products
    final sortedProducts = productUnits.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topProducts = sortedProducts
        .take(8)
        .map((e) => TopProduct(name: e.key, unitsSold: e.value))
        .toList();

    // Build daily revenue list (fill gaps with 0)
    final dailyRevenue = <DailyRevenue>[];
    var cursor = from;
    while (cursor.isBefore(to)) {
      final key =
          '${cursor.year}-${cursor.month.toString().padLeft(2, '0')}-${cursor.day.toString().padLeft(2, '0')}';
      dailyRevenue.add(DailyRevenue(
        date: cursor,
        amount: revenueByDay[key] ?? 0,
      ));
      cursor = cursor.add(const Duration(days: 1));
    }

    emit(state.copyWith(
      isLoading: false,
      period: activePeriod,
      totalRevenue: totalRevenue,
      totalCost: totalCost,
      totalTransactions: sales.length,
      totalUnitsSold: totalUnits,
      revenueOverTime: dailyRevenue,
      topProducts: topProducts,
      revenueByCategory: revByCat,
    ));
  }

  void changePeriod(ReportsPeriod period) => loadReports(period);

  (DateTime from, DateTime to) _periodRange(
      ReportsPeriod period, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (period) {
      ReportsPeriod.thisWeek => (
          today.subtract(Duration(days: today.weekday - 1)),
          today.add(const Duration(days: 1)),
        ),
      ReportsPeriod.thisMonth => (
          DateTime(now.year, now.month, 1),
          today.add(const Duration(days: 1)),
        ),
      ReportsPeriod.last3Months => (
          DateTime(now.year, now.month - 2, 1),
          today.add(const Duration(days: 1)),
        ),
      ReportsPeriod.thisYear => (
          DateTime(now.year, 1, 1),
          today.add(const Duration(days: 1)),
        ),
    };
  }
}
