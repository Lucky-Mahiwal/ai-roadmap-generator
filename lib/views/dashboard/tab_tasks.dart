import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/roadmap_provider.dart';

class TasksTab extends StatelessWidget {
  const TasksTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<RoadmapProvider>(
      builder: (context, provider, child) {
        final roadmap = provider.activeRoadmap;
        if (roadmap == null) {
          return const Center(child: Text('No active roadmap.'));
        }

        // Gather all incomplete subtopics
        final List<Map<String, dynamic>> incompleteSubtopics = [];

        for (var section in roadmap.sections) {
          for (var topic in section.topics) {
            for (var subtopic in topic.subtopics) {
              if (!subtopic.isCompleted) {
                incompleteSubtopics.add({
                  'sectionId': section.id,
                  'sectionTitle': section.title,
                  'topicId': topic.id,
                  'topicTitle': topic.title,
                  'subtopic': subtopic,
                });
              }
            }
          }
        }

        if (incompleteSubtopics.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Color(0xFFD1FAE5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.celebration, color: Color(0xFF059669), size: 48),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'All Caught Up! 🎉',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'You have completed all current subtopics in this roadmap. Try generating a new path or completing quizzes!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 14, height: 1.4),
                  ),
                ],
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Action Items',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1F2937)),
              ),
              const SizedBox(height: 4),
              Text(
                'Complete these subtopics to boost your knowledge and streak.',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: incompleteSubtopics.length,
                  itemBuilder: (context, index) {
                    final item = incompleteSubtopics[index];
                    final sectionId = item['sectionId'] as String;
                    final topicId = item['topicId'] as String;
                    final subtopic = item['subtopic'];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF3F4F6)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.01),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: CheckboxListTile(
                          activeColor: const Color(0xFF6366F1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          title: Text(
                            subtopic.title,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
                          ),
                          subtitle: Text(
                            '${item['topicTitle']} • ${item['sectionTitle']}',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                          ),
                          value: subtopic.isCompleted,
                          onChanged: (bool? val) {
                            if (val != null) {
                              provider.toggleSubtopic(
                                roadmap.id,
                                sectionId,
                                topicId,
                                subtopic.id,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Marked "${subtopic.title}" as complete!'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
