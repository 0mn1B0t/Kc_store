import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:phonestore_manager/domain/entities/sale.dart';
import 'package:phonestore_manager/domain/usecases/sale_usecases.dart';
import 'sales_history_state.dart';

@injectable
class SalesHistoryCubit extends Cubit<SalesHistoryState> {
  final GetAllSalesUseCase _getAllSales;

  SalesHistoryCubit({required GetAllSalesUseCase getAllSales})
      : _getAllSales = getAllSales,
        super(const SalesHistoryState());

  Future<void> loadSales() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await _getAllSales();
    result.fold(
      (f) => emit(state.copyWith(isLoading: false, errorMessage: f.message)),
      (sales) {
        final filtered = _applyFilters(
          sales,
          state.activeDateFilter,
          state.searchQuery,
          state.customFrom,
          state.customTo,
        );
        emit(state.copyWith(
          isLoading: false,
          allSales: sales,
          filteredSales: filtered,
        ));
      },
    );
  }

  void onDateFilterChanged(HistoryDateFilter filter) {
    final filtered = _applyFilters(
      state.allSales,
      filter,
      state.searchQuery,
      null,
      null,
    );
    emit(state.copyWith(
      activeDateFilter: filter,
      filteredSales: filtered,
      customFrom: null,
      customTo: null,
    ));
  }

  void onCustomDateRange(DateTime from, DateTime to) {
    final filtered = _applyFilters(
      state.allSales,
      HistoryDateFilter.custom,
      state.searchQuery,
      from,
      to,
    );
    emit(state.copyWith(
      activeDateFilter: HistoryDateFilter.custom,
      customFrom: from,
      customTo: to,
      filteredSales: filtered,
    ));
  }

  void onSearchChanged(String query) {
    final filtered = _applyFilters(
      state.allSales,
      state.activeDateFilter,
      query,
      state.customFrom,
      state.customTo,
    );
    emit(state.copyWith(searchQuery: query, filteredSales: filtered));
  }

  Future<void> refresh() => loadSales();

  List<Sale> _applyFilters(
    List<Sale> sales,
    HistoryDateFilter filter,
    String query,
    DateTime? customFrom,
    DateTime? customTo,
  ) {
    final now = DateTime.now();
    var result = sales;

    switch (filter) {
      case HistoryDateFilter.today:
        final start = DateTime(now.year, now.month, now.day);
        result = result.where((s) => s.createdAt.isAfter(start)).toList();
        break;
      case HistoryDateFilter.thisWeek:
        final start = now.subtract(Duration(days: now.weekday - 1));
        final weekStart = DateTime(start.year, start.month, start.day);
        result = result.where((s) => s.createdAt.isAfter(weekStart)).toList();
        break;
      case HistoryDateFilter.thisMonth:
        final start = DateTime(now.year, now.month, 1);
        result = result.where((s) => s.createdAt.isAfter(start)).toList();
        break;
      case HistoryDateFilter.allTime:
        break;
      case HistoryDateFilter.custom:
        if (customFrom != null && customTo != null) {
          final to = customTo.add(const Duration(days: 1));
          result = result
              .where((s) =>
                  s.createdAt.isAfter(customFrom) && s.createdAt.isBefore(to))
              .toList();
        }
        break;
    }

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result
          .where((s) =>
              s.customerName.toLowerCase().contains(q) ||
              s.customerPhone.contains(q) ||
              s.receiptNumber.toLowerCase().contains(q))
          .toList();
    }

    return result;
  }
}
