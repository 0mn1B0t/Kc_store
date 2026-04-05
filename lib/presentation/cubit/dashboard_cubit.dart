import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:phonestore_manager/domain/entities/product.dart';
import 'package:phonestore_manager/domain/entities/sale.dart';
import 'package:phonestore_manager/domain/failures/failures.dart';
import 'package:phonestore_manager/domain/usecases/product_usecases.dart';
import 'package:phonestore_manager/domain/usecases/sale_usecases.dart';
import 'dashboard_state.dart';

@injectable
class DashboardCubit extends Cubit<DashboardState> {
  final GetAllProductsUseCase _getAllProducts;
  final GetLowStockProductsUseCase _getLowStock;
  final GetRevenueForPeriodUseCase _getRevenue;
  final GetSalesByDateRangeUseCase _getSalesByDate;

  DashboardCubit({
    required GetAllProductsUseCase getAllProducts,
    required GetLowStockProductsUseCase getLowStock,
    required GetRevenueForPeriodUseCase getRevenue,
    required GetSalesByDateRangeUseCase getSalesByDate,
  })  : _getAllProducts = getAllProducts,
        _getLowStock = getLowStock,
        _getRevenue = getRevenue,
        _getSalesByDate = getSalesByDate,
        super(const DashboardInitial());

  Future<void> loadDashboard() async {
    emit(const DashboardLoading());

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    final monthStart = DateTime(now.year, now.month, 1);

    final results = await Future.wait([
      _getAllProducts(),
      _getLowStock(),
      _getRevenue(todayStart, todayEnd),
      _getRevenue(monthStart, now),
      _getSalesByDate(todayStart, todayEnd),
    ]);

    final productsResult = results[0];
    final lowStockResult = results[1];
    final todayRevenueResult = results[2];
    final monthRevenueResult = results[3];
    final todaySalesResult = results[4];

    // Check for any failure
    for (final result in results) {
      final hasFailure = result.fold((_) => true, (_) => false);
      if (hasFailure) {
        final message = result.fold((f) => f.message, (_) => 'Unknown error');
        emit(DashboardError(message));
        return;
      }
    }

    final products = (productsResult as Either<Failure, List<Product>>)
        .getOrElse(() => <Product>[]);

    final lowStockProducts = (lowStockResult as Either<Failure, List<Product>>)
        .getOrElse(() => <Product>[]);

    final todayRevenue =
        (todayRevenueResult as Either<Failure, double>).getOrElse(() => 0.0);

    final monthRevenue =
        (monthRevenueResult as Either<Failure, double>).getOrElse(() => 0.0);

    final todaySales = (todaySalesResult as Either<Failure, List<Sale>>)
        .getOrElse(() => <Sale>[]);

    final lowStockItems = lowStockProducts
        .map(
          (p) => LowStockItem(
            id: p.id,
            name: p.name,
            brand: p.brand,
            category: p.category,
            quantity: p.quantity,
            threshold: p.lowStockThreshold,
          ),
        )
        .toList();

    emit(
      DashboardLoaded(
        DashboardStats(
          totalProducts: products.length,
          lowStockCount: lowStockProducts.where((p) => !p.isOutOfStock).length,
          outOfStockCount: products.where((p) => p.isOutOfStock).length,
          todayRevenue: todayRevenue,
          monthRevenue: monthRevenue,
          todaySalesCount: todaySales.length,
          lowStockItems: lowStockItems,
        ),
      ),
    );
  }

  Future<void> refresh() => loadDashboard();
}
