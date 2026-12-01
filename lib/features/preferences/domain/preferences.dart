import '../../library/domain/mood.dart';

/// Her favourite things (class diagram: Preferences). Used for suggestions.
class Preferences {
  const Preferences({this.likedMoods = const {}, this.trimester});

  factory Preferences.fromJson(Map<String, dynamic> json) => Preferences(
    likedMoods: {
      for (final m in json['liked_moods'] as List? ?? const [])
        Mood.parse(m as String),
    },
    trimester: json['trimester'] as int?,
  );

  final Set<Mood> likedMoods;

  /// 1, 2 or 3; null when she chose not to say.
  final int? trimester;

  Preferences copyWith({Set<Mood>? likedMoods, int? trimester}) => Preferences(
    likedMoods: likedMoods ?? this.likedMoods,
    trimester: trimester ?? this.trimester,
  );

  Map<String, dynamic> toJson() => {
    'liked_moods': [for (final m in likedMoods) m.name],
    'trimester': trimester,
  };
}
