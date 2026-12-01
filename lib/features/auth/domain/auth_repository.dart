import 'app_user.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Sign-in (SW-F1): phone OTP, or a guest account for NGO-assisted setup.
abstract interface class AuthRepository {
  /// Phone OTP needs a backend with an SMS provider.
  bool get supportsPhoneOtp;

  AppUser? get currentUser;
  Stream<AppUser?> get changes;

  Future<void> sendOtp(String phone);
  Future<AppUser> verifyOtp({required String phone, required String code});
  Future<AppUser> continueAsGuest();
  Future<void> signOut();
}
