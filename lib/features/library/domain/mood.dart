import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// The four moods from the PRD (SW-US4). Stored by [name] in the database.
enum Mood {
  calm(icon: Icons.spa, color: AppColors.calm),
  sleep(icon: Icons.bedtime, color: AppColors.sleep),
  morning(icon: Icons.wb_sunny, color: AppColors.morning),
  devotional(icon: Icons.temple_hindu, color: AppColors.devotional);

  const Mood({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  static Mood parse(String? value) =>
      Mood.values.asNameMap()[value] ?? Mood.calm;
}
