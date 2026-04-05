import 'package:equatable/equatable.dart';
import 'package:phonestore_manager/domain/entities/product.dart';

enum InventoryFilter { all, phones, accessories, lowStock, outOfStock }

class InventoryState extends Equatable {
  final List<Product> allProducts;
  final List<Product> filteredProducts;
  final InventoryFilter activeFilter;
  final String searchQuery;
  final bool isLoading;
  final bool isDeleting;
  final String? errorMessage;
  final String? successMessage;

  const InventoryState({
    this.allProducts = const [],
    this.filteredProducts = const [],
    this.activeFilter = InventoryFilter.all,
    this.searchQuery = '',
    this.isLoading = false,
    this.isDeleting = false,
    this.errorMessage,
    this.successMessage,
  });

  InventoryState copyWith({
    List<Product>? allProducts,
    List<Product>? filteredProducts,
    InventoryFilter? activeFilter,
    String? searchQuery,
    bool? isLoading,
    bool? isDeleting,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return InventoryState(
      allProducts: allProducts ?? this.allProducts,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      activeFilter: activeFilter ?? this.activeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      isDeleting: isDeleting ?? this.isDeleting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
        allProducts,
        filteredProducts,
        activeFilter,
        searchQuery,
        isLoading,
        isDeleting,
        errorMessage,
        successMessage,
      ];
}
