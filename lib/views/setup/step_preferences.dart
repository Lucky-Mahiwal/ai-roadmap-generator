import 'package:flutter/material.dart';

class StepPreferences extends StatelessWidget {
  final List<String> selectedPreferences;
  final Function(String, bool) onPreferenceToggled;

  const StepPreferences({
    super.key,
    required this.selectedPreferences,
    required this.onPreferenceToggled,
  });

  final List<Map<String, dynamic>> _preferencesList = const [
    {
      'name': 'Include Projects',
      'description': 'Inject intermediate & capstone projects into your learning path.',
      'icon': Icons.folder_outlined,
    },
    {
      'name': 'Include DSA',
      'description': 'Add core computer science Data Structures & Algorithms.',
      'icon': Icons.schema_outlined,
    },
    {
      'name': 'Include System Design',
      'description': 'Learn about scalability, load balancing, caching, and infrastructure.',
      'icon': Icons.hub_outlined,
    },
    {
      'name': 'Include DevOps',
      'description': 'Incorporate Docker, CI/CD pipelines, and cloud deployment setups.',
      'icon': Icons.cloud_done_outlined,
    },
    {
      'name': 'Include AI/ML',
      'description': 'Integrate AI model integrations, vector DBs, and prompt engineering.',
      'icon': Icons.model_training_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select your preferences',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'We\'ll customize your roadmap with these selected modules.',
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: ListView.builder(
            itemCount: _preferencesList.length,
            itemBuilder: (context, index) {
              final pref = _preferencesList[index];
              final name = pref['name'] as String;
              final isSelected = selectedPreferences.contains(name);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF6366F1) : Colors.grey.shade200,
                      width: 1.0,
                    ),
                  ),
                  child: ListTile(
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
                        pref['icon'] as IconData,
                        color: isSelected ? const Color(0xFF6366F1) : Colors.grey.shade600,
                      ),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF374151),
                      ),
                    ),
                    subtitle: Text(
                      pref['description'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    trailing: Switch.adaptive(
                      value: isSelected,
                      activeColor: const Color(0xFF6366F1),
                      activeTrackColor: const Color(0xFFEEF2FF),
                      onChanged: (bool value) {
                        onPreferenceToggled(name, value);
                      },
                    ),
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
