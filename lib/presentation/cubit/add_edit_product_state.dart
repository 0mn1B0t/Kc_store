import 'package:equatable/equatable.dart';
import 'package:phonestore_manager/domain/entities/product.dart';

enum AddEditProductStatus { initial, loading, success, error }

class AddEditProductState extends Equatable {
  final AddEditProductStatus status;
  final Product? existingProduct; // null = add mode
  final bool isEditMode;
  final String? errorMessage;
  final String? scannedBarcode;
  final bool isScannerOpen;

  const AddEditProductState({
    this.status = AddEditProductStatus.initial,
    this.existingProduct,
    this.isEditMode = false,
    this.errorMessage,
    this.scannedBarcode,
    this.isScannerOpen = false,
  });

  bool get isLoading => status == AddEditProductStatus.loading;
  bool get isSuccess => status == AddEditProductStatus.success;

  AddEditProductState copyWith({
    AddEditProductStatus? status,
    Product? existingProduct,
    bool? isEditMode,
    String? errorMessage,
    String? scannedBarcode,
    bool? isScannerOpen,
    bool clearError = false,
    bool clearBarcode = false,
  }) {
    return AddEditProductState(
      status: status ?? this.status,
      existingProduct: existingProduct ?? this.existingProduct,
      isEditMode: isEditMode ?? this.isEditMode,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      scannedBarcode:
          clearBarcode ? null : scannedBarcode ?? this.scannedBarcode,
      isScannerOpen: isScannerOpen ?? this.isScannerOpen,
    );
  }

  @override
  List<Object?> get props => [
        status,
        existingProduct,
        isEditMode,
        errorMessage,
        scannedBarcode,
        isScannerOpen,
      ];
}
