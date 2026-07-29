import 'dart:convert';

enum TopicStatus { todo, inProgress, done }

class Roadmap {
  final String id;
  final String title;
  final String level;
  final String dailyTime;
  final List<String> preferences;
  final DateTime createdAt;
  final List<RoadmapSection> sections;
  double progress; // from 0.0 to 1.0

  Roadmap({
    required this.id,
    required this.title,
    required this.level,
    required this.dailyTime,
    required this.preferences,
    required this.createdAt,
    required this.sections,
    this.progress = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'level': level,
      'dailyTime': dailyTime,
      'preferences': preferences,
      'createdAt': createdAt.toIso8601String(),
      'sections': sections.map((x) => x.toMap()).toList(),
      'progress': progress,
    };
  }

  factory Roadmap.fromMap(Map<String, dynamic> map) {
    return Roadmap(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      level: map['level'] ?? '',
      dailyTime: map['dailyTime'] ?? '',
      preferences: List<String>.from(map['preferences'] ?? []),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      sections: List<RoadmapSection>.from(
        (map['sections'] as List<dynamic>? ?? []).map((x) => RoadmapSection.fromMap(x)),
      ),
      progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
    );
  }

  String toJson() => json.encode(toMap());

  factory Roadmap.fromJson(String source) => Roadmap.fromMap(json.decode(source));

  void recalculateProgress() {
    int totalSubtopics = 0;
    int completedSubtopics = 0;

    for (var section in sections) {
      for (var topic in section.topics) {
        totalSubtopics += topic.subtopics.length;
        completedSubtopics += topic.subtopics.where((s) => s.isCompleted).length;
      }
    }

    if (totalSubtopics == 0) {
      progress = 0.0;
    } else {
      progress = completedSubtopics / totalSubtopics;
    }

    // Also update topic statuses based on their subtopics
    for (var section in sections) {
      for (var topic in section.topics) {
        int completed = topic.subtopics.where((s) => s.isCompleted).length;
        int total = topic.subtopics.length;
        if (total == 0) {
          topic.status = TopicStatus.done;
        } else if (completed == 0) {
          topic.status = TopicStatus.todo;
        } else if (completed == total) {
          topic.status = TopicStatus.done;
        } else {
          topic.status = TopicStatus.inProgress;
        }
      }
    }
  }
}

class RoadmapSection {
  final String id;
  final String title;
  bool isExpanded;
  final List<RoadmapTopic> topics;

  RoadmapSection({
    required this.id,
    required this.title,
    this.isExpanded = false,
    required this.topics,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isExpanded': isExpanded,
      'topics': topics.map((x) => x.toMap()).toList(),
    };
  }

  factory RoadmapSection.fromMap(Map<String, dynamic> map) {
    return RoadmapSection(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      isExpanded: map['isExpanded'] ?? false,
      topics: List<RoadmapTopic>.from(
        (map['topics'] as List<dynamic>? ?? []).map((x) => RoadmapTopic.fromMap(x)),
      ),
    );
  }
}

class RoadmapTopic {
  final String id;
  final String title;
  final String description;
  final double estimatedHours;
  TopicStatus status;
  final List<RoadmapSubtopic> subtopics;
  final RoadmapQuiz quiz;

  RoadmapTopic({
    required this.id,
    required this.title,
    required this.description,
    required this.estimatedHours,
    this.status = TopicStatus.todo,
    required this.subtopics,
    required this.quiz,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'estimatedHours': estimatedHours,
      'status': status.name,
      'subtopics': subtopics.map((x) => x.toMap()).toList(),
      'quiz': quiz.toMap(),
    };
  }

  factory RoadmapTopic.fromMap(Map<String, dynamic> map) {
    return RoadmapTopic(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      estimatedHours: (map['estimatedHours'] as num?)?.toDouble() ?? 0.0,
      status: TopicStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => TopicStatus.todo,
      ),
      subtopics: List<RoadmapSubtopic>.from(
        (map['subtopics'] as List<dynamic>? ?? []).map((x) => RoadmapSubtopic.fromMap(x)),
      ),
      quiz: RoadmapQuiz.fromMap(map['quiz'] ?? {}),
    );
  }
}

class RoadmapSubtopic {
  final String id;
  final String title;
  bool isCompleted;

  RoadmapSubtopic({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  factory RoadmapSubtopic.fromMap(Map<String, dynamic> map) {
    return RoadmapSubtopic(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}

class RoadmapQuiz {
  final List<QuizQuestion> questions;
  bool isCompleted;
  int score;

  RoadmapQuiz({
    required this.questions,
    this.isCompleted = false,
    this.score = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'questions': questions.map((x) => x.toMap()).toList(),
      'isCompleted': isCompleted,
      'score': score,
    };
  }

  factory RoadmapQuiz.fromMap(Map<String, dynamic> map) {
    return RoadmapQuiz(
      questions: List<QuizQuestion>.from(
        (map['questions'] as List<dynamic>? ?? []).map((x) => QuizQuestion.fromMap(x)),
      ),
      isCompleted: map['isCompleted'] ?? false,
      score: map['score'] ?? 0,
    );
  }
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  int? selectedIndex;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    this.selectedIndex,
  });

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'options': options,
      'correctIndex': correctIndex,
      'selectedIndex': selectedIndex,
    };
  }

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    return QuizQuestion(
      question: map['question'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      correctIndex: map['correctIndex'] ?? 0,
      selectedIndex: map['selectedIndex'],
    );
  }
}
