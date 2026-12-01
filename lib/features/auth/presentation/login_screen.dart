import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_repository.dart';
import 'auth_controller.dart';

/// Sign-up (SW-F1): phone + OTP, or continue as guest (NGO-assisted).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _fullPhone => '+91${_phone.text.trim()}';

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.read(authControllerProvider.notifier);
    final phoneSupported = ref.watch(authRepositoryProvider).supportsPhoneOtp;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.loginTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Icon(
              Icons.phone_android_rounded,
              size: 90,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            if (phoneSupported) ...[
              TextField(
                controller: _phone,
                enabled: !_codeSent && !_busy,
                keyboardType: TextInputType.phone,
                onChanged: (_) => setState(() {}),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                style: const TextStyle(fontSize: 22, letterSpacing: 2),
                decoration: InputDecoration(
                  labelText: l10n.phoneNumber,
                  prefixText: '+91 ',
                  prefixIcon: const Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 16),
              if (_codeSent) ...[
                TextField(
                  controller: _code,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: const TextStyle(fontSize: 26, letterSpacing: 8),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(labelText: l10n.enterCode),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(
                          () => auth.verifyOtp(_fullPhone, _code.text.trim()),
                        ),
                  icon: const Icon(Icons.check),
                  label: Text(l10n.verify),
                ),
              ] else
                FilledButton.icon(
                  onPressed: _busy || _phone.text.length < 10
                      ? null
                      : () => _run(() async {
                          await auth.sendOtp(_fullPhone);
                          setState(() => _codeSent = true);
                        }),
                  icon: const Icon(Icons.sms),
                  label: Text(l10n.sendCode),
                ),
            ] else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, size: 30),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.phoneLoginUnavailable,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(auth.continueAsGuest),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(l10n.continueAsGuest),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.volunteer_activism, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l10n.ngoHelp, style: theme.textTheme.bodyMedium),
                ),
              ],
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
