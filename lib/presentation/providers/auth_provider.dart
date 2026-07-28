import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

class AuthState {
  final bool isLoggedIn;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Simulated local authentication. In a future version this would call a
/// real auth backend (e.g. Firebase Authentication).
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(AppConstants.prefsIsLoggedInKey) ?? false;
    state = state.copyWith(isLoggedIn: loggedIn);
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final isValid = email.trim().toLowerCase() ==
            AppConstants.demoEmail.toLowerCase() &&
        password == AppConstants.demoPassword;

    if (isValid) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.prefsIsLoggedInKey, true);
      state = state.copyWith(isLoggedIn: true, isLoading: false);
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        isLoggedIn: false,
        errorMessage: 'Invalid email or password.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefsIsLoggedInKey, false);
    state = const AuthState(isLoggedIn: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
