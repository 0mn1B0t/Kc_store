import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:sqflite/sqflite.dart';
import 'package:phonestore_manager/core/database/database_helper.dart';
import 'package:phonestore_manager/domain/entities/product.dart';
import 'package:phonestore_manager/domain/failures/failures.dart';
import 'package:phonestore_manager/domain/repositories/product_repository.dart';
import 'package:phonestore_manager/data/models/product_model.dart';

@LazySingleton(as: ProductRepository)
class ProductRepositoryImpl implements ProductRepository {
  final DatabaseHelper _dbHelper;

  ProductRepositoryImpl(this._dbHelper);

  Future<bool> _tableExists(Database db, String table) async {
    final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [table]);
    return result.isNotEmpty;
  }

  @override
  Future<Either<Failure, List<Product>>> getAllProducts() async {
    try {
      final db = await _dbHelper.database;
      if (!await _tableExists(db, DatabaseHelper.tableProducts)) {
        return const Left(DatabaseFailure('Products table does not exist.'));
      }

      final maps = await db.query(
        DatabaseHelper.tableProducts,
        orderBy: 'name ASC',
      );
      return Right(maps.map(ProductModel.fromMap).toList());
    } catch (e, st) {
      return Left(DatabaseFailure('Failed to fetch products: $e\n$st'));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(String id) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        DatabaseHelper.tableProducts,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return const Left(NotFoundFailure('Product not found'));
      return Right(ProductModel.fromMap(maps.first));
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch product: $e'));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductByBarcode(String barcode) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        DatabaseHelper.tableProducts,
        where: 'barcode = ?',
        whereArgs: [barcode],
      );
      if (maps.isEmpty) {
        return const Left(NotFoundFailure('No product found for this barcode'));
      }
      return Right(ProductModel.fromMap(maps.first));
    } catch (e) {
      return Left(DatabaseFailure('Barcode lookup failed: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getLowStockProducts() async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.rawQuery(
        'SELECT * FROM ${DatabaseHelper.tableProducts} '
        'WHERE quantity <= low_stock_threshold ORDER BY quantity ASC',
      );
      return Right(maps.map(ProductModel.fromMap).toList());
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch low stock products: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts(String query) async {
    try {
      final db = await _dbHelper.database;
      final like = '%$query%';
      final maps = await db.query(
        DatabaseHelper.tableProducts,
        where: 'name LIKE ? OR brand LIKE ? OR barcode LIKE ?',
        whereArgs: [like, like, like],
        orderBy: 'name ASC',
      );
      return Right(maps.map(ProductModel.fromMap).toList());
    } catch (e) {
      return Left(DatabaseFailure('Search failed: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getProductsByCategory(
      String category) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        DatabaseHelper.tableProducts,
        where: 'category = ?',
        whereArgs: [category],
        orderBy: 'name ASC',
      );
      return Right(maps.map(ProductModel.fromMap).toList());
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch by category: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> addProduct(Product product) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        DatabaseHelper.tableProducts,
        ProductModel.fromEntity(product).toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure('Failed to add product: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateProduct(Product product) async {
    try {
      final db = await _dbHelper.database;
      final count = await db.update(
        DatabaseHelper.tableProducts,
        ProductModel.fromEntity(product).toMap(),
        where: 'id = ?',
        whereArgs: [product.id],
      );
      if (count == 0) return const Left(NotFoundFailure('Product not found'));
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update product: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProduct(String id) async {
    try {
      final db = await _dbHelper.database;
      final count = await db.delete(
        DatabaseHelper.tableProducts,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (count == 0) return const Left(NotFoundFailure('Product not found'));
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete product: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateStock(String id, int newQuantity) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        DatabaseHelper.tableProducts,
        {
          'quantity': newQuantity,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update stock: $e'));
    }
  }
}
