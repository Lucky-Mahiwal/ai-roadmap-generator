import 'package:flutter/material.dart';
import 'step_goal.dart';
import 'step_level.dart';
import 'step_time.dart';
import 'step_preferences.dart';
import 'generating_screen.dart';

class SetupFlow extends StatefulWidget {
  const SetupFlow({super.key});

  @override
  State<SetupFlow> createState() => _SetupFlowState();
}

class _SetupFlowState extends State<SetupFlow> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Selected parameters
  String _selectedGoal = 'Full Stack Web Developer';
  String _customGoalText = '';
  String _selectedLevel = 'Intermediate';
  String _selectedTime = '2-4 hours';
  final List<String> _selectedPreferences = ['Include Projects', 'Include DSA'];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Proceed to generation
      final String finalGoal = _selectedGoal == 'Other / Custom' && _customGoalText.trim().isNotEmpty
          ? _customGoalText.trim()
          : _selectedGoal;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GeneratingScreen(
            goal: finalGoal,
            level: _selectedLevel,
            dailyTime: _selectedTime,
            preferences: _selectedPreferences,
          ),
        ),
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FAFB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F2937)),
          onPressed: _prevStep,
        ),
        title: const Text(
          'Create Your Roadmap',
          style: TextStyle(
            color: Color(0xFF1F2937),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              // Beautiful Custom Step Indicator
              _buildStepIndicator(),
              const SizedBox(height: 32),

              // Page contents
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    StepGoal(
                      selectedGoal: _selectedGoal,
                      onGoalSelected: (val) {
                        setState(() {
                          _selectedGoal = val;
                        });
                      },
                      customGoalText: _customGoalText,
                      onCustomGoalTextChanged: (val) {
                        setState(() {
                          _customGoalText = val;
                        });
                      },
                    ),
                    StepLevel(
                      selectedLevel: _selectedLevel,
                      onLevelSelected: (val) {
                        setState(() {
                          _selectedLevel = val;
                        });
                      },
                    ),
                    StepTime(
                      selectedTime: _selectedTime,
                      onTimeSelected: (val) {
                        setState(() {
                          _selectedTime = val;
                        });
                      },
                    ),
                    StepPreferences(
                      selectedPreferences: _selectedPreferences,
                      onPreferenceToggled: (name, isSelected) {
                        setState(() {
                          if (isSelected) {
                            if (!_selectedPreferences.contains(name)) {
                              _selectedPreferences.add(name);
                            }
                          } else {
                            _selectedPreferences.remove(name);
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),

              // Bottom Button Row
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: ElevatedButton(
                  onPressed: _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    _currentStep == 3 ? 'Generate Roadmap ✨' : 'Next',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    final List<String> stepNames = ['Goal', 'Level', 'Time', 'Preferences'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(4, (index) {
        final isActive = index == _currentStep;
        final isCompleted = index < _currentStep;

        return Expanded(
          child: Row(
            children: [
              // Circle with number or check
              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFF6366F1)
                          : (isActive ? const Color(0xFF6366F1) : Colors.white),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isCompleted || isActive
                            ? const Color(0xFF6366F1)
                            : Colors.grey.shade300,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: isActive || isCompleted
                                    ? Colors.white
                                    : Colors.grey.shade500,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    stepNames[index],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isActive || isCompleted ? FontWeight.bold : FontWeight.normal,
                      color: isActive
                          ? const Color(0xFF6366F1)
                          : (isCompleted ? const Color(0xFF4F46E5) : Colors.grey.shade400),
                    ),
                  ),
                ],
              ),
              // Connecting line (except last element)
              if (index < 3)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Container(
                      height: 3,
                      color: isCompleted ? const Color(0xFF6366F1) : Colors.grey.shade200,
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
