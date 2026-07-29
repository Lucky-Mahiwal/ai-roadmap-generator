import 'package:flutter/material.dart';

class StepTime extends StatelessWidget {
  final String selectedTime;
  final Function(String) onTimeSelected;

  const StepTime({
    super.key,
    required this.selectedTime,
    required this.onTimeSelected,
  });

  final List<Map<String, dynamic>> _times = const [
    {
      'title': '1-2 hours',
      'description': 'Light learning. Great for hobbies & part-time projects.',
      'icon': Icons.lightbulb_outline,
    },
    {
      'title': '2-4 hours',
      'description': 'Moderate learning. Recommended balance for working professionals.',
      'icon': Icons.alarm_outlined,
    },
    {
      'title': '4-6 hours',
      'description': 'Focused learning. Designed for career switchers & students.',
      'icon': Icons.av_timer_outlined,
    },
    {
      'title': '6+ hours',
      'description': 'Intensive learning. Fast-tracked boot camp experience.',
      'icon': Icons.rocket_launch_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'How much time can you invest daily?',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Be realistic to get the best roadmap schedule and weekly target pacing.',
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: ListView.builder(
            itemCount: _times.length,
            itemBuilder: (context, index) {
              final tm = _times[index];
              final isSelected = selectedTime == tm['title'];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFEEF2FF) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF6366F1) : Colors.grey.shade200,
                      width: isSelected ? 2.0 : 1.0,
                    ),
                  ),
                  child: ListTile(
                    onTap: () {
                      onTimeSelected(tm['title'] as String);
                    },
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF6366F1).withOpacity(0.1)
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        tm['icon'] as IconData,
                        color: isSelected ? const Color(0xFF6366F1) : Colors.grey.shade600,
                      ),
                    ),
                    title: Text(
                      tm['title'] as String,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFF374151),
                      ),
                    ),
                    subtitle: Text(
                      tm['description'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: Color(0xFF6366F1))
                        : null,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
