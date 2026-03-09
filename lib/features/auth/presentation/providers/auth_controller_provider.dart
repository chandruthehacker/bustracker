import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bustracker/core/errors/app_exception.dart';
import 'package:bustracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:bustracker/features/auth/presentation/providers/auth_providers.dart';

enum LoginStep { enterEmail, enterPassword, chooseRole }

class AuthState {
  final bool isLoading;
  final String? error;
  final LoginStep step;
  final String email;

  AuthState({
    this.isLoading = false,
    this.error,
    this.step = LoginStep.enterEmail,
    this.email = '',
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    LoginStep? step,
    String? email,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      // Pass null to clear error if it's not provided
      error: error,
      step: step ?? this.step,
      email: email ?? this.email,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  AuthRepository get _authRepository => ref.read(authRepositoryProvider);

  /// Flag set to true only on actual login action.
  /// Main screens consume and reset it — prevents showing
  /// "Login Successful" on every app open.
  static bool justLoggedIn = false;

  @override
  AuthState build() => AuthState();

  void checkEmail(String email) async {
    if (email.isEmpty || !email.contains('@')) {
      state = state.copyWith(error: 'Please enter a valid email');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final exists = await _authRepository.checkEmailExists(email);
      state = state.copyWith(
        isLoading: false,
        email: email,
        step: exists ? LoginStep.enterPassword : LoginStep.chooseRole,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _friendlyAuthError(e.toString()),
      );
    }
  }

  void login(String password) async {
    if (password.isEmpty) {
      state = state.copyWith(error: 'Please enter a password');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await _authRepository.login(state.email, password);
      // Riverpod Auth Provider will catch the state change and GoRouter will redirect
      justLoggedIn = true;
      state = state.copyWith(isLoading: false);
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      final msg = e.toString();
      // If the account doesn't exist, redirect to registration
      if (msg.contains('user-not-found')) {
        state = state.copyWith(
          isLoading: false,
          step: LoginStep.chooseRole,
          error: 'No account found. Please register.',
        );
        return;
      }
      state = state.copyWith(
        isLoading: false,
        error: _friendlyAuthError(msg),
      );
    }
  }

  /// Convert raw Firebase error strings into user-friendly messages
  String _friendlyAuthError(String raw) {
    if (raw.contains('wrong-password') || raw.contains('invalid-credential')) {
      return 'Incorrect email or password. Please try again.';
    }
    if (raw.contains('user-disabled')) return 'This account has been disabled.';
    if (raw.contains('too-many-requests')) {
      return 'Too many attempts. Please try again later.';
    }
    if (raw.contains('network-request-failed') || raw.contains('network')) {
      return 'Network error. Please check your connection.';
    }
    return 'Login failed. Please try again.';
  }

  void resetStep() {
    state = AuthState();
  }

  /// Navigate to registration step (from password screen)
  void goToRegister() {
    state = state.copyWith(step: LoginStep.chooseRole, error: null);
  }

  // Quick Demo Logins
  Future<void> demoPassengerLogin() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authRepository.quickLoginPassenger();
      justLoggedIn = true;
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _friendlyAuthError(e.toString()));
    }
  }

  Future<void> demoDriverLogin() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authRepository.quickLoginDriver();
      justLoggedIn = true;
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _friendlyAuthError(e.toString()));
    }
  }

  Future<void> demoAdminLogin() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authRepository.quickLoginAdmin();
      justLoggedIn = true;
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _friendlyAuthError(e.toString()));
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
