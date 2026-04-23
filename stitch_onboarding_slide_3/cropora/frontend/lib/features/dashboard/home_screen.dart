import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../shared/widgets.dart';
import '../../shared/bottom_nav.dart';
import '../soil/soil_input_screen.dart';
import '../reports/reports_screen.dart';
import '../profile/profile_screen.dart';
import '../advisory/analysis_result_screen.dart';
import '../../core/location_provider.dart';
import '../../core/weather_provider.dart';
import '../chatbot/chatbot_screen.dart';
import 'package:frontend/l10n/app_localizations.dart';

enum AnalysisType { fertility, crop, fertilizer, report }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const SoilInputScreen(type: AnalysisType.crop),
    const ReportsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatbotScreen()));
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
        label: Text(AppLocalizations.of(context)?.aiAgronomist ?? 'AI Agronomist', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationState = ref.watch(locationProvider);
    final weatherState = ref.watch(weatherProvider);
    final loc = AppLocalizations.of(context);

    ref.listen(locationProvider, (previous, next) {
      if (next.latitude != null && next.longitude != null &&
          (previous?.latitude != next.latitude || previous?.longitude != next.longitude)) {
        ref.read(weatherProvider.notifier).fetchWeather(next.latitude!, next.longitude!);
      }
    });

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(child: Text(loc?.helloUser ?? 'Hello, User!', style: AppTextStyles.heading2, overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 8),
                          const Text('🌱', style: TextStyle(fontSize: 22)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: AppColors.primary, size: 16),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              locationState.locationName,
                              style: AppTextStyles.body2.copyWith(color: AppColors.primary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.surfaceHighlight,
                  child: Icon(Icons.person, color: AppColors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildWeatherCard(context, weatherState),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(loc?.agriculturalTools ?? 'Agricultural Tools', style: AppTextStyles.heading3),
                TextButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(loc?.seeAllToolsComingSoon ?? 'See all tools coming soon'))),
                  child: Text(loc?.seeAll ?? 'See All', style: const TextStyle(color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildToolsGrid(context),
            const SizedBox(height: 32),
            _buildInsightCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard(BuildContext context, weatherState) {
    final loc = AppLocalizations.of(context);
    final now = DateTime.now();
    
    String getHourString(int offset) {
      int h = (now.hour + offset) % 24;
      String period = h >= 12 ? 'PM' : 'AM';
      int displayHour = h % 12;
      if (displayHour == 0) displayHour = 12;
      return '$displayHour$period';
    }

    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(loc?.liveForecast ?? 'LIVE FORECAST', style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  const SizedBox(height: 8),
                  Text(weatherState.isLoading || weatherState.currentTemp == 0.0 ? '--°C' : '${weatherState.currentTemp.round()}°C', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(weatherState.isLoading ? (loc?.fetchingWeather ?? 'Fetching live weather...') : weatherState.condition, style: AppTextStyles.body2),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHighlight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.wb_sunny, color: Colors.amber, size: 32),
              ),
            ],
          ),
        ],
      ),
    );
  }



  Widget _buildToolsGrid(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.85,
      children: [
        _buildToolCard(
          title: loc?.soilAnalysisTitle ?? 'Soil Analysis',
          subtitle: loc?.soilAnalysisSubtitle ?? 'Check NPK & pH levels',
          icon: Icons.grass,
          iconColor: AppColors.iconSoil,
          iconBg: AppColors.iconBackgroundSoil,
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SoilInputScreen(type: AnalysisType.fertility)));
          }
        ),
        _buildToolCard(
          title: loc?.cropSuggestTitle ?? 'Crop Suggest',
          subtitle: loc?.cropSuggestSubtitle ?? 'AI plant advice',
          icon: Icons.psychology, 
          iconColor: AppColors.iconCrop,
          iconBg: AppColors.iconBackgroundCrop,
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SoilInputScreen(type: AnalysisType.crop)));
          }
        ),
        _buildToolCard(
          title: loc?.fertilizerTitle ?? 'Fertilizer',
          subtitle: loc?.fertilizerSubtitle ?? 'Optimal dosage info',
          icon: Icons.science, 
          iconColor: AppColors.iconFertilizer,
          iconBg: AppColors.iconBackgroundFertilizer,
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SoilInputScreen(type: AnalysisType.fertilizer)));
          }
        ),
        _buildToolCard(
          title: loc?.reportsTitle ?? 'Reports',
          subtitle: loc?.reportsSubtitle ?? 'Past scan history',
          icon: Icons.history, 
          iconColor: AppColors.iconReport,
          iconBg: AppColors.iconBackgroundReport,
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()));
          }
        ),
      ],
    );
  }

  Widget _buildToolCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    VoidCallback? onTap,
  }) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor),
          ),
          const Spacer(),
          Text(title, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle, style: AppTextStyles.caption),
          const SizedBox(height: 12),
          const Align(
            alignment: Alignment.centerRight,
            child: Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 14),
          )
        ],
      ),
    );
  }

  Widget _buildInsightCard(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(loc?.weeklyInsight ?? 'Weekly Insight', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              Icon(Icons.info_outline, color: Colors.white.withValues(alpha: 0.8)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Your soil moisture is 12% lower than last week. Consider increasing irrigation by 15 mins for the corn field.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9), height: 1.5),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()));
            },
            child: Text(loc?.reviewData ?? 'REVIEW DATA', style: const TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }
}
