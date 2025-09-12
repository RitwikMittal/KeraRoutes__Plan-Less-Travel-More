// mobile_app/lib/features/gamification/screens/achievements_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/gamification_provider.dart';
import '../../../shared/widgets/kerala_themed_card.dart';
import '../../../shared/widgets/loading_indicator.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({Key? key}) : super(key: key);

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  @override
  void initState() {
    super.initState();
    _loadGamificationData();
  }

  Future<void> _loadGamificationData() async {
    final gamificationProvider = Provider.of<GamificationProvider>(context, listen: false);
    await gamificationProvider.loadUserPoints();
    await gamificationProvider.loadUserBadges();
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
            const Text(
              'Your Rewards & Achievements',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Earn points and badges by contributing quality travel data',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),

            // Points Card
            Consumer<GamificationProvider>(
              builder: (context, gamificationProvider, child) {
                if (gamificationProvider.isLoading) {
                  return const LoadingIndicator(message: 'Loading rewards...');
                }

                return Column(
                  children: [
                    KeralaThemedCard(
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E7D32),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Icon(
                              Icons.stars,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${gamificationProvider.points} Points',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                                const Text(
                                  'Keep contributing to earn more!',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Earned Badges
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Your Badges',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    if (gamificationProvider.badges.isEmpty)
                      KeralaThemedCard(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          child: const Column(
                            children: [
                              Icon(Icons.emoji_events, size: 48, color: Colors.grey),
                              SizedBox(height: 8),
                              Text(
                                'No badges yet',
                                style: TextStyle(color: Colors.grey, fontSize: 16),
                              ),
                              Text(
                                'Complete trips and log food to earn badges!',
                                style: TextStyle(color: Colors.grey, fontSize: 14),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: gamificationProvider.badges.length,
                        itemBuilder: (context, index) {
                          final badge = gamificationProvider.badges[index];
                          return _buildBadgeCard(badge, true);
                        },
                      ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            // Available Badges
            const Text(
              'Available Badges',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: _availableBadges.length,
              itemBuilder: (context, index) {
                final badge = _availableBadges[index];
                return _buildAvailableBadgeCard(badge);
              },
            ),

            const SizedBox(height: 24),

            // How to Earn Points
            KeralaThemedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'How to Earn Points',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPointsRow('Complete a trip', '10 points'),
                  _buildPointsRow('Upload receipt photo', '20 points'),
                  _buildPointsRow('Add trip details', '15 points'),
                  _buildPointsRow('Log food experience', '25 points'),
                  _buildPointsRow('Weekly consistency bonus', '50 points'),
                  _buildPointsRow('Try new transport mode', '30 points'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeCard(String badge, bool earned) {
    final badgeInfo = _getBadgeInfo(badge);
    
    return KeralaThemedCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            badgeInfo['icon'],
            size: 32,
            color: earned ? const Color(0xFF2E7D32) : Colors.grey,
          ),
          const SizedBox(height: 8),
          Text(
            badgeInfo['name'],
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: earned ? const Color(0xFF2E7D32) : Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableBadgeCard(Map<String, dynamic> badge) {
    return KeralaThemedCard(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              badge['icon'],
              size: 32,
              color: Colors.grey,
            ),
            const SizedBox(height: 8),
            Text(
              badge['name'],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              badge['description'],
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPointsRow(String action, String points) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(action),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF2E7D32).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              points,
              style: const TextStyle(
                color: Color(0xFF2E7D32),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getBadgeInfo(String badge) {
    final badgeMap = {
      'first_trip': {'name': 'First Trip', 'icon': Icons.flag},
      'photo_master': {'name': 'Photo Master', 'icon': Icons.camera_alt},
      'data_champion': {'name': 'Data Champion', 'icon': Icons.star},
      'bus_explorer': {'name': 'Bus Explorer', 'icon': Icons.directions_bus},
      'food_enthusiast': {'name': 'Food Enthusiast', 'icon': Icons.restaurant},
      'eco_warrior': {'name': 'Eco Warrior', 'icon': Icons.eco},
    };

    return badgeMap[badge] ?? {'name': badge, 'icon': Icons.emoji_events};
  }

  final List<Map<String, dynamic>> _availableBadges = [
    {
      'name': 'Photo Master',
      'icon': Icons.camera_alt,
      'description': 'Upload 20 receipt photos'
    },
    {
      'name': 'Bus Explorer',
      'icon': Icons.directions_bus,
      'description': 'Use bus transport 10 times'
    },
    {
      'name': 'Food Enthusiast',
      'icon': Icons.restaurant,
      'description': 'Log 15 food experiences'
    },
    {
      'name': 'Eco Warrior',
      'icon': Icons.eco,
      'description': 'Use public transport 80% of time'
    },
    {
      'name': 'Kerala Explorer',
      'icon': Icons.explore,
      'description': 'Visit 5 different districts'
    },
    {
      'name': 'Weekly Warrior',
      'icon': Icons.calendar_today,
      'description': 'Log trips for 7 consecutive days'
    },
  ];
}