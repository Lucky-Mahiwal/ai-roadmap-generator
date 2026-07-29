import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/roadmap_provider.dart';
import '../dashboard/dashboard_shell.dart';
import '../../widgets/premium_card.dart';

class GeneratingScreen extends StatefulWidget {
  final String goal;
  final String level;
  final String dailyTime;
  final List<String> preferences;

  const GeneratingScreen({
    super.key,
    required this.goal,
    required this.level,
    required this.dailyTime,
    required this.preferences,
  });

  @override
  State<GeneratingScreen> createState() => _GeneratingScreenState();
}

class _GeneratingScreenState extends State<GeneratingScreen> {
  int _statusIndex = 0;
  Timer? _timer;
  bool _isSuccess = false;
  bool _hasStarted = false;

  final List<String> _statuses = [
    'Synthesizing career path requirements...',
    'Calibrating learning schedules for target hours...',
    'Assembling modular topics and syllabus outline...',
    'Generating interactive quiz questions...',
    'Structuring custom project metrics...',
    'Polishing final roadmap layout...',
  ];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasStarted) {
      _hasStarted = true;
      _triggerGeneration();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(milliseconds: 700), (timer) {
      if (_statusIndex < _statuses.length - 1) {
        setState(() {
          _statusIndex++;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  Future<void> _triggerGeneration() async {
    try {
      final provider = Provider.of<RoadmapProvider>(context, listen: false);
      // Wait for AI generation (contains a 3-second simulation delay inside provider)
      await provider.createRoadmap(
        goal: widget.goal,
        level: widget.level,
        dailyTime: widget.dailyTime,
        preferences: widget.preferences,
      );
      setState(() {
        _isSuccess = true;
      });
    } catch (e) {
      // Handle error gracefully
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to generate roadmap: $e')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: _isSuccess ? _buildSuccessView() : _buildGeneratingView(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneratingView() {
    return Column(
      key: const ValueKey('generating'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // AI pulsing circle animation
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(seconds: 3),
          builder: (context, value, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF6366F1).withOpacity(0.1),
                  ),
                ),
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 4.0,
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
                    backgroundColor: const Color(0xFFEEF2FF),
                  ),
                ),
                const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFF6366F1),
                  size: 32,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 40),
        const Text(
          'Generating Your Roadmap',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        // Fading text updates
        SizedBox(
          height: 40,
          child: Text(
            _statuses[_statusIndex],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessView() {
    return Column(
      key: const ValueKey('success'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Celebrating mockup card
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withOpacity(0.1),
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Rotating/pulsing star decor
              const Positioned(
                top: 30,
                right: 35,
                child: Icon(Icons.star, color: Color(0xFFFBBF24), size: 20),
              ),
              const Positioned(
                bottom: 40,
                left: 35,
                child: Icon(Icons.star, color: Color(0xFFFBBF24), size: 16),
              ),
              // Main check illustration
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Color(0xFFD1FAE5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Color(0xFF059669),
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'AI Generation Ready',
                      style: TextStyle(
                        color: Color(0xFF4F46E5),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        const Text(
          'Roadmap Generated! 🎉',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Your personalized roadmap is ready.\nLet\'s start your learning journey.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey.shade600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 48),
        GradientButton(
          text: 'View Roadmap',
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const DashboardShell()),
              (route) => false,
            );
          },
        ),
      ],
    );
  }
}
