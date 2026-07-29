import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/roadmap_provider.dart';
import '../../models/roadmap.dart';
import '../topics/topic_details.dart';

class RoadmapTab extends StatefulWidget {
  const RoadmapTab({super.key});

  @override
  State<RoadmapTab> createState() => _RoadmapTabState();
}

class _RoadmapTabState extends State<RoadmapTab> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return Consumer<RoadmapProvider>(
      builder: (context, provider, child) {
        final roadmap = provider.activeRoadmap;

        if (roadmap == null) {
          return const Center(child: Text('Create a roadmap first.'));
        }

        return Column(
          children: [
            // Filter Selector Header
            _buildFilterBar(),

            // Accordion Roadmap List
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                itemCount: roadmap.sections.length,
                itemBuilder: (context, sectionIndex) {
                  final section = roadmap.sections[sectionIndex];
                  
                  // Filter topics
                  final filteredTopics = section.topics.where((topic) {
                    if (_selectedFilter == 'All') return true;
                    if (_selectedFilter == 'To Do') return topic.status == TopicStatus.todo;
                    if (_selectedFilter == 'In Progress') return topic.status == TopicStatus.inProgress;
                    if (_selectedFilter == 'Done') return topic.status == TopicStatus.done;
                    return true;
                  }).toList();

                  // Hide sections with no matching topics if filter is not 'All'
                  if (_selectedFilter != 'All' && filteredTopics.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF3F4F6)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        children: [
                          // Section Accordion Header
                          ListTile(
                            onTap: () {
                              setState(() {
                                section.isExpanded = !section.isExpanded;
                              });
                            },
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                            title: Text(
                              section.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: section.isExpanded ? const Color(0xFF4F46E5) : const Color(0xFF1F2937),
                              ),
                            ),
                            trailing: Icon(
                              section.isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                              color: Colors.grey.shade500,
                            ),
                          ),

                          // Nested topics (animated collapse)
                          AnimatedCrossFade(
                            firstChild: const SizedBox.shrink(),
                            secondChild: Container(
                              color: const Color(0xFFFAFAFA),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Column(
                                children: List.generate(filteredTopics.length, (idx) {
                                  final topic = filteredTopics[idx];
                                  return _buildTopicRow(context, roadmap.id, section.id, topic);
                                }),
                              ),
                            ),
                            crossFadeState: section.isExpanded
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            duration: const Duration(milliseconds: 250),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterBar() {
    final filters = ['All', 'To Do', 'In Progress', 'Done'];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: filters.map((f) {
            final isSelected = _selectedFilter == f;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedFilter = f;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF6366F1) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF6366F1) : Colors.grey.shade200,
                    ),
                  ),
                  child: Text(
                    f,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTopicRow(BuildContext context, String roadmapId, String sectionId, RoadmapTopic topic) {
    Color statusColor;
    IconData statusIcon;

    switch (topic.status) {
      case TopicStatus.todo:
        statusColor = Colors.grey.shade400;
        statusIcon = Icons.radio_button_unchecked;
        break;
      case TopicStatus.inProgress:
        statusColor = const Color(0xFF6366F1);
        statusIcon = Icons.hourglass_empty;
        break;
      case TopicStatus.done:
        statusColor = const Color(0xFF10B981);
        statusIcon = Icons.check_circle;
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TopicDetails(
                roadmapId: roadmapId,
                sectionId: sectionId,
                topicId: topic.id,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              // Checkbox indicator
              Icon(statusIcon, color: statusColor, size: 22),
              const SizedBox(width: 14),
              // Topic details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${topic.subtopics.length} subtopics • ${topic.estimatedHours} hrs',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              if (topic.status == TopicStatus.inProgress)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'In Progress',
                    style: TextStyle(color: Color(0xFF4F46E5), fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

extension ColorShadeExtension on Colors {
  static Color get shade150 => const Color(0xFFF3F4F6);
}
