import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/roadmap_provider.dart';
import '../../models/roadmap.dart';
import '../topics/topic_details.dart';
import '../../widgets/premium_card.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Consumer<RoadmapProvider>(
      builder: (context, provider, child) {
        final roadmap = provider.activeRoadmap;
        final name = auth.user?.name ?? provider.username;
        final streak = provider.streakCount;
        final hours = provider.timeInvested;

        if (roadmap == null) {
          return _buildEmptyState(context);
        }

        // Find active topic & next subtopic
        RoadmapTopic? currentTopic;
        RoadmapSubtopic? nextSubtopic;
        RoadmapSection? currentSection;
        
        // Find first in-progress or todo topic/subtopic
        for (var sec in roadmap.sections) {
          for (var top in sec.topics) {
            if (top.status == TopicStatus.inProgress) {
              currentTopic = top;
              currentSection = sec;
              break;
            }
          }
          if (currentTopic != null) break;
        }

        // If no in-progress topic, grab first todo
        if (currentTopic == null) {
          for (var sec in roadmap.sections) {
            for (var top in sec.topics) {
              if (top.status == TopicStatus.todo) {
                currentTopic = top;
                currentSection = sec;
                break;
              }
            }
            if (currentTopic != null) break;
          }
        }

        // Set next subtopic inside the current topic
        if (currentTopic != null) {
          for (var sub in currentTopic.subtopics) {
            if (!sub.isCompleted) {
              nextSubtopic = sub;
              break;
            }
          }
        }

        // Count totals
        int totalTopics = 0;
        int completedTopics = 0;
        for (var sec in roadmap.sections) {
          for (var top in sec.topics) {
            totalTopics++;
            if (top.status == TopicStatus.done) {
              completedTopics++;
            }
          }
        }
        int remainingTopics = totalTopics - completedTopics;

        final double overallProgress = roadmap.progress;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $name! 👋',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Target: ${roadmap.title}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade200),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.notifications_none, color: Color(0xFF475569)),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Stay focused! Dynamic notifications are active.')),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Core Progress Card with Radial Style / Gradient layout
                PremiumCard(
                  gradientColors: const [
                    Color(0xFF6366F1),
                    Color(0xFF4F46E5),
                  ],
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your Progress',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${(overallProgress * 100).toInt()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Keep going! You are doing great.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Radial Progress Mock
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: overallProgress,
                              strokeWidth: 8,
                              backgroundColor: Colors.white24,
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                            Text(
                              '${(overallProgress * 100).toInt()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Streak & Time Invested in a row
                Row(
                  children: [
                    Expanded(
                      child: PremiumCard(
                        padding: 16,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.local_fire_department, color: Color(0xFFD97706), size: 24),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Current Streak',
                                  style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$streak days 🔥',
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PremiumCard(
                        padding: 16,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF2FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.av_timer, color: Color(0xFF4F46E5), size: 24),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Time Invested',
                                  style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${hours.toInt()} hrs',
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Current Topic Card
                if (currentTopic != null) ...[
                  const Text(
                    'Current Topic',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 12),
                  PremiumCard(
                    padding: 16,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TopicDetails(
                            roadmapId: roadmap.id,
                            sectionId: currentSection!.id,
                            topicId: currentTopic!.id,
                          ),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6366F1).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.school, color: Color(0xFF6366F1)),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentTopic.title,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    currentSection?.title ?? '',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: Colors.grey),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // calculate progress of current topic
                        _buildTopicProgressBar(currentTopic),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // Next Up Card
                if (nextSubtopic != null && currentTopic != null && currentSection != null) ...[
                  const Text(
                    'Next Up',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 12),
                  PremiumCard(
                    padding: 16,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF3F4F6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.bookmark_outline, color: Color(0xFF6366F1), size: 20),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nextSubtopic.title,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Estimated: 1.5 hrs',
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.play_circle_fill, color: Color(0xFF6366F1), size: 36),
                          onPressed: () {
                            // Automatically check the item and toggle progress as a play shortcut
                            provider.toggleSubtopic(
                              roadmap.id,
                              currentSection!.id,
                              currentTopic!.id,
                              nextSubtopic!.id,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Completed "${nextSubtopic.title}"! (+1.5 hrs)'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Overview Metrics Card
                const Text(
                  'Roadmap Overview',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                ),
                const SizedBox(height: 12),
                PremiumCard(
                  padding: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildOverviewStat('$totalTopics', 'Total Topics'),
                      Container(width: 1, height: 40, color: Colors.grey.shade200),
                      _buildOverviewStat('$completedTopics', 'Completed'),
                      Container(width: 1, height: 40, color: Colors.grey.shade200),
                      _buildOverviewStat('$remainingTopics', 'Remaining'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.insights, size: 72, color: Colors.grey.shade300),
            const SizedBox(height: 24),
            const Text(
              'No Roadmaps Found',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Create a personalized AI roadmap to begin your learning tracking.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 32),
            GradientButton(
              text: 'Create Roadmap',
              onPressed: () {
                // Navigate back to setup
                Navigator.pushReplacementNamed(context, '/');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildTopicProgressBar(RoadmapTopic topic) {
    int total = topic.subtopics.length;
    int completed = topic.subtopics.where((s) => s.isCompleted).length;
    double progress = total == 0 ? 0.0 : completed / total;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${(progress * 100).toInt()}% Completed',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            Text(
              '$completed/$total subtopics',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: const Color(0xFFEEF2FF),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
          ),
        ),
      ],
    );
  }
}
