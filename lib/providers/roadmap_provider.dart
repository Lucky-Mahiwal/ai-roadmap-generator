import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/roadmap.dart';
import '../services/ai_generator.dart';
import '../services/storage_service.dart';

class RoadmapProvider extends ChangeNotifier {
  List<Roadmap> _roadmaps = [];
  String? _activeRoadmapId;
  int _streakCount = 0;
  double _timeInvested = 0.0;
  String _username = 'Lucky';
  bool _isLoading = false;

  List<Roadmap> get roadmaps => _roadmaps;
  String? get activeRoadmapId => _activeRoadmapId;
  int get streakCount => _streakCount;
  double get timeInvested => _timeInvested;
  String get username => _username;
  bool get isLoading => _isLoading;

  Roadmap? get activeRoadmap {
    if (_activeRoadmapId == null || _roadmaps.isEmpty) return null;
    return _roadmaps.firstWhere(
      (r) => r.id == _activeRoadmapId,
      orElse: () => _roadmaps.first,
    );
  }

  // --- INITIALIZATION ---
  
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    await StorageService.init();
    _roadmaps = StorageService.loadRoadmaps();
    _activeRoadmapId = StorageService.loadActiveRoadmapId();
    _streakCount = StorageService.loadStreak();
    _timeInvested = StorageService.loadTimeInvested();
    _username = StorageService.loadUserName();

    // Verify streak validity on startup
    _verifyStreakOnStartup();

