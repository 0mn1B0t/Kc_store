import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../domain/entities/sale.dart';
import '../../domain/failures/failures.dart';
import '../../domain/repositories/sale_repository.dart';
import '../models/sale_model.dart';


@LazySingleton(as: SaleRepository)
class SaleRepositoryImpl implements SaleRepository {
  final DatabaseHelper _dbHelper;

  SaleRepositoryImpl(this._dbHelper);

  @override
  Future<Either<Failure, List<Sale>>> getAllSales() async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        DatabaseHelper.tableSales,
        orderBy: 'created_at DESC',
      );
      return Right(maps.map(SaleModel.fromMap).toList());
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch sales: $e'));
    }
  }

  @override
  Future<Either<Failure, Sale>> getSaleById(String id) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        DatabaseHelper.tableSales,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return const Left(NotFoundFailure('Sale not found'));
      return Right(SaleModel.fromMap(maps.first));
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch sale: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Sale>>> getSalesByDateRange(
      DateTime from, DateTime to) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        DatabaseHelper.tableSales,
        where: 'created_at >= ? AND created_at <= ?',
        whereArgs: [from.toIso8601String(), to.toIso8601String()],
        orderBy: 'created_at DESC',
      );
      return Right(maps.map(SaleModel.fromMap).toList());
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch sales by date: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Sale>>> getSalesByCustomer(
      String customerName) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        DatabaseHelper.tableSales,
        where: 'customer_name LIKE ?',
        whereArgs: ['%$customerName%'],
        orderBy: 'created_at DESC',
      );
      return Right(maps.map(SaleModel.fromMap).toList());
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch customer sales: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> recordSale(Sale sale) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        DatabaseHelper.tableSales,
        SaleModel.fromEntity(sale).toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure('Failed to record sale: $e'));
    }
  }

  @override
  Future<Either<Failure, double>> getTotalRevenueForPeriod(
      DateTime from, DateTime to) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.rawQuery(
        'SELECT SUM(total_amount) as total FROM ${DatabaseHelper.tableSales} '
        'WHERE created_at >= ? AND created_at <= ?',
        [from.toIso8601String(), to.toIso8601String()],
      );
      final total = result.first['total'];
      return Right(total != null ? (total as num).toDouble() : 0.0);
    } catch (e) {
      return Left(DatabaseFailure('Failed to calculate revenue: $e'));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getTopSellingProducts(
      int limit) async {
    try {
      final salesResult = await getAllSales();
      return salesResult.fold(
        (f) => Left(f),
        (sales) {
          final counts = <String, int>{};
          for (final sale in sales) {
            for (final item in sale.items) {
              counts[item.productName] =
                  (counts[item.productName] ?? 0) + item.quantity;
            }
          }
          final sorted = Map.fromEntries(
            counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
          );
          final limited = Map.fromEntries(
            sorted.entries.take(limit),
          );
          return Right(limited);
        },
      );
    } catch (e) {
      return Left(DatabaseFailure('Failed to get top products: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> generateReceiptNumber() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM ${DatabaseHelper.tableSales}',
      );
      final count = (result.first['count'] as int?) ?? 0;
      final now = DateTime.now();
      final receiptNo =
          'RCP-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${(count + 1).toString().padLeft(4, '0')}';
      return Right(receiptNo);
    } catch (e) {
      return Left(DatabaseFailure('Failed to generate receipt number: $e'));
    }
  }
}
