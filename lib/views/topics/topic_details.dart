import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/roadmap_provider.dart';
import '../../models/roadmap.dart';
import 'quiz_view.dart';
import '../../widgets/premium_card.dart';

class TopicDetails extends StatelessWidget {
  final String roadmapId;
  final String sectionId;
  final String topicId;

  const TopicDetails({
    super.key,
    required this.roadmapId,
    required this.sectionId,
    required this.topicId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FAFB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F2937)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Topic Details',
          style: TextStyle(
            color: Color(0xFF1F2937),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<RoadmapProvider>(
        builder: (context, provider, child) {
          final roadmap = provider.activeRoadmap;
          if (roadmap == null) {
            return const Center(child: Text('No active roadmap.'));
          }

          // Locate the specific topic
          RoadmapSection? targetSection;
          RoadmapTopic? topic;

          for (var sec in roadmap.sections) {
            if (sec.id == sectionId) {
              targetSection = sec;
              for (var top in sec.topics) {
                if (top.id == topicId) {
                  topic = top;
                  break;
                }
              }
            }
          }

          if (topic == null || targetSection == null) {
            return const Center(child: Text('Topic not found.'));
          }

          final int totalSub = topic.subtopics.length;
          final int completedSub = topic.subtopics.where((s) => s.isCompleted).length;
          final double progress = totalSub == 0 ? 0.0 : completedSub / totalSub;

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Topic Name & Tag
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6366F1).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.school, color: Color(0xFF6366F1), size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    topic.title,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1F2937),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    targetSection.title,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusBg(topic.status),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _getStatusText(topic.status),
                                style: TextStyle(
                                  color: _getStatusColor(topic.status),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Topic Description
                        Text(
                          topic.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Metrics Cards
                        Row(
                          children: [
                            Expanded(
                              child: PremiumCard(
                                padding: 12,
                                child: Column(
                                  children: [
                                    const Icon(Icons.grid_view_outlined, color: Color(0xFF6366F1), size: 20),
                                    const SizedBox(height: 6),
                                    Text(
                                      '$totalSub',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1F2937)),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text('Subtopics', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: PremiumCard(
                                padding: 12,
                                child: Column(
                                  children: [
                                    const Icon(Icons.hourglass_empty_outlined, color: Color(0xFF6366F1), size: 20),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${topic.estimatedHours}h',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1F2937)),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text('Est. Time', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: PremiumCard(
                                padding: 12,
                                child: Column(
                                  children: [
                                    const Icon(Icons.incomplete_circle_outlined, color: Color(0xFF6366F1), size: 20),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${(progress * 100).toInt()}%',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1F2937)),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text('Completed', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Subtopics checklist
                        const Text(
                          'Subtopics',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF374151),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Column(
                          children: List.generate(topic!.subtopics.length, (idx) {
                            final sub = topic!.subtopics[idx];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFF3F4F6)),
                                ),
                                child: CheckboxListTile(
                                  activeColor: const Color(0xFF6366F1),
                                  value: sub.isCompleted,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  title: Text(
                                    sub.title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: sub.isCompleted ? Colors.grey.shade500 : const Color(0xFF374151),
                                      decoration: sub.isCompleted ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  onChanged: (bool? val) {
                                    if (val != null) {
                                      provider.toggleSubtopic(
                                        roadmapId,
                                        sectionId,
                                        topicId,
                                        sub.id,
                                      );
                                    }
                                  },
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom Action Button (Take Quiz or Completed state)
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: _buildBottomActionButton(context, topic, provider),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getStatusBg(TopicStatus status) {
    if (status == TopicStatus.done) return const Color(0xFFD1FAE5);
    if (status == TopicStatus.inProgress) return const Color(0xFFEEF2FF);
    return const Color(0xFFF3F4F6);
  }

  Color _getStatusColor(TopicStatus status) {
    if (status == TopicStatus.done) return const Color(0xFF059669);
    if (status == TopicStatus.inProgress) return const Color(0xFF4F46E5);
    return Colors.grey.shade600;
  }

  String _getStatusText(TopicStatus status) {
    if (status == TopicStatus.done) return 'Completed';
    if (status == TopicStatus.inProgress) return 'In Progress';
    return 'To Do';
  }

  Widget _buildBottomActionButton(BuildContext context, RoadmapTopic topic, RoadmapProvider provider) {
    // If the quiz is already completed
    if (topic.quiz.isCompleted) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFA7F3D0)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified, color: Color(0xFF10B981), size: 24),
            const SizedBox(width: 12),
            Text(
              'Quiz Passed! Score: ${topic.quiz.score}/${topic.quiz.questions.length} 🎉',
              style: const TextStyle(
                color: Color(0xFF065F46),
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      );
    }

    // Check if all subtopics are completed before enabling the quiz
    final int completedSub = topic.subtopics.where((s) => s.isCompleted).length;
    final int totalSub = topic.subtopics.length;
    final bool allDone = completedSub == totalSub && totalSub > 0;

    return ElevatedButton(
      onPressed: allDone
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QuizView(
                    roadmapId: roadmapId,
                    sectionId: sectionId,
                    topicId: topicId,
                  ),
                ),
              );
            }
          : null, // disabled if subtopics are incomplete
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF6366F1),
        disabledBackgroundColor: Colors.grey.shade300,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: allDone ? 2 : 0,
      ),
      child: Text(
        allDone ? 'Take Topic Quiz 🎯' : 'Complete All Subtopics to Unlock Quiz',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: allDone ? Colors.white : Colors.grey.shade500,
        ),
      ),
    );
  }
}
