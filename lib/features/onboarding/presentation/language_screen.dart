import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import 'locale_controller.dart';

/// Welcome / Language (SW-US1): big buttons, each speaks when tapped.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  static const _options = [
    (code: 'ta', name: 'தமிழ்', letter: 'அ', color: Color(0xFFD0605E)),
    (code: 'en', name: 'English', letter: 'A', color: Color(0xFF5B9BC8)),
    (code: 'hi', name: 'हिन्दी', letter: 'अ', color: Color(0xFFE8994A)),
  ];

  Future<void> _choose(BuildContext context, WidgetRef ref, String code) async {
    await ref.read(localeControllerProvider.notifier).select(code);
    final strings = lookupAppLocalizations(Locale(code));
    await ref
        .read(voiceGuideProvider)
        .speak(strings.welcomeSpoken, languageCode: code);
    // The router redirects onwards to the next onboarding step.
    if (context.mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeControllerProvider)?.languageCode;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            CircleAvatar(
              radius: 52,
              backgroundColor: theme.colorScheme.primary,
              child: Icon(
                Icons.music_note_rounded,
                size: 60,
                color: theme.colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'வணக்கம் · Welcome · नमस्ते',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'மொழி · Language · भाषा',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 32),
            for (final option in _options)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _LanguageCard(
                  name: option.name,
                  letter: option.letter,
                  color: option.color,
                  selected: option.code == current,
                  onTap: () => _choose(context, ref, option.code),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.name,
    required this.letter,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String letter;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: selected ? color : Colors.transparent,
          width: 3,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: color,
                child: Text(
                  letter,
                  style: const TextStyle(
                    fontSize: 32,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.volume_up_rounded,
                size: 34,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
