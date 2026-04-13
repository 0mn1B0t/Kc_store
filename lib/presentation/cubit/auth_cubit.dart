import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:phonestore_manager/core/auth/auth_guard.dart';
import 'package:phonestore_manager/core/auth/auth_service.dart';
import 'auth_state.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  AuthCubit({required AuthService authService})
      : _authService = authService,
        super(const AuthState());

  /// Called on app start — checks if a PIN is already set.
  Future<void> checkAuthStatus() async {
    emit(state.copyWith(status: AuthStatus.checking));
    final pinSet = await _authService.isPinSet();
    emit(state.copyWith(
      status: pinSet ? AuthStatus.enteringPin : AuthStatus.settingPin,
    ));
  }

  // ── PIN input ────────────────────────────────────────────────────────────────

  void onDigitPressed(String digit) {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }

    if (state.isSettingPin && state.pin.length == 4) {
      // In confirm step — building confirmPin
      if (state.confirmPin.length < 4) {
        final updated = state.confirmPin + digit;
        emit(state.copyWith(confirmPin: updated));
        if (updated.length == 4) _confirmPin(updated);
      }
      return;
    }

    if (state.pin.length < 4) {
      final updated = state.pin + digit;
      emit(state.copyWith(pin: updated));
      if (updated.length == 4 && state.status == AuthStatus.enteringPin) {
        _verifyPin(updated);
      }
    }
  }

  void onBackspace() {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }

    if (state.isSettingPin && state.pin.length == 4) {
      // Erase confirmPin
      if (state.confirmPin.isNotEmpty) {
        emit(state.copyWith(
          confirmPin:
              state.confirmPin.substring(0, state.confirmPin.length - 1),
        ));
      }
      return;
    }

    if (state.pin.isNotEmpty) {
      emit(state.copyWith(
        pin: state.pin.substring(0, state.pin.length - 1),
      ));
    }
  }

  void onClear() {
    emit(state.copyWith(pin: '', confirmPin: '', clearError: true));
  }

  void toggleObscure() {
    emit(state.copyWith(obscurePin: !state.obscurePin));
  }

  // ── Internal ─────────────────────────────────────────────────────────────────

  Future<void> _verifyPin(String pin) async {
    final isValid = await _authService.verifyPin(pin);
    if (isValid) {
      SessionAuth.isAuthenticated = true;
      emit(state.copyWith(status: AuthStatus.authenticated));
    } else {
      await Future.delayed(const Duration(milliseconds: 120));
      emit(state.copyWith(
        pin: '',
        errorMessage: 'Incorrect PIN. Try again.',
      ));
    }
  }

  Future<void> _confirmPin(String confirmPin) async {
    if (confirmPin == state.pin) {
      await _authService.setPin(state.pin);
      SessionAuth.isAuthenticated = true;
      emit(state.copyWith(status: AuthStatus.authenticated));
    } else {
      await Future.delayed(const Duration(milliseconds: 120));
      emit(state.copyWith(
        pin: '',
        confirmPin: '',
        errorMessage: 'PINs do not match. Try again.',
      ));
    }
  }
}
