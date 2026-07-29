import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/roadmap_provider.dart';
import '../../widgets/custom_charts.dart';
import '../../widgets/premium_card.dart';

class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key});

  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> {
  String _selectedPeriod = 'Month';

  @override
  Widget build(BuildContext context) {
    return Consumer<RoadmapProvider>(
      builder: (context, provider, child) {
        final roadmap = provider.activeRoadmap;
        final double progressVal = roadmap?.progress ?? 0.38;
        final double hoursVal = provider.timeInvested;

        // Dynamic chart points based on period and active provider progress
        List<double> linePoints = [];
        List<String> lineLabels = [];
        List<double> barPoints = [];
        List<String> barLabels = [];
        String progressSubText = '';
        String hoursSubText = '';

        if (_selectedPeriod == 'Week') {
          lineLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
          linePoints = [
            progressVal * 0.4,
            progressVal * 0.5,
            progressVal * 0.6,
            progressVal * 0.75,
            progressVal * 0.85,
            progressVal * 0.9,
            progressVal,
          ];
          barLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
          barPoints = [1.5, 2.0, 0.5, 3.5, 2.0, 1.0, 4.5];
          progressSubText = '+4% from yesterday';
          hoursSubText = 'Avg 2.1 hrs / day';
        } else if (_selectedPeriod == 'Month') {
          lineLabels = ['May 1', 'May 8', 'May 15', 'May 22', 'May 29'];
          linePoints = [
            progressVal * 0.3,
            progressVal * 0.5,
            progressVal * 0.68,
            progressVal * 0.85,
            progressVal,
          ];
          barLabels = ['Wk 1', 'Wk 2', 'Wk 3', 'Wk 4', 'Wk 5'];
          barPoints = [8.0, 12.0, 6.5, 10.0, hoursVal.clamp(2.0, 16.0)];
          progressSubText = '+12% from last month';
          hoursSubText = '+8 hrs from last month';
        } else if (_selectedPeriod == '3 Months') {
          lineLabels = ['Mar', 'Apr', 'May'];
          linePoints = [
            progressVal * 0.15,
            progressVal * 0.55,
            progressVal,
          ];
          barLabels = ['March', 'April', 'May'];
          barPoints = [32.0, 48.0, hoursVal];
          progressSubText = '+26% from last quarter';
          hoursSubText = 'Total 122 hrs';
        } else {
          // Year
          lineLabels = ['Jan', 'Feb', 'Mar', 'Apr', 'May'];
          linePoints = [
            0.0,
            progressVal * 0.12,
            progressVal * 0.3,
            progressVal * 0.6,
            progressVal,
          ];
          barLabels = ['Jan', 'Feb', 'Mar', 'Apr', 'May'];
          barPoints = [15.0, 28.0, 32.0, 48.0, hoursVal];
          progressSubText = '+38% overall completion';
          hoursSubText = 'Total 165 hrs logged';
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                const Text(
                  'Insights',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 16),

                // Toggle Timeframe selectors
                _buildPeriodToggles(),
                const SizedBox(height: 24),

                // Overall Progress Canvas Chart
                const Text(
                  'Overall Progress',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${(progressVal * 100).toInt()}%',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF1F2937)),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        progressSubText,
                        style: const TextStyle(color: Color(0xFF059669), fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PremiumCard(
                  padding: 8,
                  child: ProgressLineChart(
                    dataPoints: linePoints,
                    labels: lineLabels,
                  ),
                ),
                const SizedBox(height: 28),

                // Time Invested Canvas Chart
                const Text(
                  'Time Invested',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${hoursVal.toInt()} hrs',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF1F2937)),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        hoursSubText,
                        style: const TextStyle(color: Color(0xFF4F46E5), fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PremiumCard(
                  padding: 8,
                  child: TimeBarChart(
                    hoursPoints: barPoints,
                    labels: barLabels,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPeriodToggles() {
    final periods = ['Week', 'Month', '3 Months', 'Year'];
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: periods.map((p) {
          final isSelected = _selectedPeriod == p;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedPeriod = p;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    p,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? const Color(0xFF4F46E5) : Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
