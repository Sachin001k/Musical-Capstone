import 'dart:async';
import 'dart:math';

import '../../../core/storage/key_value_store.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

/// Offline guest account used until Supabase is configured.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._store);

  final KeyValueStore _store;
  final _controller = StreamController<AppUser?>.broadcast();
  static const _key = 'local_user_id';

  @override
  bool get supportsPhoneOtp => false;

  @override
  AppUser? get currentUser {
    final id = _store.read(_key);
    return id == null ? null : AppUser(id: id, isGuest: true);
  }

  @override
  Stream<AppUser?> get changes => _controller.stream;

  @override
  Future<void> sendOtp(String phone) async =>
      throw AuthException('Phone sign-in is not set up yet.');

  @override
  Future<AppUser> verifyOtp({
    required String phone,
    required String code,
  }) async => throw AuthException('Phone sign-in is not set up yet.');

  @override
  Future<AppUser> continueAsGuest() async {
    final id = 'guest-${Random().nextInt(1 << 32)}';
    await _store.write(_key, id);
    final user = AppUser(id: id, isGuest: true);
    _controller.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    await _store.delete(_key);
    _controller.add(null);
  }
}
