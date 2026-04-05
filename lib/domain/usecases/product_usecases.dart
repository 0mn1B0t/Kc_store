import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:phonestore_manager/domain/entities/product.dart';
import 'package:phonestore_manager/domain/failures/failures.dart';
import 'package:phonestore_manager/domain/repositories/product_repository.dart';

@lazySingleton
class GetAllProductsUseCase {
  final ProductRepository repository;
  GetAllProductsUseCase(this.repository);
  Future<Either<Failure, List<Product>>> call() => repository.getAllProducts();
}

@lazySingleton
class GetProductByBarcodeUseCase {
  final ProductRepository repository;
  GetProductByBarcodeUseCase(this.repository);
  Future<Either<Failure, Product>> call(String barcode) =>
      repository.getProductByBarcode(barcode);
}

@lazySingleton
class GetLowStockProductsUseCase {
  final ProductRepository repository;
  GetLowStockProductsUseCase(this.repository);
  Future<Either<Failure, List<Product>>> call() =>
      repository.getLowStockProducts();
}

@lazySingleton
class SearchProductsUseCase {
  final ProductRepository repository;
  SearchProductsUseCase(this.repository);
  Future<Either<Failure, List<Product>>> call(String query) =>
      repository.searchProducts(query);
}

@lazySingleton
class AddProductUseCase {
  final ProductRepository repository;
  AddProductUseCase(this.repository);
  Future<Either<Failure, Unit>> call(Product product) =>
      repository.addProduct(product);
}

@lazySingleton
class UpdateProductUseCase {
  final ProductRepository repository;
  UpdateProductUseCase(this.repository);
  Future<Either<Failure, Unit>> call(Product product) =>
      repository.updateProduct(product);
}

@lazySingleton
class DeleteProductUseCase {
  final ProductRepository repository;
  DeleteProductUseCase(this.repository);
  Future<Either<Failure, Unit>> call(String id) => repository.deleteProduct(id);
}

@lazySingleton
class UpdateStockUseCase {
  final ProductRepository repository;
  UpdateStockUseCase(this.repository);
  Future<Either<Failure, Unit>> call(String id, int newQuantity) =>
      repository.updateStock(id, newQuantity);
}
