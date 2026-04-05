import 'package:equatable/equatable.dart';

enum ReportsPeriod { thisWeek, thisMonth, last3Months, thisYear }

class DailyRevenue extends Equatable {
  final DateTime date;
  final double amount;
  const DailyRevenue({required this.date, required this.amount});

  @override
  List<Object?> get props => [date, amount];
}

class TopProduct extends Equatable {
  final String name;
  final int unitsSold;
  const TopProduct({required this.name, required this.unitsSold});

  @override
  List<Object?> get props => [name, unitsSold];
}

class ReportsState extends Equatable {
  final ReportsPeriod period;
  final bool isLoading;
  final String? errorMessage;

  // Computed data
  final double totalRevenue;
  final double totalCost;
  final int totalTransactions;
  final int totalUnitsSold;
  final List<DailyRevenue> revenueOverTime;
  final List<TopProduct> topProducts;
  final Map<String, double> revenueByCategory;

  const ReportsState({
    this.period = ReportsPeriod.thisMonth,
    this.isLoading = false,
    this.errorMessage,
    this.totalRevenue = 0,
    this.totalCost = 0,
    this.totalTransactions = 0,
    this.totalUnitsSold = 0,
    this.revenueOverTime = const [],
    this.topProducts = const [],
    this.revenueByCategory = const {},
  });

  double get grossProfit => totalRevenue - totalCost;
  double get profitMargin =>
      totalRevenue == 0 ? 0 : (grossProfit / totalRevenue) * 100;

  ReportsState copyWith({
    ReportsPeriod? period,
    bool? isLoading,
    String? errorMessage,
    double? totalRevenue,
    double? totalCost,
    int? totalTransactions,
    int? totalUnitsSold,
    List<DailyRevenue>? revenueOverTime,
    List<TopProduct>? topProducts,
    Map<String, double>? revenueByCategory,
    bool clearError = false,
  }) {
    return ReportsState(
      period: period ?? this.period,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      totalCost: totalCost ?? this.totalCost,
      totalTransactions: totalTransactions ?? this.totalTransactions,
      totalUnitsSold: totalUnitsSold ?? this.totalUnitsSold,
      revenueOverTime: revenueOverTime ?? this.revenueOverTime,
      topProducts: topProducts ?? this.topProducts,
      revenueByCategory: revenueByCategory ?? this.revenueByCategory,
    );
  }

  @override
  List<Object?> get props => [
        period,
        isLoading,
        errorMessage,
        totalRevenue,
        totalCost,
        totalTransactions,
        totalUnitsSold,
        revenueOverTime,
        topProducts,
        revenueByCategory,
      ];
}
