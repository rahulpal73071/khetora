import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_model.dart';

/// Wraps Firebase Phone Auth (OTP delivery + verification happens entirely
/// via Firebase's telecom infrastructure) and the Khetora backend's own
/// JWT issuance, per the login flow documented in the backend README.
class AuthRepository {
  final _firebaseAuth = FirebaseAuth.instance;
  final _dio = DioClient().dio;
  final _secureStorage = const FlutterSecureStorage();

  String? _verificationId;

  /// Step 1: trigger Firebase to send an SMS OTP to [phoneNumber] (must be
  /// E.164 format, e.g. +919876543210).
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function() onCodeSent,
    required void Function(String message) onError,
    required void Function(UserCredential credential) onAutoVerified,
  }) async {
    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        final userCredential = await _firebaseAuth.signInWithCredential(credential);
        onAutoVerified(userCredential);
      },
      verificationFailed: (e) => onError(e.message ?? 'Failed to send OTP. Please try again.'),
      codeSent: (verificationId, resendToken) {
        _verificationId = verificationId;
        onCodeSent();
      },
      codeAutoRetrievalTimeout: (verificationId) => _verificationId = verificationId,
    );
  }
  /// DEBUG-only bypass: skips Firebase entirely for hardcoded test numbers.
Future<UserModel> devLogin({required String phoneNumber, required String otp}) async {
  final response = await _dio.post('/auth/dev-login/', data: {
    'phone_number': phoneNumber,
    'otp': otp,
  });
  final data = response.data as Map<String, dynamic>;
  await _secureStorage.write(key: AppConstants.keyAccessToken, value: data['access'] as String);
  await _secureStorage.write(key: AppConstants.keyRefreshToken, value: data['refresh'] as String);
  return UserModel.fromJson(data['user'] as Map<String, dynamic>);
}

  /// Step 2: verify the 6-digit OTP the user typed in, producing a Firebase
  /// ID token, then exchange that for Khetora's own JWT pair via the backend.
  Future<UserModel> verifyOtpAndLogin({required String otp, String? fcmToken}) async {
    if (_verificationId == null) {
      throw Exception('OTP session expired. Please request a new code.');
    }
    final credential = PhoneAuthProvider.credential(verificationId: _verificationId!, smsCode: otp);
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    return _exchangeFirebaseTokenForJwt(userCredential, fcmToken: fcmToken);
  }

  Future<UserModel> _exchangeFirebaseTokenForJwt(UserCredential credential, {String? fcmToken}) async {
    final idToken = await credential.user!.getIdToken();
    final response = await _dio.post(ApiEndpoints.login, data: {
      'id_token': idToken,
      if (fcmToken != null) 'fcm_token': fcmToken,
    });

    final data = response.data as Map<String, dynamic>;
    await _secureStorage.write(key: AppConstants.keyAccessToken, value: data['access'] as String);
    await _secureStorage.write(key: AppConstants.keyRefreshToken, value: data['refresh'] as String);

    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<UserModel> fetchCurrentUser() async {
    final response = await _dio.get(ApiEndpoints.me);
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<UserModel> updateProfile(Map<String, dynamic> fields) async {
    final response = await _dio.patch(ApiEndpoints.me, data: fields);
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<bool> hasValidSession() async {
    final token = await _secureStorage.read(key: AppConstants.keyAccessToken);
    return token != null;
  }

  Future<void> logout() async {
    final refreshToken = await _secureStorage.read(key: AppConstants.keyRefreshToken);
    try {
      if (refreshToken != null) {
        await _dio.post(ApiEndpoints.logout, data: {'refresh': refreshToken});
      }
    } catch (_) {
      // Best-effort server-side blacklist; local session is cleared regardless.
    }
    await _firebaseAuth.signOut();
    await _secureStorage.delete(key: AppConstants.keyAccessToken);
    await _secureStorage.delete(key: AppConstants.keyRefreshToken);
  }
}
