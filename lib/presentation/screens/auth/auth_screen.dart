import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phonestore_manager/core/router/app_router.dart';
import 'package:phonestore_manager/presentation/cubit/auth_cubit.dart';
import 'package:phonestore_manager/presentation/cubit/auth_state.dart';

import 'package:phonestore_manager/core/auth/auth_service.dart';
import 'package:phonestore_manager/core/constants/app_constants.dart';
import 'package:phonestore_manager/core/di/injection.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';

@RoutePage()
class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(
        authService: getIt<AuthService>(),
      )..checkAuthStatus(),
      child: const _AuthView(),
    );
  }
}

class _AuthView extends StatelessWidget {
  const _AuthView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (prev, curr) => curr.status != prev.status,
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          context.router.replaceAll([const ShellRoute()]);
        }
      },
      builder: (context, state) {
        if (state.status == AuthStatus.checking) {
          return const Scaffold(
            backgroundColor: AppColors.primary,
            body: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.surfaceVariant,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App logo
                  _AppLogo(),
                  const SizedBox(height: 32),
                  // Title
                  Text(
                    state.isSettingPin
                        ? state.pin.length == 4
                            ? 'Confirm your PIN'
                            : 'Create a PIN'
                        : 'Enter your PIN',
                    style: AppTextStyles.heading2,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.isSettingPin
                        ? state.pin.length == 4
                            ? 'Re-enter the PIN to confirm'
                            : 'Choose a 4-digit PIN to secure the app'
                        : 'Enter your 4-digit PIN to continue',
                    style: AppTextStyles.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  // PIN dots
                  _PinDots(
                    filledCount: state.isSettingPin && state.pin.length == 4
                        ? state.confirmPin.length
                        : state.pin.length,
                    hasError: state.errorMessage != null,
                  ),
                  const SizedBox(height: 12),
                  // Error message
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: state.errorMessage != null
                        ? Padding(
                            key: ValueKey(state.errorMessage),
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              state.errorMessage!,
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.error),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : const SizedBox(height: 20),
                  ),
                  const SizedBox(height: 32),
                  // Numpad
                  _NumPad(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── App Logo ─────────────────────────────────────────────────────────────────

class _AppLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/app_icon.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.phone_android_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          AppConstants.appName,
          style: AppTextStyles.heading3,
        ),
      ],
    );
  }
}

// ─── PIN Dots ─────────────────────────────────────────────────────────────────

class _PinDots extends StatefulWidget {
  final int filledCount;
  final bool hasError;

  const _PinDots({required this.filledCount, required this.hasError});

  @override
  State<_PinDots> createState() => _PinDotsState();
}

class _PinDotsState extends State<_PinDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void didUpdateWidget(_PinDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasError && !oldWidget.hasError) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final offset = _shakeAnimation.value == 0
            ? 0.0
            : 8 *
                (0.5 - (_shakeAnimation.value - 0.5).abs()) *
                ((_shakeAnimation.value * 8).round().isEven ? 1 : -1);
        return Transform.translate(
          offset: Offset(offset, 0),
          child: child,
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(4, (i) {
          final filled = i < widget.filledCount;
          final hasError = widget.hasError;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasError
                    ? AppColors.error
                    : filled
                        ? AppColors.primary
                        : Colors.transparent,
                border: Border.all(
                  color: hasError
                      ? AppColors.error
                      : filled
                          ? AppColors.primary
                          : AppColors.textTertiary,
                  width: 2,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─── Numpad ───────────────────────────────────────────────────────────────────

class _NumPad extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _NumRow(digits: ['1', '2', '3']),
        const SizedBox(height: 12),
        const _NumRow(digits: ['4', '5', '6']),
        const SizedBox(height: 12),
        const _NumRow(digits: ['7', '8', '9']),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Empty placeholder (left of 0)
            const SizedBox(width: 72, height: 72),
            const SizedBox(width: 12),
            const _DigitButton(digit: '0'),
            const SizedBox(width: 12),
            // Backspace
            _ActionButton(
              icon: Icons.backspace_outlined,
              onTap: () => context.read<AuthCubit>().onBackspace(),
            ),
          ],
        ),
      ],
    );
  }
}

class _NumRow extends StatelessWidget {
  final List<String> digits;
  const _NumRow({required this.digits});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: digits.map((d) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: _DigitButton(digit: d),
        );
      }).toList(),
    );
  }
}

class _DigitButton extends StatelessWidget {
  final String digit;
  const _DigitButton({required this.digit});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(36),
      child: InkWell(
        borderRadius: BorderRadius.circular(36),
        onTap: () => context.read<AuthCubit>().onDigitPressed(digit),
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            digit,
            style: AppTextStyles.heading2.copyWith(
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(36),
      onTap: onTap,
      child: SizedBox(
        width: 72,
        height: 72,
        child: Icon(icon, color: AppColors.textSecondary, size: 26),
      ),
    );
  }
}
