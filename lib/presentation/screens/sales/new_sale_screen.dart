import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:phonestore_manager/core/constants/app_constants.dart';
import 'package:phonestore_manager/core/di/injection.dart';
import 'package:phonestore_manager/core/router/app_router.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';
import 'package:phonestore_manager/domain/entities/product.dart';
import 'package:phonestore_manager/domain/usecases/product_usecases.dart';
import 'package:phonestore_manager/domain/usecases/sale_usecases.dart';
import 'package:phonestore_manager/presentation/cubit/new_sale_cubit.dart';
import 'package:phonestore_manager/presentation/cubit/new_sale_state.dart';
import 'package:phonestore_manager/presentation/widgets/app_card.dart';
import 'package:phonestore_manager/presentation/widgets/empty_state.dart';


@RoutePage()
class NewSaleScreen extends StatelessWidget {
  const NewSaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NewSaleCubit(
        getAllProducts: getIt<GetAllProductsUseCase>(),
        getProductByBarcode: getIt<GetProductByBarcodeUseCase>(),
        recordSale: getIt<RecordSaleUseCase>(),
        generateReceiptNumber: getIt<GenerateReceiptNumberUseCase>(),
      )..loadProducts(),
      child: const _NewSaleView(),
    );
  }
}

class _NewSaleView extends StatelessWidget {
  const _NewSaleView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewSaleCubit, NewSaleState>(
      listenWhen: (p, c) =>
          c.status == NewSaleStatus.success ||
          (c.errorMessage != null && p.errorMessage != c.errorMessage),
      listener: (context, state) {
        if (state.status == NewSaleStatus.success &&
            state.completedSale != null) {
          context.router.replace(
            ReceiptRoute(
                saleId: state.completedSale!.id, sale: state.completedSale),
          );
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state.isScannerOpen) {
          return _BarcodeScannerView(
            onScanned: (b) => context.read<NewSaleCubit>().onBarcodeScanned(b),
            onClose: () => context.read<NewSaleCubit>().closeScanner(),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.surfaceVariant,
          body: Column(
            children: [
              _SaleHeader(state: state),
              const Divider(height: 1),
              Expanded(
                child: state.status == NewSaleStatus.loadingProducts
                    ? const Center(child: CircularProgressIndicator())
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left: product picker
                          Expanded(
                            flex: 3,
                            child: _ProductPicker(state: state),
                          ),
                          Container(width: 1, color: AppColors.border),
                          // Right: cart + customer
                          SizedBox(
                            width: 400,
                            child: _CartPanel(state: state),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _SaleHeader extends StatelessWidget {
  final NewSaleState state;
  const _SaleHeader({required this.state});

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
              const Text('New Sale', style: AppTextStyles.heading2),
              Text(
                '${state.totalItems} item${state.totalItems == 1 ? '' : 's'} in cart',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed:
                state.cartItems.isEmpty ? null : () => _confirmClear(context),
            icon: const Icon(Icons.delete_sweep_rounded, size: 18),
            label: const Text('Clear Cart'),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: () => context.read<NewSaleCubit>().toggleScanner(),
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
            label: const Text('Scan Item'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Remove all items from the cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<NewSaleCubit>().clearCart();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

// ─── Product Picker ───────────────────────────────────────────────────────────

class _ProductPicker extends StatelessWidget {
  final NewSaleState state;
  const _ProductPicker({required this.state});

  @override
  Widget build(BuildContext context) {
    final products = state.filteredProducts;

    return Column(
      children: [
        // Search bar
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: context.read<NewSaleCubit>().onProductSearchChanged,
            decoration: const InputDecoration(
              hintText: 'Search products…',
              prefixIcon: Icon(Icons.search_rounded, size: 20),
              isDense: true,
            ),
          ),
        ),
        const Divider(height: 1),
        // Product grid
        Expanded(
          child: products.isEmpty
              ? const EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'No products found',
                  subtitle: 'Try a different search term',
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final inCart = state.cartItems
                        .where((i) => i.product.id == product.id)
                        .firstOrNull;
                    return _ProductCard(
                      product: product,
                      cartQuantity: inCart?.quantity ?? 0,
                      onAdd: () =>
                          context.read<NewSaleCubit>().addToCart(product),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final int cartQuantity;
  final VoidCallback onAdd;

  const _ProductCard({
    required this.product,
    required this.cartQuantity,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');
    final isPhone = product.category.toLowerCase() == 'phone';
    final isMaxed = cartQuantity >= product.quantity;

    return AppCard(
      onTap: isMaxed ? null : onAdd,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + qty badge
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color:
                      isPhone ? AppColors.phoneChip : AppColors.accessoryChip,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isPhone
                      ? Icons.phone_android_rounded
                      : Icons.headphones_rounded,
                  size: 20,
                  color: isPhone
                      ? AppColors.phoneChipText
                      : AppColors.accessoryChipText,
                ),
              ),
              const Spacer(),
              if (cartQuantity > 0)
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Center(
                    child: Text(
                      cartQuantity.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // Brand
          Text(
            product.brand,
            style: AppTextStyles.bodySmall,
            overflow: TextOverflow.ellipsis,
          ),
          // Name
          Text(
            product.name,
            style:
                AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          // Price + stock
          Text(
            '$currency${fmt.format(product.sellingPrice)}',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              StatusBadge(
                label: product.isLowStock ? 'Low stock' : 'In stock',
                type:
                    product.isLowStock ? BadgeType.warning : BadgeType.success,
              ),
              const Spacer(),
              Text(
                '${product.quantity} left',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Add button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isMaxed ? null : onAdd,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 8),
                textStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(isMaxed ? 'Max qty' : '+ Add'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Cart Panel ───────────────────────────────────────────────────────────────

class _CartPanel extends StatelessWidget {
  final NewSaleState state;
  const _CartPanel({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Cart', style: AppTextStyles.heading3),
                const SizedBox(height: 12),
                if (state.cartItems.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.shopping_cart_outlined,
                            color: AppColors.textTertiary,
                            size: 36,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Cart is empty',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const Text(
                            'Add products from the left',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  _CartItemsList(items: state.cartItems),
                const SizedBox(height: 20),
                // Customer Details section
                _CustomerDetailsForm(),
                const SizedBox(height: 20),
                // Order summary
                if (state.cartItems.isNotEmpty) _OrderSummary(state: state),
              ],
            ),
          ),
        ),
        // Sticky checkout button
        _CheckoutBar(state: state),
      ],
    );
  }
}

// ─── Cart Items List ──────────────────────────────────────────────────────────

class _CartItemsList extends StatelessWidget {
  final List<CartItem> items;
  const _CartItemsList({required this.items});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) =>
            const Divider(height: 1, indent: 16, endIndent: 16),
        itemBuilder: (context, index) {
          final item = items[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Name + brand
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.name,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '$currency${fmt.format(item.product.sellingPrice)} each',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                // Qty stepper
                _QtyStepper(
                  quantity: item.quantity,
                  max: item.product.quantity,
                  onChanged: (q) => context
                      .read<NewSaleCubit>()
                      .updateCartQuantity(item.product.id, q),
                  onRemove: () => context
                      .read<NewSaleCubit>()
                      .removeFromCart(item.product.id),
                ),
                const SizedBox(width: 12),
                // Subtotal
                SizedBox(
                  width: 80,
                  child: Text(
                    '$currency${fmt.format(item.subtotal)}',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  final int quantity;
  final int max;
  final ValueChanged<int> onChanged;
  final VoidCallback onRemove;

  const _QtyStepper({
    required this.quantity,
    required this.max,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepBtn(
          icon: quantity == 1
              ? Icons.delete_outline_rounded
              : Icons.remove_rounded,
          color: quantity == 1 ? AppColors.error : AppColors.textSecondary,
          onTap: () => quantity == 1 ? onRemove() : onChanged(quantity - 1),
        ),
        Container(
          width: 36,
          height: 32,
          alignment: Alignment.center,
          child: Text(
            quantity.toString(),
            style:
                AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        _StepBtn(
          icon: Icons.add_rounded,
          color: quantity >= max
              ? AppColors.textTertiary
              : AppColors.textSecondary,
          onTap: quantity >= max ? null : () => onChanged(quantity + 1),
        ),
      ],
    );
  }
}

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _StepBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

// ─── Customer Details Form ────────────────────────────────────────────────────

class _CustomerDetailsForm extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Customer Details', style: AppTextStyles.heading3),
          const SizedBox(height: 14),
          // Customer name
          const Text('Full Name', style: AppTextStyles.label),
          const SizedBox(height: 6),
          TextField(
            onChanged: context.read<NewSaleCubit>().onCustomerNameChanged,
            decoration: const InputDecoration(
              hintText: 'e.g. Amaka Johnson',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 18),
              isDense: true,
            ),
          ),
          const SizedBox(height: 14),
          // Phone number
          const Text('Phone Number', style: AppTextStyles.label),
          const SizedBox(height: 6),
          TextField(
            onChanged: context.read<NewSaleCubit>().onCustomerPhoneChanged,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
            ],
            decoration: const InputDecoration(
              hintText: 'e.g. 0801 234 5678',
              prefixIcon: Icon(Icons.phone_outlined, size: 18),
              isDense: true,
            ),
          ),
          const SizedBox(height: 14),
          // Notes
          const Text('Notes (optional)', style: AppTextStyles.label),
          const SizedBox(height: 6),
          TextField(
            onChanged: context.read<NewSaleCubit>().onNotesChanged,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: 'e.g. Customer picked up in store',
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Order Summary ────────────────────────────────────────────────────────────

class _OrderSummary extends StatelessWidget {
  final NewSaleState state;
  const _OrderSummary({required this.state});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');
    final cubit = context.read<NewSaleCubit>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Order Summary', style: AppTextStyles.heading3),
          const SizedBox(height: 14),
          _SummaryRow(
            label: 'Subtotal',
            value: '$currency${fmt.format(state.cartSubtotal)}',
          ),
          const SizedBox(height: 8),
          // Discount row
          Row(
            children: [
              const Text('Discount', style: AppTextStyles.bodyMedium),
              const Spacer(),
              SizedBox(
                width: 110,
                child: TextField(
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  textAlign: TextAlign.right,
                  onChanged: (v) {
                    final d = double.tryParse(v) ?? 0;
                    cubit.onDiscountChanged(d);
                  },
                  decoration: const InputDecoration(
                    hintText: '0.00',
                    prefixText: '$currency ',
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Total',
            value: '$currency${fmt.format(state.totalAmount)}',
            isTotal: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: isTotal
              ? AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700)
              : AppTextStyles.bodyMedium,
        ),
        const Spacer(),
        Text(
          value,
          style: isTotal
              ? AppTextStyles.heading3.copyWith(color: AppColors.primary)
              : AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

// ─── Checkout Bar ─────────────────────────────────────────────────────────────

class _CheckoutBar extends StatelessWidget {
  final NewSaleState state;
  const _CheckoutBar({required this.state});

  @override
  Widget build(BuildContext context) {
    const currency = AppConstants.currencySymbol;
    final fmt = NumberFormat('#,##0.00');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          if (!state.canSubmit && state.cartItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Please enter customer name and phone to proceed',
                style:
                    AppTextStyles.bodySmall.copyWith(color: AppColors.warning),
                textAlign: TextAlign.center,
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: state.canSubmit
                  ? () => context.read<NewSaleCubit>().submitSale()
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: state.status == NewSaleStatus.submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      state.cartItems.isEmpty
                          ? 'Add items to cart'
                          : 'Complete Sale · $currency${fmt.format(state.totalAmount)}',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Barcode Scanner ──────────────────────────────────────────────────────────

class _BarcodeScannerView extends StatefulWidget {
  final ValueChanged<String> onScanned;
  final VoidCallback onClose;

  const _BarcodeScannerView({
    required this.onScanned,
    required this.onClose,
  });

  @override
  State<_BarcodeScannerView> createState() => _BarcodeScannerViewState();
}

class _BarcodeScannerViewState extends State<_BarcodeScannerView> {
  bool _scanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (_scanned) return;
              final barcode = capture.barcodes.firstOrNull?.rawValue;
              if (barcode != null && barcode.isNotEmpty) {
                setState(() => _scanned = true);
                widget.onScanned(barcode);
              }
            },
          ),
          SafeArea(
            child: Column(
              children: [
                Container(
                  color: Colors.black54,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.white),
                        onPressed: widget.onClose,
                      ),
                      const Text(
                        'Scan Item Barcode',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  width: 260,
                  height: 120,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary, width: 2.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Point at a product barcode to add it to the cart',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 14, fontFamily: 'Inter'),
                ),
                const Spacer(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
