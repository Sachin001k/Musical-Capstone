import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/feedback.dart';

/// Smiley-face feedback (SW-US6 / SW-F9). Big faces, no reading needed.
class FeedbackBar extends ConsumerStatefulWidget {
  const FeedbackBar({super.key, required this.songId});

  final String songId;

  @override
  ConsumerState<FeedbackBar> createState() => _FeedbackBarState();
}

class _FeedbackBarState extends ConsumerState<FeedbackBar> {
  FeedbackRating? _chosen;

  @override
  void didUpdateWidget(FeedbackBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // New song, fresh faces.
    if (oldWidget.songId != widget.songId) _chosen = null;
  }

  static (IconData, Color) _look(FeedbackRating r) => switch (r) {
    FeedbackRating.happy => (
      Icons.sentiment_very_satisfied_rounded,
      AppColors.happy,
    ),
    FeedbackRating.calm => (Icons.self_improvement_rounded, AppColors.calm),
    FeedbackRating.okay => (Icons.sentiment_neutral_rounded, AppColors.okay),
    FeedbackRating.sad => (Icons.sentiment_dissatisfied_rounded, AppColors.sad),
  };

  static String _label(AppLocalizations l10n, FeedbackRating r) => switch (r) {
    FeedbackRating.happy => l10n.feedbackHappy,
    FeedbackRating.calm => l10n.feedbackCalm,
    FeedbackRating.okay => l10n.feedbackOkay,
    FeedbackRating.sad => l10n.feedbackSad,
  };

  Future<void> _submit(FeedbackRating rating) async {
    setState(() => _chosen = rating);
    await ref
        .read(feedbackRepositoryProvider)
        .submit(
          SongFeedback(
            songId: widget.songId,
            rating: rating,
            createdAt: DateTime.now(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(
          _chosen == null ? l10n.howDoYouFeel : l10n.thankYou,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final rating in FeedbackRating.values)
              Builder(
                builder: (context) {
                  final (icon, color) = _look(rating);
                  final selected = _chosen == rating;
                  return Tooltip(
                    message: _label(l10n, rating),
                    child: InkResponse(
                      onTap: () => _submit(rating),
                      radius: 36,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected
                              ? color.withValues(alpha: 0.25)
                              : Colors.transparent,
                        ),
                        child: Icon(
                          icon,
                          size: selected ? 54 : 46,
                          color: _chosen == null || selected
                              ? color
                              : color.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }
}
