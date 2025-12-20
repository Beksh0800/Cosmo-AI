class EducationalScenario {
  final String title;
  final String description;
  final List<ScenarioStep> steps;
  final String difficulty; // 'beginner', 'intermediate', 'advanced'

  EducationalScenario({
    required this.title,
    required this.description,
    required this.steps,
    required this.difficulty,
  });

  factory EducationalScenario.fromJson(Map<String, dynamic> json) {
    return EducationalScenario(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      steps: (json['steps'] as List?)
              ?.map((e) => ScenarioStep.fromJson(e))
              .toList() ??
          [],
      difficulty: json['difficulty'] ?? 'beginner',
    );
  }
}

class ScenarioStep {
  final String task;
  final List<String> hints;
  final String? correctAnswer;

  ScenarioStep({
    required this.task,
    required this.hints,
    this.correctAnswer,
  });

  factory ScenarioStep.fromJson(Map<String, dynamic> json) {
    return ScenarioStep(
      task: json['task'] ?? '',
      hints: (json['hints'] as List?)?.map((e) => e.toString()).toList() ?? [],
      correctAnswer: json['correctAnswer'],
    );
  }
}
