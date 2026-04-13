// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../data/repositories/product_repository_impl.dart' as _i876;
import '../../data/repositories/sale_repository_impl.dart' as _i153;
import '../../domain/repositories/product_repository.dart' as _i933;
import '../../domain/repositories/sale_repository.dart' as _i196;
import '../../domain/usecases/product_usecases.dart' as _i975;
import '../../domain/usecases/sale_usecases.dart' as _i693;
import '../../presentation/cubit/add_edit_product_cubit.dart' as _i153;
import '../../presentation/cubit/auth_cubit.dart' as _i729;
import '../../presentation/cubit/dashboard_cubit.dart' as _i724;
import '../../presentation/cubit/inventory_cubit.dart' as _i156;
import '../../presentation/cubit/new_sale_cubit.dart' as _i537;
import '../../presentation/cubit/reports_cubit.dart' as _i1069;
import '../../presentation/cubit/sales_history_cubit.dart' as _i1000;
import '../auth/auth_guard.dart' as _i580;
import '../auth/auth_service.dart' as _i88;
import '../database/database_helper.dart' as _i64;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.singleton<_i88.AuthService>(() => _i88.AuthService());
    gh.singleton<_i64.DatabaseHelper>(() => _i64.DatabaseHelper());
    gh.factory<_i729.AuthCubit>(
        () => _i729.AuthCubit(authService: gh<_i88.AuthService>()));
    gh.singleton<_i580.AuthGuard>(
        () => _i580.AuthGuard(gh<_i88.AuthService>()));
    gh.lazySingleton<_i196.SaleRepository>(
        () => _i153.SaleRepositoryImpl(gh<_i64.DatabaseHelper>()));
    gh.lazySingleton<_i933.ProductRepository>(
        () => _i876.ProductRepositoryImpl(gh<_i64.DatabaseHelper>()));
    gh.lazySingleton<_i693.GetAllSalesUseCase>(
        () => _i693.GetAllSalesUseCase(gh<_i196.SaleRepository>()));
    gh.lazySingleton<_i693.GetSalesByDateRangeUseCase>(
        () => _i693.GetSalesByDateRangeUseCase(gh<_i196.SaleRepository>()));
    gh.lazySingleton<_i693.GetSalesByCustomerUseCase>(
        () => _i693.GetSalesByCustomerUseCase(gh<_i196.SaleRepository>()));
    gh.lazySingleton<_i693.GetRevenueForPeriodUseCase>(
        () => _i693.GetRevenueForPeriodUseCase(gh<_i196.SaleRepository>()));
    gh.lazySingleton<_i693.GetTopSellingProductsUseCase>(
        () => _i693.GetTopSellingProductsUseCase(gh<_i196.SaleRepository>()));
    gh.lazySingleton<_i693.GenerateReceiptNumberUseCase>(
        () => _i693.GenerateReceiptNumberUseCase(gh<_i196.SaleRepository>()));
    gh.lazySingleton<_i975.GetAllProductsUseCase>(
        () => _i975.GetAllProductsUseCase(gh<_i933.ProductRepository>()));
    gh.lazySingleton<_i975.GetProductByBarcodeUseCase>(
        () => _i975.GetProductByBarcodeUseCase(gh<_i933.ProductRepository>()));
    gh.lazySingleton<_i975.GetLowStockProductsUseCase>(
        () => _i975.GetLowStockProductsUseCase(gh<_i933.ProductRepository>()));
    gh.lazySingleton<_i975.SearchProductsUseCase>(
        () => _i975.SearchProductsUseCase(gh<_i933.ProductRepository>()));
    gh.lazySingleton<_i975.AddProductUseCase>(
        () => _i975.AddProductUseCase(gh<_i933.ProductRepository>()));
    gh.lazySingleton<_i975.UpdateProductUseCase>(
        () => _i975.UpdateProductUseCase(gh<_i933.ProductRepository>()));
    gh.lazySingleton<_i975.DeleteProductUseCase>(
        () => _i975.DeleteProductUseCase(gh<_i933.ProductRepository>()));
    gh.lazySingleton<_i975.UpdateStockUseCase>(
        () => _i975.UpdateStockUseCase(gh<_i933.ProductRepository>()));
    gh.factory<_i153.AddEditProductCubit>(() => _i153.AddEditProductCubit(
          addProduct: gh<_i975.AddProductUseCase>(),
          updateProduct: gh<_i975.UpdateProductUseCase>(),
          getAllProducts: gh<_i975.GetAllProductsUseCase>(),
        ));
    gh.factory<_i156.InventoryCubit>(() => _i156.InventoryCubit(
          getAllProducts: gh<_i975.GetAllProductsUseCase>(),
          deleteProduct: gh<_i975.DeleteProductUseCase>(),
          searchProducts: gh<_i975.SearchProductsUseCase>(),
        ));
    gh.factory<_i1000.SalesHistoryCubit>(() =>
        _i1000.SalesHistoryCubit(getAllSales: gh<_i693.GetAllSalesUseCase>()));
    gh.lazySingleton<_i693.RecordSaleUseCase>(() => _i693.RecordSaleUseCase(
          gh<_i196.SaleRepository>(),
          gh<_i933.ProductRepository>(),
        ));
    gh.factory<_i1069.ReportsCubit>(() => _i1069.ReportsCubit(
          getAllSales: gh<_i693.GetAllSalesUseCase>(),
          getAllProducts: gh<_i975.GetAllProductsUseCase>(),
        ));
    gh.factory<_i537.NewSaleCubit>(() => _i537.NewSaleCubit(
          getAllProducts: gh<_i975.GetAllProductsUseCase>(),
          getProductByBarcode: gh<_i975.GetProductByBarcodeUseCase>(),
          recordSale: gh<_i693.RecordSaleUseCase>(),
          generateReceiptNumber: gh<_i693.GenerateReceiptNumberUseCase>(),
        ));
    gh.factory<_i724.DashboardCubit>(() => _i724.DashboardCubit(
          getAllProducts: gh<_i975.GetAllProductsUseCase>(),
          getLowStock: gh<_i975.GetLowStockProductsUseCase>(),
          getRevenue: gh<_i693.GetRevenueForPeriodUseCase>(),
          getSalesByDate: gh<_i693.GetSalesByDateRangeUseCase>(),
        ));
    return this;
  }
}
