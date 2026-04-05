import 'package:dartz/dartz.dart';
import 'package:phonestore_manager/domain/entities/sale.dart';
import 'package:phonestore_manager/domain/failures/failures.dart';

abstract class SaleRepository {
  Future<Either<Failure, List<Sale>>> getAllSales();
  Future<Either<Failure, Sale>> getSaleById(String id);
  Future<Either<Failure, List<Sale>>> getSalesByDateRange(
      DateTime from, DateTime to);
  Future<Either<Failure, List<Sale>>> getSalesByCustomer(String customerName);
  Future<Either<Failure, Unit>> recordSale(Sale sale);
  Future<Either<Failure, double>> getTotalRevenueForPeriod(
      DateTime from, DateTime to);
  Future<Either<Failure, Map<String, int>>> getTopSellingProducts(int limit);
  Future<Either<Failure, String>> generateReceiptNumber();
}
