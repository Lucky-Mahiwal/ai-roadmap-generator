import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/roadmap_provider.dart';
import '../../models/roadmap.dart';
import '../../widgets/premium_card.dart';

class QuizView extends StatefulWidget {
  final String roadmapId;
  final String sectionId;
  final String topicId;

  const QuizView({
    super.key,
    required this.roadmapId,
    required this.sectionId,
    required this.topicId,
  });

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int _currentQuestionIndex = 0;
  int? _selectedAnswerIndex;
  bool _isAnswerSubmitted = false;
  int _score = 0;
  bool _quizFinished = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<RoadmapProvider>(
      builder: (context, provider, child) {
        final roadmap = provider.activeRoadmap;
        if (roadmap == null) return const Scaffold(body: Center(child: Text('No active roadmap.')));

        // Locate the topic
        RoadmapTopic? topic;
        for (var sec in roadmap.sections) {
          if (sec.id == widget.sectionId) {
            for (var top in sec.topics) {
              if (top.id == widget.topicId) {
                topic = top;
                break;
              }
            }
          }
        }

        if (topic == null) return const Scaffold(body: Center(child: Text('Topic not found.')));

        final quiz = topic.quiz;
        final questions = quiz.questions;

        if (questions.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Quiz')),
            body: const Center(child: Text('No questions found for this topic.')),
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF9FAFB),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Color(0xFF1F2937)),
              onPressed: () => _confirmExit(context),
            ),
            title: Text(
              topic.title,
              style: const TextStyle(
                color: Color(0xFF1F2937),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _quizFinished
                  ? _buildResultsView(provider, questions.length)
                  : _buildQuestionView(questions),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuestionView(List<QuizQuestion> questions) {
    final question = questions[_currentQuestionIndex];

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Linear progress indicator
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / questions.length,
              minHeight: 6,
              backgroundColor: const Color(0xFFEEF2FF),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
            ),
          ),
          const SizedBox(height: 24),

          // Question count
          Text(
            'QUESTION ${_currentQuestionIndex + 1} OF ${questions.length}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6366F1),
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 12),

          // Question statement
          Text(
            question.question,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 32),

          // Options list
          Expanded(
            child: ListView.builder(
              itemCount: question.options.length,
              itemBuilder: (context, idx) {
                final optionText = question.options[idx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _buildOptionButton(idx, optionText, question.correctIndex),
                );
              },
            ),
          ),

          // Submit / Next action button
          GradientButton(
            text: _isAnswerSubmitted
                ? (_currentQuestionIndex == questions.length - 1 ? 'Finish Quiz' : 'Next Question')
                : 'Submit Answer',
            onPressed: _selectedAnswerIndex == null
                ? () {} // do nothing, keep disabled visual
                : () {
                    if (!_isAnswerSubmitted) {
                      setState(() {
                        _isAnswerSubmitted = true;
                        if (_selectedAnswerIndex == question.correctIndex) {
                          _score++;
                        }
                      });
                    } else {
                      if (_currentQuestionIndex < questions.length - 1) {
                        setState(() {
                          _currentQuestionIndex++;
                          _selectedAnswerIndex = null;
                          _isAnswerSubmitted = false;
                        });
                      } else {
                        setState(() {
                          _quizFinished = true;
                        });
                      }
                    }
                  },
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(int idx, String optionText, int correctIdx) {
    final bool isSelected = _selectedAnswerIndex == idx;
    
    Color borderCol = Colors.grey.shade200;
    Color bgCol = Colors.white;
    Color textCol = const Color(0xFF374151);

    if (_isAnswerSubmitted) {
      if (idx == correctIdx) {
        // Correct option turns green
        borderCol = const Color(0xFF10B981);
        bgCol = const Color(0xFFD1FAE5).withOpacity(0.5);
        textCol = const Color(0xFF065F46);
      } else if (isSelected) {
        // Selected incorrect option turns red
        borderCol = const Color(0xFFEF4444);
        bgCol = const Color(0xFFFEE2E2).withOpacity(0.5);
        textCol = const Color(0xFF991B1B);
      }
    } else if (isSelected) {
      // Normal selection border
      borderCol = const Color(0xFF6366F1);
      bgCol = const Color(0xFFEEF2FF);
      textCol = const Color(0xFF4F46E5);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: bgCol,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderCol,
          width: isSelected || (_isAnswerSubmitted && idx == correctIdx) ? 2.0 : 1.0,
        ),
      ),
      child: ListTile(
        onTap: _isAnswerSubmitted
            ? null
            : () {
                setState(() {
                  _selectedAnswerIndex = idx;
                });
              },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF6366F1)
                : (_isAnswerSubmitted && idx == correctIdx ? const Color(0xFF10B981) : Colors.white),
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF6366F1)
                  : (_isAnswerSubmitted && idx == correctIdx ? const Color(0xFF10B981) : Colors.grey.shade300),
              width: 1.5,
            ),
          ),
          child: Center(
            child: isSelected || (_isAnswerSubmitted && idx == correctIdx)
                ? Icon(
                    _isAnswerSubmitted && idx == correctIdx ? Icons.check : Icons.circle,
                    size: 14,
                    color: Colors.white,
                  )
                : Text(
                    String.fromCharCode(65 + idx), // A, B, C, D
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade500),
                  ),
          ),
        ),
        title: Text(
          optionText,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: textCol,
          ),
        ),
      ),
    );
  }

  Widget _buildResultsView(RoadmapProvider provider, int totalQuestions) {
    final bool isPassed = _score >= (totalQuestions / 2).ceil();

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Congratulatory Visual Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: (isPassed ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withOpacity(0.08),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isPassed ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPassed ? Icons.emoji_events : Icons.sentiment_very_dissatisfied,
                    color: isPassed ? const Color(0xFF059669) : const Color(0xFFDC2626),
                    size: 48,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isPassed ? 'Topic Mastered! 🎉' : 'Keep Learning!',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                ),
                const SizedBox(height: 8),
                Text(
                  isPassed
                      ? 'Congratulations! You passed the topic quiz and successfully updated your roadmap progress.'
                      : 'You did not score enough to pass. Read the subtopics again and retry to complete the topic!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildResultMetric('Score', '$_score/$totalQuestions'),
                    _buildResultMetric('XP Gained', isPassed ? '+150 XP' : '0 XP'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // Actions
          GradientButton(
            text: isPassed ? 'Finish Quiz' : 'Try Again',
            onPressed: () {
              if (isPassed) {
                // Save quiz completion to provider
                provider.completeQuiz(widget.roadmapId, widget.sectionId, widget.topicId, _score);
                Navigator.pop(context);
              } else {
                // Retry state reset
                setState(() {
                  _currentQuestionIndex = 0;
                  _selectedAnswerIndex = null;
                  _isAnswerSubmitted = false;
                  _score = 0;
                  _quizFinished = false;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResultMetric(String label, String val) {
    return Column(
      children: [
        Text(
          val,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  void _confirmExit(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Exit Quiz?'),
          content: const Text('Your current answers and quiz progress will be lost. Do you want to quit?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // pop dialog
                Navigator.pop(context); // pop quiz
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
              child: const Text('Quit Quiz', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
