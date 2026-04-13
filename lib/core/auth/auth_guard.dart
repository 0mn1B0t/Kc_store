import 'package:auto_route/auto_route.dart';
import 'package:injectable/injectable.dart';
import 'package:phonestore_manager/core/auth/auth_service.dart';
import 'package:phonestore_manager/core/router/app_router.dart';

@singleton
class AuthGuard extends AutoRouteGuard {
  final AuthService _authService;

  AuthGuard(this._authService);

  @override
  Future<void> onNavigation(
    NavigationResolver resolver,
    StackRouter router,
  ) async {
    final pinSet = await _authService.isPinSet();

    if (!pinSet) {
      router.replace(const AuthRoute());
      return;
    }

    if (!SessionAuth.isAuthenticated) {
      router.replace(const AuthRoute());
      return;
    }

    // Allow navigation
    resolver.next(true);
  }
}

class SessionAuth {
  SessionAuth._();
  static bool isAuthenticated = false;
}
