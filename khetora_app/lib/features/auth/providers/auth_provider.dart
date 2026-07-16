import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/dio_client.dart';
import '../data/models/user_model.dart';
import '../data/repository/auth_repository.dart';
import '../../../core/constants/app_constants.dart';
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final UserModel? user;
  final String? errorMessage;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repository) : super(const AuthState()) {
    _restoreSession();
  }

  final AuthRepository _repository;
  String? _pendingPhoneNumber;

  Future<void> _restoreSession() async {
    final hasSession = await _repository.hasValidSession();
    if (!hasSession) return;
    try {
      final user = await _repository.fetchCurrentUser();
      state = state.copyWith(isAuthenticated: true, user: user);
    } catch (_) {
      // Token invalid/expired beyond refresh - stay logged out.
    }
  }

  Future<void> sendOtp(String phoneNumber) async {
    _pendingPhoneNumber = phoneNumber;

    // DEBUG-only bypass: skip Firebase entirely for hardcoded test numbers.
    if (AppConstants.devTestPhoneOtps.containsKey(phoneNumber)) {
      state = state.copyWith(isLoading: false);
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    final e164 = '+91$phoneNumber';

    await _repository.sendOtp(
      phoneNumber: e164,
      onCodeSent: () => state = state.copyWith(isLoading: false),
      onError:
          (message) =>
              state = state.copyWith(isLoading: false, errorMessage: message),
      onAutoVerified: (_) {
        state = state.copyWith(isLoading: false);
      },
    );
  }

  Future<bool> verifyOtp(String otp, {String? fcmToken}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    // DEBUG-only bypass: skip Firebase entirely for hardcoded test numbers.
    final testOtp = AppConstants.devTestPhoneOtps[_pendingPhoneNumber];
    if (testOtp != null) {
      try {
        final user = await _repository.devLogin(
          phoneNumber: _pendingPhoneNumber!,
          otp: otp,
        );
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: user,
        );
        return true;
      } catch (e) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: DioClient.toApiException(e).message,
        );
        return false;
      }
    }

    try {
      final user = await _repository.verifyOtpAndLogin(
        otp: otp,
        fcmToken: fcmToken,
      );
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: user,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message ?? 'Invalid OTP. Please try again.',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: DioClient.toApiException(e).message,
      );
      return false;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> fields) async {
    final user = await _repository.updateProfile(fields);
    state = state.copyWith(user: user);
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState();
  }

  String? get pendingPhoneNumber => _pendingPhoneNumber;
}

final authRepositoryProvider = Provider((ref) => AuthRepository());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});
