import 'package:equatable/equatable.dart';

enum AuthStatus { checking, settingPin, enteringPin, error, authenticated }

class AuthState extends Equatable {
  final AuthStatus status;
  final String pin; // current pin input
  final String confirmPin; // used when setting new PIN
  final String? errorMessage;
  final bool obscurePin;

  const AuthState({
    this.status = AuthStatus.checking,
    this.pin = '',
    this.confirmPin = '',
    this.errorMessage,
    this.obscurePin = true,
  });

  bool get isSettingPin => status == AuthStatus.settingPin;
  bool get isConfirmStep => isSettingPin && pin.length == 4;

  AuthState copyWith({
    AuthStatus? status,
    String? pin,
    String? confirmPin,
    String? errorMessage,
    bool? obscurePin,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      pin: pin ?? this.pin,
      confirmPin: confirmPin ?? this.confirmPin,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      obscurePin: obscurePin ?? this.obscurePin,
    );
  }

  @override
  List<Object?> get props =>
      [status, pin, confirmPin, errorMessage, obscurePin];
}
