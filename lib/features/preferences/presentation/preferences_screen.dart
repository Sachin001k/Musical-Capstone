import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../home/presentation/widgets/mood_tile.dart';
import '../../library/domain/mood.dart';
import '../../library/presentation/mood_l10n.dart';
import '../domain/preferences.dart';
import 'preferences_controller.dart';

/// Journey 1 step 3: one or two picture questions about her music taste.
class PreferencesScreen extends ConsumerStatefulWidget {
  const PreferencesScreen({super.key});

  @override
  ConsumerState<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends ConsumerState<PreferencesScreen> {
  int _step = 0;
  final Set<Mood> _moods = {};
  int? _trimester;

  Future<void> _finish() => ref
      .read(preferencesControllerProvider.notifier)
      .save(Preferences(likedMoods: _moods, trimester: _trimester));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isLast = _step == 1;

    return Scaffold(
      appBar: AppBar(
        leading: _step == 0
            ? null
            : BackButton(onPressed: () => setState(() => _step = 0)),
        title: _StepDots(current: _step, total: 2),
        actions: [TextButton(onPressed: _finish, child: Text(l10n.skip))],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _step == 0
                    ? l10n.prefsMoodsQuestion
                    : l10n.prefsTrimesterQuestion,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: _step == 0 ? _moodGrid(l10n) : _trimesterList(l10n),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: isLast ? _finish : () => setState(() => _step = 1),
                child: Text(isLast ? l10n.done : l10n.next),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moodGrid(AppLocalizations l10n) => GridView.count(
    crossAxisCount: 2,
    mainAxisSpacing: 16,
    crossAxisSpacing: 16,
    children: [
      for (final mood in Mood.values)
        MoodTile(
          mood: mood,
          label: mood.label(l10n),
          selected: _moods.contains(mood),
          onTap: () => setState(
            () =>
                _moods.contains(mood) ? _moods.remove(mood) : _moods.add(mood),
          ),
        ),
    ],
  );

  Widget _trimesterList(AppLocalizations l10n) {
    final labels = [l10n.trimester1, l10n.trimester2, l10n.trimester3];
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      children: [
        for (var i = 1; i <= 3; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Material(
              color: _trimester == i
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => setState(() => _trimester = i),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      // Growing circles: a picture of the bump getting bigger.
                      SizedBox(
                        width: 72,
                        child: Center(
                          child: CircleAvatar(
                            radius: 14.0 + i * 8,
                            backgroundColor: scheme.primary.withValues(
                              alpha: 0.3 + i * 0.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          labels[i - 1],
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      if (_trimester == i)
                        Icon(
                          Icons.check_circle,
                          color: scheme.primary,
                          size: 32,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == current ? 28 : 12,
            height: 12,
            decoration: BoxDecoration(
              color: i == current ? color : color.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
      ],
    );
  }
}
