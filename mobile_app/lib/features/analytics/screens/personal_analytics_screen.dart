// mobile_app/lib/features/analytics/screens/personal_analytics_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../shared/widgets/kerala_themed_card.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../trip_tracking/providers/trip_provider.dart';
import '../../food_tracking/providers/food_provider.dart';

class PersonalAnalyticsScreen extends StatefulWidget {
  const PersonalAnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<PersonalAnalyticsScreen> createState() => _PersonalAnalyticsScreenState();
}

class _PersonalAnalyticsScreenState extends State<PersonalAnalyticsScreen> {
  int _selectedDays = 30;
  Map<String, dynamic>? _tripAnalytics;
  Map<String, dynamic>? _foodAnalytics;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() {
      _isLoading = true;
    });

    final tripProvider = Provider.of<TripProvider>(context, listen: false);
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);

    try {
      final tripData = await tripProvider.getPersonalAnalytics(days: _selectedDays);
      // For food analytics, you would need to implement this in the backend
      // final foodData = await foodProvider.getPersonalAnalytics(days: _selectedDays);

      setState(() {
        _tripAnalytics = tripData;
        // _foodAnalytics = foodData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load analytics: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Your Travel Analytics',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                DropdownButton<int>(
                  value: _selectedDays,
                  items: const [
                    DropdownMenuItem(value: 7, child: Text('Last 7 days')),
                    DropdownMenuItem(value: 30, child: Text('Last 30 days')),
                    DropdownMenuItem(value: 90, child: Text('Last 90 days')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedDays = value;
                      });
                      _loadAnalytics();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Track your travel patterns and contributions to research',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),

            if (_isLoading)
              const LoadingIndicator(message: 'Loading your analytics...')
            else ...[
              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      'Total Trips',
                      _tripAnalytics?['total_trips']?.toString() ?? '0',
                      Icons.directions,
                      const Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      'Distance',
                      '${_tripAnalytics?['total_distance']?.toStringAsFixed(1) ?? '0'} km',
                      Icons.straighten,
                      Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      'Total Spent',
                      '₹${_tripAnalytics?['total_cost']?.toStringAsFixed(0) ?? '0'}',
                      Icons.currency_rupee,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      'Data Quality',
                      '${((_tripAnalytics?['avg_data_quality'] ?? 0) * 100).toStringAsFixed(0)}%',
                      Icons.data_usage,
                      Colors.orange,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Transport Mode Chart
              KeralaThemedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Transport Mode Distribution',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: _buildModeChart(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Weekly Pattern
              KeralaThemedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weekly Travel Pattern',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: _buildWeeklyChart(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Achievements
              KeralaThemedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Achievements',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildAchievements(),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Environmental Impact
              KeralaThemedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Environmental Impact',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.eco, color: Colors.green, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Carbon Footprint Saved',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Using public transport saved ~${_calculateCarbonSaved()} kg CO₂',
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return KeralaThemedCard(
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeChart() {
    // Mock data - replace with real data from analytics
    final data = [
      PieChartSectionData(
        color: const Color(0xFF2E7D32),
        value: 40,
        title: 'Bus\n40%',
        radius: 60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      PieChartSectionData(
        color: Colors.blue,
        value: 25,
        title: 'Walk\n25%',
        radius: 60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      PieChartSectionData(
        color: Colors.orange,
        value: 20,
        title: 'Auto\n20%',
        radius: 60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      PieChartSectionData(
        color: Colors.red,
        value: 15,
        title: 'Car\n15%',
        radius: 60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    ];

    return PieChart(
      PieChartData(
        sections: data,
        centerSpaceRadius: 40,
        sectionsSpace: 2,
      ),
    );
  }

  Widget _buildWeeklyChart() {
    // Mock data - replace with real weekly trip data
    final spots = [
      const FlSpot(0, 3), // Sunday
      const FlSpot(1, 8), // Monday
      const FlSpot(2, 6), // Tuesday
      const FlSpot(3, 7), // Wednesday
      const FlSpot(4, 5), // Thursday
      const FlSpot(5, 9), // Friday
      const FlSpot(6, 4), // Saturday
    ];

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
                return Text(
                  days[value.toInt()],
                  style: const TextStyle(fontSize: 12),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 12),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF2E7D32),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF2E7D32).withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievements() {
    final achievements = [
      {'title': 'First Trip', 'icon': Icons.flag, 'earned': true},
      {'title': 'Public Transport Advocate', 'icon': Icons.directions_bus, 'earned': true},
      {'title': 'Data Quality Champion', 'icon': Icons.star, 'earned': true},
      {'title': 'Photo Master', 'icon': Icons.camera_alt, 'earned': false},
      {'title': 'Kerala Explorer', 'icon': Icons.explore, 'earned': false},
      {'title': 'Eco Warrior', 'icon': Icons.eco, 'earned': false},
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: achievements.map((achievement) {
        return Container(
          width: 100,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: achievement['earned'] as bool 
                ? const Color(0xFF2E7D32).withOpacity(0.1)
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: achievement['earned'] as bool 
                  ? const Color(0xFF2E7D32)
                  : Colors.grey.shade300,
            ),
          ),
          child: Column(
            children: [
              Icon(
                achievement['icon'] as IconData,
                color: achievement['earned'] as bool 
                    ? const Color(0xFF2E7D32)
                    : Colors.grey,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                achievement['title'] as String,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: achievement['earned'] as bool 
                      ? const Color(0xFF2E7D32)
                      : Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _calculateCarbonSaved() {
    // Simple calculation based on trips
    final trips = _tripAnalytics?['total_trips'] ?? 0;
    final saved = trips * 2.3; // Rough estimate
    return saved.toStringAsFixed(1);
  }
}