import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:phonestore_manager/core/di/injection.dart';
import 'package:phonestore_manager/core/router/app_router.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';
import 'package:phonestore_manager/domain/entities/product.dart';
import 'package:phonestore_manager/domain/usecases/product_usecases.dart';
import 'package:phonestore_manager/presentation/cubit/inventory_cubit.dart';
import 'package:phonestore_manager/presentation/cubit/inventory_state.dart';
import 'package:phonestore_manager/presentation/widgets/app_card.dart';
import 'package:phonestore_manager/presentation/widgets/empty_state.dart';
import 'package:phonestore_manager/core/constants/app_constants.dart';

@RoutePage()
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InventoryCubit(
        getAllProducts: getIt<GetAllProductsUseCase>(),
        deleteProduct: getIt<DeleteProductUseCase>(),
        searchProducts: getIt<SearchProductsUseCase>(),
      )..loadProducts(),
      child: const _InventoryView(),
    );
  }
}

class _InventoryView extends StatelessWidget {
  const _InventoryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      body: BlocConsumer<InventoryCubit, InventoryState>(
        listenWhen: (prev, curr) =>
            curr.errorMessage != null || curr.successMessage != null,
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.error,
              ),
            );
            context.read<InventoryCubit>().clearMessages();
          }
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: AppColors.success,
              ),
            );
            context.read<InventoryCubit>().clearMessages();
          }
        },
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InventoryHeader(state: state),
              const Divider(height: 1),
              _SearchAndFilterBar(state: state),
              const Divider(height: 1),
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state.filteredProducts.isEmpty
                        ? EmptyState(
                            icon: Icons.inventory_2_outlined,
                            title: state.searchQuery.isNotEmpty
                                ? 'No results found'
                                : 'No products yet',
                            subtitle: state.searchQuery.isNotEmpty
                                ? 'Try a different search term or filter'
                                : 'Add your first product to get started',
                            actionLabel: state.searchQuery.isEmpty
                                ? 'Add Product'
                                : null,
                            onAction: state.searchQuery.isEmpty
                                ? () =>
                                    context.router.push(AddEditProductRoute())
                                : null,
                          )
                        : _ProductTable(products: state.filteredProducts),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _InventoryHeader extends StatelessWidget {
  final InventoryState state;
  const _InventoryHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Inventory', style: AppTextStyles.heading2),
              Text(
                '${state.allProducts.length} products total',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: () => context.read<InventoryCubit>().refresh(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Refresh'),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: () => context.router.push(AddEditProductRoute()).then(
                  (_) => context.read<InventoryCubit>().refresh(),
                ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add Product'),
          ),
        ],
      ),
    );
  }
}

// ─── Search & Filter ──────────────────────────────────────────────────────────

