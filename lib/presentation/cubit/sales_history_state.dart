import 'package:equatable/equatable.dart';
import 'package:phonestore_manager/domain/entities/sale.dart';

enum HistoryDateFilter { today, thisWeek, thisMonth, allTime, custom }

class SalesHistoryState extends Equatable {
  final List<Sale> allSales;
  final List<Sale> filteredSales;
  final HistoryDateFilter activeDateFilter;
  final DateTime? customFrom;
  final DateTime? customTo;
  final String searchQuery;
  final bool isLoading;
  final String? errorMessage;

  const SalesHistoryState({
    this.allSales = const [],
    this.filteredSales = const [],
    this.activeDateFilter = HistoryDateFilter.allTime,
    this.customFrom,
    this.customTo,
    this.searchQuery = '',
    this.isLoading = false,
    this.errorMessage,
  });

  double get totalRevenue =>
      filteredSales.fold(0.0, (sum, s) => sum + s.totalAmount);

  SalesHistoryState copyWith({
    List<Sale>? allSales,
    List<Sale>? filteredSales,
    HistoryDateFilter? activeDateFilter,
    DateTime? customFrom,
    DateTime? customTo,
    String? searchQuery,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SalesHistoryState(
      allSales: allSales ?? this.allSales,
      filteredSales: filteredSales ?? this.filteredSales,
      activeDateFilter: activeDateFilter ?? this.activeDateFilter,
      customFrom: customFrom ?? this.customFrom,
      customTo: customTo ?? this.customTo,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        allSales,
        filteredSales,
        activeDateFilter,
        customFrom,
        customTo,
        searchQuery,
        isLoading,
        errorMessage,
      ];
}
