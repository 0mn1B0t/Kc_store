import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:phonestore_manager/domain/entities/sale.dart';
import 'package:phonestore_manager/domain/failures/failures.dart';
import 'package:phonestore_manager/domain/repositories/sale_repository.dart';
import 'package:phonestore_manager/domain/repositories/product_repository.dart';

@lazySingleton
class GetAllSalesUseCase {
  final SaleRepository repository;
  GetAllSalesUseCase(this.repository);
  Future<Either<Failure, List<Sale>>> call() => repository.getAllSales();
}

@lazySingleton
class GetSalesByDateRangeUseCase {
  final SaleRepository repository;
  GetSalesByDateRangeUseCase(this.repository);
  Future<Either<Failure, List<Sale>>> call(DateTime from, DateTime to) =>
      repository.getSalesByDateRange(from, to);
}

@lazySingleton
class GetSalesByCustomerUseCase {
  final SaleRepository repository;
  GetSalesByCustomerUseCase(this.repository);
  Future<Either<Failure, List<Sale>>> call(String customerName) =>
      repository.getSalesByCustomer(customerName);
}

@lazySingleton
class RecordSaleUseCase {
  final SaleRepository saleRepository;
  final ProductRepository productRepository;

  RecordSaleUseCase(this.saleRepository, this.productRepository);

  Future<Either<Failure, Unit>> call(Sale sale) async {
    // Validate stock before recording
    for (final item in sale.items) {
      final result = await productRepository.getProductById(item.productId);
      final failure = result.fold(
        (f) => f,
        (product) {
          if (product.quantity < item.quantity) {
            return InsufficientStockFailure(
              productName: product.name,
              available: product.quantity,
              requested: item.quantity,
            );
          }
          return null;
        },
      );
      if (failure != null) return Left(failure);
    }

    // Record the sale
    final saleResult = await saleRepository.recordSale(sale);
    if (saleResult.isLeft()) return saleResult;

    // Deduct stock for each item
    for (final item in sale.items) {
      final productResult =
          await productRepository.getProductById(item.productId);
      await productResult.fold(
        (_) async {},
        (product) async {
          await productRepository.updateStock(
            item.productId,
            product.quantity - item.quantity,
          );
        },
      );
    }

    return const Right(unit);
  }
}

@lazySingleton
class GetRevenueForPeriodUseCase {
  final SaleRepository repository;
  GetRevenueForPeriodUseCase(this.repository);
  Future<Either<Failure, double>> call(DateTime from, DateTime to) =>
      repository.getTotalRevenueForPeriod(from, to);
}

@lazySingleton
class GetTopSellingProductsUseCase {
  final SaleRepository repository;
  GetTopSellingProductsUseCase(this.repository);
  Future<Either<Failure, Map<String, int>>> call({int limit = 5}) =>
      repository.getTopSellingProducts(limit);
}

@lazySingleton
class GenerateReceiptNumberUseCase {
  final SaleRepository repository;
  GenerateReceiptNumberUseCase(this.repository);
  Future<Either<Failure, String>> call() => repository.generateReceiptNumber();
}