class _SearchAndFilterBar extends StatelessWidget {
  final InventoryState state;
  const _SearchAndFilterBar({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          // Search field
          SizedBox(
            width: 300,
            child: TextField(
              onChanged: context.read<InventoryCubit>().onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search by name, brand or barcode…',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Filter chips
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: InventoryFilter.values.map((filter) {
                  final isSelected = state.activeFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(_filterLabel(filter)),
                      selected: isSelected,
                      onSelected: (_) => context
                          .read<InventoryCubit>()
                          .onFilterChanged(filter),
                      selectedColor: AppColors.primary.withOpacity(0.12),
                      checkmarkColor: AppColors.primary,
                      labelStyle: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _filterLabel(InventoryFilter filter) {
    return switch (filter) {
      InventoryFilter.all => 'All',
      InventoryFilter.phones => 'Phones',
      InventoryFilter.accessories => 'Accessories',
      InventoryFilter.lowStock => 'Low Stock',
      InventoryFilter.outOfStock => 'Out of Stock',
    };
  }
}

// ─── Product Table ────────────────────────────────────────────────────────────

class _ProductTable extends StatelessWidget {
  final List<Product> products;
  const _ProductTable({required this.products});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            // Table header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: const Row(
                children: [
                  _TH(label: 'Product', flex: 3),
                  _TH(label: 'Category'),
                  _TH(label: 'Barcode'),
                  _TH(label: 'Cost Price', align: TextAlign.right),
                  _TH(label: 'Selling Price', align: TextAlign.right),
                  _TH(label: 'Stock', align: TextAlign.center),
                  _TH(label: 'Status', align: TextAlign.center),
                  SizedBox(width: 80), // actions column
                ],
              ),
            ),
            const Divider(height: 1),
            // Table rows
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 20, endIndent: 20),
              itemBuilder: (context, index) {
                final product = products[index];
                return _ProductRow(
                  product: product,
                  currencySymbol: currency,
                  formatter: fmt,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TH extends StatelessWidget {
  final String label;
  final int flex;
  final TextAlign align;

  const _TH({
    required this.label,
    this.flex = 2,
    this.align = TextAlign.left,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label.toUpperCase(),
        textAlign: align,
        style: AppTextStyles.label,
      ),
    );
  }
}

// ─── Product Row ──────────────────────────────────────────────────────────────

class _ProductRow extends StatelessWidget {
  final Product product;
  final String currencySymbol;
  final NumberFormat formatter;

  const _ProductRow({
    required this.product,
    required this.currencySymbol,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.router
          .push(AddEditProductRoute(productId: product.id))
          .then((_) => context.read<InventoryCubit>().refresh()),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            // Product name + brand
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: product.category.toLowerCase() == 'phone'
                          ? AppColors.phoneChip
                          : AppColors.accessoryChip,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      product.category.toLowerCase() == 'phone'
                          ? Icons.phone_android_rounded
                          : Icons.headphones_rounded,
                      size: 18,
                      color: product.category.toLowerCase() == 'phone'
                          ? AppColors.phoneChipText
                          : AppColors.accessoryChipText,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          product.brand,
                          style: AppTextStyles.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Category
            Expanded(
              flex: 2,
              child: Text(product.category, style: AppTextStyles.bodyMedium),
            ),
            // Barcode
            Expanded(
              flex: 2,
              child: Text(
                product.barcode ?? '—',
                style: AppTextStyles.bodySmall.copyWith(
                  fontFamily: 'monospace',
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Cost price
            Expanded(
              flex: 2,
              child: Text(
                '$currencySymbol${formatter.format(product.costPrice)}',
                textAlign: TextAlign.right,
                style: AppTextStyles.bodyMedium,
              ),
            ),
            // Selling price
            Expanded(
              flex: 2,
              child: Text(
                '$currencySymbol${formatter.format(product.sellingPrice)}',
                textAlign: TextAlign.right,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            // Stock qty
            Expanded(
              flex: 2,
              child: Text(
                product.quantity.toString(),
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: product.isOutOfStock
                      ? AppColors.error
                      : product.isLowStock
                          ? AppColors.warning
                          : AppColors.textPrimary,
                ),
              ),
            ),
            // Status badge
            Expanded(
              flex: 2,
              child: Center(
                child: StatusBadge(
                  label: product.isOutOfStock
                      ? 'Out of stock'
                      : product.isLowStock
                          ? 'Low stock'
                          : 'In stock',
                  type: product.isOutOfStock
                      ? BadgeType.error
                      : product.isLowStock
                          ? BadgeType.warning
                          : BadgeType.success,
                ),
              ),
            ),
            // Actions
            SizedBox(
              width: 80,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    tooltip: 'Edit',
                    color: AppColors.textSecondary,
                    onPressed: () => context.router
                        .push(AddEditProductRoute(productId: product.id))
                        .then((_) => context.read<InventoryCubit>().refresh()),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    tooltip: 'Delete',
                    color: AppColors.error,
                    onPressed: () => _confirmDelete(context, product),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text(
          'Are you sure you want to delete "${product.brand} ${product.name}"? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<InventoryCubit>().deleteProduct(product.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
