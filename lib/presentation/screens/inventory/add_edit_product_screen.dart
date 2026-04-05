import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phonestore_manager/presentation/cubit/add_edit_product_cubit.dart';
import 'package:phonestore_manager/presentation/cubit/add_edit_product_state.dart';

import 'package:phonestore_manager/core/constants/app_constants.dart';
import 'package:phonestore_manager/core/di/injection.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';
import 'package:phonestore_manager/domain/usecases/product_usecases.dart';

@RoutePage()
class AddEditProductScreen extends StatelessWidget {
  final String? productId;
  const AddEditProductScreen({super.key, this.productId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddEditProductCubit(
        addProduct: getIt<AddProductUseCase>(),
        updateProduct: getIt<UpdateProductUseCase>(),
        getAllProducts: getIt<GetAllProductsUseCase>(),
      )..loadProduct(productId),
      child: _AddEditProductView(productId: productId),
    );
  }
}

class _AddEditProductView extends StatefulWidget {
  final String? productId;
  const _AddEditProductView({this.productId});

  @override
  State<_AddEditProductView> createState() => _AddEditProductViewState();
}

class _AddEditProductViewState extends State<_AddEditProductView> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _sellingPriceCtrl = TextEditingController();
  final _costPriceCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _thresholdCtrl = TextEditingController(text: '5');
  final _barcodeCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  String _selectedCategory = AppConstants.productCategories.first;
  String _selectedBrand = AppConstants.popularBrands.first;
  bool _formPopulated = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _sellingPriceCtrl.dispose();
    _costPriceCtrl.dispose();
    _quantityCtrl.dispose();
    _thresholdCtrl.dispose();
    _barcodeCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  void _populateForm(AddEditProductState state) {
    if (_formPopulated || !state.isEditMode || state.existingProduct == null) {
      return;
    }
    final p = state.existingProduct!;
    _nameCtrl.text = p.name;
    _brandCtrl.text = p.brand;
    _sellingPriceCtrl.text = p.sellingPrice.toString();
    _costPriceCtrl.text = p.costPrice.toString();
    _quantityCtrl.text = p.quantity.toString();
    _thresholdCtrl.text = p.lowStockThreshold.toString();
    _barcodeCtrl.text = p.barcode ?? '';
    _descriptionCtrl.text = p.description ?? '';

    if (AppConstants.productCategories.contains(p.category)) {
      _selectedCategory = p.category;
    }
    if (AppConstants.popularBrands.contains(p.brand)) {
      _selectedBrand = p.brand;
    } else {
      _selectedBrand = 'Other';
      _brandCtrl.text = p.brand;
    }

    setState(() => _formPopulated = true);
  }

  void _onSave(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<AddEditProductCubit>().saveProduct(
          name: _nameCtrl.text.trim(),
          category: _selectedCategory,
          brand: _selectedBrand == 'Other'
              ? _brandCtrl.text.trim()
              : _selectedBrand,
          sellingPrice: double.parse(_sellingPriceCtrl.text.trim()),
          costPrice: double.parse(_costPriceCtrl.text.trim()),
          quantity: int.parse(_quantityCtrl.text.trim()),
          lowStockThreshold: int.parse(_thresholdCtrl.text.trim()),
          barcode: _barcodeCtrl.text.trim().isEmpty
              ? null
              : _barcodeCtrl.text.trim(),
          description: _descriptionCtrl.text.trim().isEmpty
              ? null
              : _descriptionCtrl.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddEditProductCubit, AddEditProductState>(
      listener: (context, state) {
        _populateForm(state);
        if (state.scannedBarcode != null) {
          _barcodeCtrl.text = state.scannedBarcode!;
        }
        if (state.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.isEditMode
                    ? 'Product updated successfully'
                    : 'Product added successfully',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          context.router.pop();
        }
        if (state.errorMessage != null && !state.isLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isEdit = state.isEditMode;

        if (state.isScannerOpen) {
          return _BarcodeScannerOverlay(
            onScanned: (barcode) =>
                context.read<AddEditProductCubit>().onBarcodeScanned(barcode),
            onClose: () => context.read<AddEditProductCubit>().closeScanner(),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.surfaceVariant,
          body: Column(
            children: [
              // Header
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => context.router.pop(),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit ? 'Edit Product' : 'Add Product',
                          style: AppTextStyles.heading2,
                        ),
                        Text(
                          isEdit
                              ? 'Update product details'
                              : 'Register a new product to inventory',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                    const Spacer(),
                    OutlinedButton(
                      style: const ButtonStyle(
                          side: WidgetStatePropertyAll(
                              BorderSide(color: AppColors.error))),
                      onPressed: () => context.router.pop(),
                      child: const Text('Cancel X',
                          style: TextStyle(color: AppColors.error)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed:
                          state.isLoading ? null : () => _onSave(context),
                      icon: state.isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(isEdit ? 'Save Changes' : 'Add Product'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Form body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FormSection(
                              title: 'Basic Information',
                              children: [
                                _FormRow(children: [
                                  _FormField(
                                    label: 'Product Name',
                                    controller: _nameCtrl,
                                    hint: 'e.g. iPhone 15 Pro',
                                    validator: _required,
                                  ),
                                  _DropdownField(
                                    label: 'Category',
                                    value: _selectedCategory,
                                    items: AppConstants.productCategories,
                                    onChanged: (v) =>
                                        setState(() => _selectedCategory = v!),
                                  ),
                                ]),
                                const SizedBox(height: 16),
                                _FormRow(children: [
                                  _DropdownField(
                                    label: 'Brand',
                                    value: _selectedBrand,
                                    items: AppConstants.popularBrands,
                                    onChanged: (v) =>
                                        setState(() => _selectedBrand = v!),
                                  ),
                                  if (_selectedBrand == 'Other')
                                    _FormField(
                                      label: 'Custom Brand',
                                      controller: _brandCtrl,
                                      hint: 'Enter brand name',
                                      validator: _required,
                                    )
                                  else
                                    const Expanded(child: SizedBox()),
                                ]),
                                const SizedBox(height: 16),
                                _FormField(
                                  label: 'Description (optional)',
                                  controller: _descriptionCtrl,
                                  hint:
                                      'e.g. 256GB, Midnight Black, comes with charger',
                                  maxLines: 3,
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _FormSection(
                              title: 'Pricing',
                              children: [
                                _FormRow(children: [
                                  _FormField(
                                    label:
                                        'Cost Price (${AppConstants.currencySymbol})',
                                    controller: _costPriceCtrl,
                                    hint: '0.00',
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d*\.?\d{0,2}'),
                                      )
                                    ],
                                    validator: _requiredNumber,
                                  ),
                                  _FormField(
                                    label:
                                        'Selling Price (${AppConstants.currencySymbol})',
                                    controller: _sellingPriceCtrl,
                                    hint: '0.00',
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d*\.?\d{0,2}'),
                                      )
                                    ],
                                    validator: _requiredNumber,
                                  ),
                                ]),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _FormSection(
                              title: 'Stock',
                              children: [
                                _FormRow(children: [
                                  _FormField(
                                    label: 'Quantity in Stock',
                                    controller: _quantityCtrl,
                                    hint: '0',
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly
                                    ],
                                    validator: _requiredInt,
                                  ),
                                  _FormField(
                                    label: 'Low Stock Threshold',
                                    controller: _thresholdCtrl,
                                    hint: '5',
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly
                                    ],
                                    validator: _requiredInt,
                                  ),
                                ]),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _FormSection(
                              title: 'Barcode',
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _FormField(
                                        label: 'Barcode (optional)',
                                        controller: _barcodeCtrl,
                                        hint: 'Scan or enter manually',
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 24),
                                      child: ElevatedButton.icon(
                                        onPressed: () => context
                                            .read<AddEditProductCubit>()
                                            .toggleScanner(),
                                        icon: const Icon(
                                            Icons.qr_code_scanner_rounded,
                                            size: 18),
                                        label: const Text('Scan Barcode'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'This field is required' : null;

  String? _requiredNumber(String? v) {
    if (v == null || v.trim().isEmpty) return 'This field is required';
    if (double.tryParse(v.trim()) == null) return 'Enter a valid number';
    return null;
  }

  String? _requiredInt(String? v) {
    if (v == null || v.trim().isEmpty) return 'This field is required';
    if (int.tryParse(v.trim()) == null) return 'Enter a whole number';
    return null;
  }
}

// ─── Form Helpers ─────────────────────────────────────────────────────────────

class _FormSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _FormSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.heading3),
          const SizedBox(height: 4),
          const Divider(),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _FormRow extends StatelessWidget {
  final List<Widget> children;
  const _FormRow({required this.children});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children
          .expand((w) => [
                Expanded(child: w),
                if (w != children.last) const SizedBox(width: 16),
              ])
          .toList(),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final int maxLines;

  const _FormField({
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          maxLines: maxLines,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          items: items
              .map((item) => DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  ))
              .toList(),
          onChanged: onChanged,
          decoration: const InputDecoration(),
        ),
      ],
    );
  }
}

// ─── Barcode Scanner Overlay ──────────────────────────────────────────────────

class _BarcodeScannerOverlay extends StatefulWidget {
  final ValueChanged<String> onScanned;
  final VoidCallback onClose;

  const _BarcodeScannerOverlay({
    required this.onScanned,
    required this.onClose,
  });

  @override
  State<_BarcodeScannerOverlay> createState() => _BarcodeScannerOverlayState();
}

class _BarcodeScannerOverlayState extends State<_BarcodeScannerOverlay> {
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
          // Overlay UI
          SafeArea(
            child: Column(
              children: [
                // Top bar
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
                      const SizedBox(width: 8),
                      const Text(
                        'Scan Barcode',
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
                // Scan frame indicator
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
                  'Position the barcode within the frame',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontFamily: 'Inter',
                  ),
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