    _isLoading = false;
    notifyListeners();
  }

  // --- ACTIONS ---

  Future<Roadmap> createRoadmap({
    required String goal,
    required String level,
    required String dailyTime,
    required List<String> preferences,
  }) async {
    _isLoading = true;
    notifyListeners();

    // Simulate AI computing delay for micro-animations to run
    await Future.delayed(const Duration(milliseconds: 3000));

    final roadmap = AIGenerator.generate(
      goal: goal,
      level: level,
      dailyTime: dailyTime,
      preferences: preferences,
    );

    _roadmaps.add(roadmap);
    _activeRoadmapId = roadmap.id;

    await StorageService.saveRoadmaps(_roadmaps);
    await StorageService.saveActiveRoadmapId(roadmap.id);

    // Give user some initial simulated hours if it's their first time
    if (_timeInvested == 0.0) {
      _timeInvested = 15.0; // matching 38% of typical 42hr default
      await StorageService.saveTimeInvested(_timeInvested);
    }
    if (_streakCount == 0) {
      _streakCount = 3; // start with a small realistic streak
      await StorageService.saveStreak(_streakCount);
      StorageService.saveLastActiveDate(DateTime.now().toIso8601String());
    }

    _isLoading = false;
    notifyListeners();
    return roadmap;
  }

  Future<void> selectRoadmap(String id) async {
    _activeRoadmapId = id;
    await StorageService.saveActiveRoadmapId(id);
    notifyListeners();
  }

  Future<void> deleteRoadmap(String id) async {
    _roadmaps.removeWhere((r) => r.id == id);
    if (_activeRoadmapId == id) {
      _activeRoadmapId = _roadmaps.isNotEmpty ? _roadmaps.first.id : null;
    }
    await StorageService.saveRoadmaps(_roadmaps);
    if (_activeRoadmapId != null) {
      await StorageService.saveActiveRoadmapId(_activeRoadmapId!);
    } else {
      final SharedPreferences prefs = StorageService.prefs;
      await prefs.remove('skillpath_active_id');
    }
    notifyListeners();
  }

  Future<void> toggleSubtopic(
    String roadmapId,
    String sectionId,
    String topicId,
    String subtopicId,
  ) async {
    final roadmapIndex = _roadmaps.indexWhere((r) => r.id == roadmapId);
    if (roadmapIndex == -1) return;

    final roadmap = _roadmaps[roadmapIndex];
    for (var section in roadmap.sections) {
      if (section.id == sectionId) {
        for (var topic in section.topics) {
          if (topic.id == topicId) {
            for (var subtopic in topic.subtopics) {
              if (subtopic.id == subtopicId) {
                final oldState = subtopic.isCompleted;
                subtopic.isCompleted = !subtopic.isCompleted;

                // Award hours on check, remove on uncheck
                if (subtopic.isCompleted && !oldState) {
                  _timeInvested += 1.5; // average 1.5 hour study block
                  _updateStreakOnActivity();
                } else if (!subtopic.isCompleted && oldState) {
                  _timeInvested = (_timeInvested - 1.5).clamp(0.0, double.infinity);
                }
              }
            }
          }
        }
      }
    }

    roadmap.recalculateProgress();
    await StorageService.saveRoadmaps(_roadmaps);
    await StorageService.saveTimeInvested(_timeInvested);
    notifyListeners();
  }

  Future<void> completeQuiz(
    String roadmapId,
    String sectionId,
    String topicId,
    int score,
  ) async {
    final roadmapIndex = _roadmaps.indexWhere((r) => r.id == roadmapId);
    if (roadmapIndex == -1) return;

    final roadmap = _roadmaps[roadmapIndex];
    for (var section in roadmap.sections) {
      if (section.id == sectionId) {
        for (var topic in section.topics) {
          if (topic.id == topicId) {
            topic.quiz.isCompleted = true;
            topic.quiz.score = score;
            
            // Successfully passing a quiz adds time
            _timeInvested += 2.0;
            _updateStreakOnActivity();
          }
        }
      }
    }

    roadmap.recalculateProgress();
    await StorageService.saveRoadmaps(_roadmaps);
    await StorageService.saveTimeInvested(_timeInvested);
    notifyListeners();
  }

  Future<void> updateUsername(String newName) async {
    _username = newName;
    await StorageService.saveUserName(newName);
    notifyListeners();
  }

  Future<void> resetAll() async {
    _isLoading = true;
    notifyListeners();

    await StorageService.clearAll();
    _roadmaps = [];
    _activeRoadmapId = null;
    _streakCount = 0;
    _timeInvested = 0.0;
    _username = 'Lucky';

    _isLoading = false;
    notifyListeners();
  }

  // --- STREAK MANAGEMENT INTERNAL LOGIC ---

  void _verifyStreakOnStartup() {
    final lastActiveStr = StorageService.loadLastActiveDate();
    if (lastActiveStr == null) return;

    final lastActiveDate = DateTime.parse(lastActiveStr);
    final now = DateTime.now();
    final difference = now.difference(lastActiveDate).inDays;

    // If more than 24 hours have passed since yesterday, reset streak
    // (Allow a buffer of 48 hours for daily completion window)
    if (difference > 2) {
      _streakCount = 0;
      StorageService.saveStreak(_streakCount);
    }
  }

  void _updateStreakOnActivity() {
    final lastActiveStr = StorageService.loadLastActiveDate();
    final now = DateTime.now();
    final todayStr = DateTime(now.year, now.month, now.day).toIso8601String();

    if (lastActiveStr == null) {
      _streakCount = 1;
      StorageService.saveStreak(_streakCount);
      StorageService.saveLastActiveDate(todayStr);
      return;
    }

    final lastActiveDate = DateTime.parse(lastActiveStr);
    final lastActiveDay = DateTime(lastActiveDate.year, lastActiveDate.month, lastActiveDate.day);
    final todayDay = DateTime(now.year, now.month, now.day);
    
    final diffInDays = todayDay.difference(lastActiveDay).inDays;

    if (diffInDays == 1) {
      // Completed on consecutive day
      _streakCount += 1;
      StorageService.saveStreak(_streakCount);
      StorageService.saveLastActiveDate(todayStr);
    } else if (diffInDays > 1) {
      // Streak broken, reset to 1
      _streakCount = 1;
      StorageService.saveStreak(_streakCount);
      StorageService.saveLastActiveDate(todayStr);
    }
    // If diffInDays == 0, they already did activity today, do not increment streak again
  }
}
