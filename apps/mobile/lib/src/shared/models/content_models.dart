import 'package:flutter/material.dart';

class WorldTheme {
  const WorldTheme({
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.style,
  });

  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;
  final String style;

  factory WorldTheme.fromJson(Map<String, dynamic> json) => WorldTheme(
        primaryColor: _parseColor(json['primary_color'] as String),
        secondaryColor: _parseColor(json['secondary_color'] as String),
        backgroundColor: _parseColor(json['background_color'] as String),
        style: json['style'] as String? ?? 'illustrated_2_5d',
      );
}

class CompletionReward {
  const CompletionReward({
    required this.medalId,
    required this.medalTitle,
    required this.points,
  });

  final String medalId;
  final String medalTitle;
  final int points;

  factory CompletionReward.fromJson(Map<String, dynamic> json) =>
      CompletionReward(
        medalId: json['medal_id'] as String,
        medalTitle: json['medal_title'] as String,
        points: json['points'] as int,
      );
}

class LevelReward {
  const LevelReward({required this.maxStars, required this.points});

  final int maxStars;
  final int points;

  factory LevelReward.fromJson(Map<String, dynamic> json) => LevelReward(
        maxStars: json['max_stars'] as int,
        points: json['points'] as int,
      );
}

class Phase {
  const Phase({
    required this.id,
    required this.order,
    required this.paragraph,
    required this.image,
    required this.question,
    required this.questionType,
    required this.expectedAnswer,
    required this.evaluationCriteria,
    required this.hint,
    required this.ttsText,
  });

  final String id;
  final int order;
  final String paragraph;
  final String image;
  final String question;
  final String questionType;
  final String expectedAnswer;
  final List<String> evaluationCriteria;
  final String hint;
  final String ttsText;

  factory Phase.fromJson(Map<String, dynamic> json) => Phase(
        id: json['id'] as String,
        order: json['order'] as int,
        paragraph: json['paragraph'] as String,
        image: json['image'] as String,
        question: json['question'] as String,
        questionType: json['question_type'] as String,
        expectedAnswer: json['expected_answer'] as String,
        evaluationCriteria: List<String>.from(
          json['evaluation_criteria'] as List<dynamic>,
        ),
        hint: json['hint'] as String,
        ttsText: json['tts_text'] as String,
      );
}

class Level {
  const Level({
    required this.id,
    required this.order,
    required this.title,
    required this.description,
    required this.mapImage,
    required this.reward,
    required this.phases,
  });

  final String id;
  final int order;
  final String title;
  final String description;
  final String mapImage;
  final LevelReward reward;
  final List<Phase> phases;

  factory Level.fromJson(Map<String, dynamic> json) => Level(
        id: json['id'] as String,
        order: json['order'] as int,
        title: json['title'] as String,
        description: json['description'] as String,
        mapImage: json['map_image'] as String,
        reward: LevelReward.fromJson(json['reward'] as Map<String, dynamic>),
        phases: (json['phases'] as List<dynamic>)
            .map((phase) => Phase.fromJson(phase as Map<String, dynamic>))
            .toList(),
      );
}

class World {
  const World({
    required this.id,
    required this.title,
    required this.description,
    required this.available,
    required this.targetGrade,
    required this.coverImage,
    required this.theme,
    required this.levels,
    required this.completionReward,
  });

  final String id;
  final String title;
  final String description;
  final bool available;
  final int targetGrade;
  final String coverImage;
  final WorldTheme theme;
  final List<Level> levels;
  final CompletionReward completionReward;

  factory World.fromJson(Map<String, dynamic> json) => World(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        available: json['available'] as bool,
        targetGrade: json['target_grade'] as int,
        coverImage: json['cover_image'] as String,
        theme: WorldTheme.fromJson(json['theme'] as Map<String, dynamic>),
        levels: (json['levels'] as List<dynamic>)
            .map((level) => Level.fromJson(level as Map<String, dynamic>))
            .toList(),
        completionReward: CompletionReward.fromJson(
          json['completion_reward'] as Map<String, dynamic>,
        ),
      );
}

class WorldPreview {
  const WorldPreview({
    required this.id,
    required this.title,
    required this.description,
    required this.available,
    required this.coverImage,
    required this.levelsCount,
    required this.unlockRequirement,
  });

  final String id;
  final String title;
  final String description;
  final bool available;
  final String coverImage;
  final int levelsCount;
  final String unlockRequirement;

  factory WorldPreview.fromJson(Map<String, dynamic> json) => WorldPreview(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        available: json['available'] as bool,
        coverImage: json['cover_image'] as String,
        levelsCount: json['levels_count'] as int,
        unlockRequirement: json['unlock_requirement'] as String,
      );
}

String contentAsset(String relativePath) => 'assets/$relativePath';

Color _parseColor(String value) {
  final normalized = value.replaceFirst('#', '');
  return Color(int.parse('FF$normalized', radix: 16));
}
