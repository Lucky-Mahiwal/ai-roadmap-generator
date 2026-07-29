import 'package:flutter/material.dart';

class StepGoal extends StatefulWidget {
  final String selectedGoal;
  final Function(String) onGoalSelected;
  final String customGoalText;
  final Function(String) onCustomGoalTextChanged;

  const StepGoal({
    super.key,
    required this.selectedGoal,
    required this.onGoalSelected,
    required this.customGoalText,
    required this.onCustomGoalTextChanged,
  });

  @override
  State<StepGoal> createState() => _StepGoalState();
}

class _StepGoalState extends State<StepGoal> {
  final TextEditingController _customController = TextEditingController();

  final List<Map<String, dynamic>> _goals = [
    {
      'title': 'Full Stack Web Developer',
      'subtitle': 'Learn frontend, backend and databases',
      'icon': Icons.dns_outlined,
    },
    {
      'title': 'Data Scientist',
      'subtitle': 'Learn data analysis, ML and AI',
      'icon': Icons.bar_chart_outlined,
    },
    {
      'title': 'Mobile App Developer',
      'subtitle': 'Build Android and iOS apps',
      'icon': Icons.phone_iphone_outlined,
    },
    {
      'title': 'Competitive Programmer',
      'subtitle': 'Improve DSA and problem solving',
      'icon': Icons.code_outlined,
    },
    {
      'title': 'Other / Custom',
      'subtitle': 'Specify your own goal',
      'icon': Icons.edit_note_outlined,
    },
  ];

  @override
  void initState() {
    super.initState();
    _customController.text = widget.customGoalText;
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'What is your goal?',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose your primary learning goal.',
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: ListView.builder(
            itemCount: _goals.length,
            itemBuilder: (context, index) {
              final goal = _goals[index];
              final isSelected = widget.selectedGoal == goal['title'];

              return Column(
                children: [
                  Container(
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
                        widget.onGoalSelected(goal['title']);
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
                          goal['icon'] as IconData,
                          color: isSelected ? const Color(0xFF6366F1) : Colors.grey.shade600,
                        ),
                      ),
                      title: Text(
                        goal['title'] as String,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFF374151),
                        ),
                      ),
                      subtitle: Text(
                        goal['subtitle'] as String,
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
                  const SizedBox(height: 12),
                  if (goal['title'] == 'Other / Custom' && isSelected) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: TextField(
                        controller: _customController,
                        onChanged: widget.onCustomGoalTextChanged,
                        decoration: InputDecoration(
                          hintText: 'Enter your custom goal (e.g. Cyber Security Specialist)',
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
