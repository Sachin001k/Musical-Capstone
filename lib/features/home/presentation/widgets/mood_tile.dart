import 'package:flutter/material.dart';

import '../../../library/domain/mood.dart';

/// A coloured picture tile for a mood. Icon + colour do the work; text is
/// secondary (for low-literacy users). Also used as a selectable choice in
/// the preferences questions.
class MoodTile extends StatelessWidget {
  const MoodTile({
    super.key,
    required this.mood,
    required this.label,
    required this.onTap,
    this.selected,
  });

  final Mood mood;
  final String label;
  final VoidCallback onTap;

  /// null = plain tile; true/false = selectable tile.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final isSelected = selected ?? false;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: mood.color.withValues(alpha: isSelected ? 0.35 : 0.16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: isSelected ? mood.color : Colors.transparent,
            width: 3,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: mood.color,
                      child: Icon(mood.icon, size: 40, color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Icon(Icons.check_circle, color: mood.color, size: 30),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
