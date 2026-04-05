

import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class InsufficientStockFailure extends Failure {
  final String productName;
  final int available;
  final int requested;

  const InsufficientStockFailure({
    required this.productName,
    required this.available,
    required this.requested,
  }) : super('Insufficient stock for $productName');

  @override
  List<Object> get props => [message, productName, available, requested];
}

class PdfGenerationFailure extends Failure {
  const PdfGenerationFailure(super.message);
}

class ScannerFailure extends Failure {
  const ScannerFailure(super.message);
}