import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final sb.SupabaseClient _client;

  sb.GoTrueClient get _auth => _client.auth;

  static AppUser? _map(sb.User? user) => user == null
      ? null
      : AppUser(id: user.id, phone: user.phone, isGuest: user.isAnonymous);

  @override
  bool get supportsPhoneOtp => true;

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AppUser?> get changes =>
      _auth.onAuthStateChange.map((e) => _map(e.session?.user));

  @override
  Future<void> sendOtp(String phone) =>
      _guard(() => _auth.signInWithOtp(phone: phone));

  @override
  Future<AppUser> verifyOtp({required String phone, required String code}) =>
      _guard(() async {
        final res = await _auth.verifyOTP(
          phone: phone,
          token: code,
          type: sb.OtpType.sms,
        );
        return _map(res.user)!;
      });

  @override
  Future<AppUser> continueAsGuest() =>
      _guard(() async => _map((await _auth.signInAnonymously()).user)!);

  @override
  Future<void> signOut() => _auth.signOut();

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on sb.AuthException catch (e) {
      throw AuthException(e.message);
    } catch (_) {
      throw AuthException('Could not connect. Please check internet.');
    }
  }
}
