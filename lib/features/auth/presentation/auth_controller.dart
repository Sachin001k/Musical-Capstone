import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/app_user.dart';

/// Signed-in user (null = signed out). Kept in sync with the repository.
class AuthController extends Notifier<AppUser?> {
  @override
  AppUser? build() {
    final repo = ref.watch(authRepositoryProvider);
    final sub = repo.changes.listen(
      (user) => state = user,
      // e.g. a token refresh failed while offline: keep the current user,
      // Supabase retries on its own.
      onError: (Object _) {},
    );
    ref.onDispose(sub.cancel);
    return repo.currentUser;
  }

  Future<void> sendOtp(String phone) =>
      ref.read(authRepositoryProvider).sendOtp(phone);

  Future<void> verifyOtp(String phone, String code) async => state = await ref
      .read(authRepositoryProvider)
      .verifyOtp(phone: phone, code: code);

  Future<void> continueAsGuest() async =>
      state = await ref.read(authRepositoryProvider).continueAsGuest();
}

final authControllerProvider = NotifierProvider<AuthController, AppUser?>(
  AuthController.new,
);
