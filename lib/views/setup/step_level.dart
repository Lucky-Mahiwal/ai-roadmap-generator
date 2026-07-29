import 'package:flutter/material.dart';

class StepLevel extends StatelessWidget {
  final String selectedLevel;
  final Function(String) onLevelSelected;

  const StepLevel({
    super.key,
    required this.selectedLevel,
    required this.onLevelSelected,
  });

  final List<Map<String, dynamic>> _levels = const [
    {
      'title': 'Beginner',
      'description': 'I\'m just getting started. Need core fundamentals first.',
      'icon': Icons.keyboard_double_arrow_up,
    },
    {
      'title': 'Intermediate',
      'description': 'I know the basics. Ready to build features.',
      'icon': Icons.school_outlined,
    },
    {
      'title': 'Advanced',
      'description': 'I have good experience. Want deep dives & optimization.',
      'icon': Icons.psychology_outlined,
    },
    {
      'title': 'Expert',
      'description': 'I\'m very experienced. Target architectural engineering.',
      'icon': Icons.workspace_premium_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'What is your current level?',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'This helps us personalize and scale the complexity of your roadmap.',
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: ListView.builder(
            itemCount: _levels.length,
            itemBuilder: (context, index) {
              final lvl = _levels[index];
              final isSelected = selectedLevel == lvl['title'];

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
                      onLevelSelected(lvl['title'] as String);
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
                        lvl['icon'] as IconData,
                        color: isSelected ? const Color(0xFF6366F1) : Colors.grey.shade600,
                      ),
                    ),
                    title: Text(
                      lvl['title'] as String,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFF374151),
                      ),
                    ),
                    subtitle: Text(
                      lvl['description'] as String,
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
