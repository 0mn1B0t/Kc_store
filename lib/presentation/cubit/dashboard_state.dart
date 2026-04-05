
import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final int totalProducts;
  final int lowStockCount;
  final int outOfStockCount;
  final double todayRevenue;
  final double monthRevenue;
  final int todaySalesCount;
  final List<LowStockItem> lowStockItems;

  const DashboardStats({
    required this.totalProducts,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.todayRevenue,
    required this.monthRevenue,
    required this.todaySalesCount,
    required this.lowStockItems,
  });

  @override
  List<Object?> get props => [
        totalProducts,
        lowStockCount,
        outOfStockCount,
        todayRevenue,
        monthRevenue,
        todaySalesCount,
        lowStockItems,
      ];
}

class LowStockItem extends Equatable {
  final String id;
  final String name;
  final String brand;
  final String category;
  final int quantity;
  final int threshold;

  const LowStockItem({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.quantity,
    required this.threshold,
  });

  @override
  List<Object?> get props => [id, name, brand, category, quantity, threshold];
}

abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final DashboardStats stats;
  const DashboardLoaded(this.stats);

  @override
  List<Object?> get props => [stats];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}