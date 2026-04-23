import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../shared/widgets.dart';
import '../dashboard/home_screen.dart';
import 'package:frontend/l10n/app_localizations.dart';

class AnalysisResultScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  final AnalysisType type;
  
  const AnalysisResultScreen({super.key, required this.data, this.type = AnalysisType.crop});

  @override
  Widget build(BuildContext context) {
    // Extracting data
    final crop = data['crop'] ?? 'Unknown Crop';
    final fertilizer = data['fertilizer'] ?? 'NPK Default';
    final quantity = data['quantity'] ?? '50 kg / acre';
    final confidence = data['confidence'] != null ? (data['confidence'] * 100).toStringAsFixed(1) : '95.0';
    final timeline = data['timeline'] ?? 'Apply standard basal dose during land preparation.';
    final organic = data['organic_alternative'] ?? 'FYM (Farm Yard Manure)';
    final alternatives = data['alternatives'] as List<dynamic>? ?? [];
    final fertilityScore = data['fertility_score'] ?? 85;
    final fertilityStatus = data['fertility_status'] ?? 'Highly Fertile';
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          type == AnalysisType.fertility ? (loc?.fertilityReport ?? 'Fertility Report') :
          type == AnalysisType.fertilizer ? (loc?.fertilizerGuide ?? 'Fertilizer Guide') : (loc?.analysisResults ?? 'Analysis Results'),
          style: AppTextStyles.heading2
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: AppColors.textPrimary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(loc?.reportSaved ?? 'Report saved to History')));
              Navigator.pop(context);
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // Fertility Section
            if (type == AnalysisType.fertility || type == AnalysisType.crop) ...[
              _buildFertilitySection(context, fertilityScore, fertilityStatus),
              const SizedBox(height: 32),
            ],

            // Crop Recommendation Hero
            if (type == AnalysisType.crop) ...[
              _buildCropHero(context, crop, confidence),
              const SizedBox(height: 16),
              
              // Other Top Matches
              if (alternatives.isNotEmpty) ...[
                Text(loc?.otherMatches ?? 'Other Top Matches', style: AppTextStyles.heading3.copyWith(color: AppColors.textSecondary, fontSize: 14)),
                const SizedBox(height: 12),
                Row(
                  children: alternatives.take(2).map<Widget>((alt) {
                    return Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceHighlight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text((alt['crop'] ?? '').toString().toUpperCase(), style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
                            const SizedBox(height: 4),
                            Text('${alt['confidence'] != null ? (alt['confidence'] * 100).toStringAsFixed(1) : 0}% ${loc?.match ?? 'Match'}', style: AppTextStyles.caption.copyWith(color: Colors.amber)),
                          ],
                        ),
                      ),
                    );
                  }).toList().expand((w) => [w, const SizedBox(width: 12)]).toList()..removeLast(),
                ),
                const SizedBox(height: 32),
              ],
            ],
            
            // Fertilizer Recommendation
            if (type == AnalysisType.fertilizer || type == AnalysisType.crop) ...[
              _buildFertilizerSection(context, fertilizer, quantity),
              const SizedBox(height: 32),
              
              // Timeline
              _buildTimelineSection(context, timeline, quantity),
              const SizedBox(height: 32),
              
              // Organic Alternative
              _buildOrganicSection(context, organic),
              const SizedBox(height: 32),
            ],

            Row(
              children: [
                const Icon(Icons.security, color: AppColors.primaryLight, size: 20),
                const SizedBox(width: 8),
                Text(loc?.safetyHandling ?? 'Safety & Handling', style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            _buildSafetyGrid(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildFertilitySection(BuildContext context, int score, String status) {
    final loc = AppLocalizations.of(context);
    Color getFertilityColor() {
      if (score >= 80) return Colors.green;
      if (score >= 50) return Colors.amber;
      return Colors.redAccent;
    }

    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.monitor_heart, color: getFertilityColor(), size: 28),
              const SizedBox(width: 12),
              Text(loc?.soilHealthScore ?? 'Soil Health Score', style: AppTextStyles.heading2),
            ],
          ),
          const SizedBox(height: 24),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 12,
                  backgroundColor: Colors.white12,
                  color: getFertilityColor(),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$score', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.white)),
                  const Text('/100', style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: getFertilityColor().withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: getFertilityColor().withOpacity(0.5)),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(color: getFertilityColor(), fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFertilizerSection(BuildContext context, String fertilizer, String quantity) {
    final loc = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.science, color: AppColors.primaryLight, size: 20),
                const SizedBox(width: 8),
                Text(loc?.fertilizerAdvisory ?? 'Fertilizer Advisory', style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(loc?.shopComingSoon ?? 'Shop coming soon'))),
              child: Text(loc?.open ?? 'Open', style: const TextStyle(color: AppColors.textSecondary)),
            )
          ],
        ),
        const SizedBox(height: 16),
        _buildFertilizerCard(context, fertilizer, quantity),
      ],
    );
  }

  Widget _buildTimelineSection(BuildContext context, String timeline, String quantity) {
    final loc = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.calendar_month, color: AppColors.primaryLight, size: 20),
            const SizedBox(width: 8),
            Text(loc?.appSchedule ?? 'Application Schedule', style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 24),
        Text(timeline, style: AppTextStyles.body1.copyWith(color: AppColors.primaryLight, fontStyle: FontStyle.italic)),
        const SizedBox(height: 16),
        _buildTimeline(quantity),
      ],
    );
  }

  Widget _buildOrganicSection(BuildContext context, String organic) {
    final loc = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.eco, color: AppColors.primaryLight, size: 20),
                const SizedBox(width: 8),
                Text(loc?.organicAlternatives ?? 'Organic Alternatives', style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(loc?.organicDbComingSoon ?? 'Organic DB coming soon'))),
              child: Text(loc?.viewAll ?? 'VIEW ALL', style: const TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold, fontSize: 12)),
            )
          ],
        ),
        const SizedBox(height: 16),
        _buildOrganicAlternativeCard(context, organic),
      ],
    );
  }

  Widget _buildCropHero(BuildContext context, String crop, String confidence) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.psychology, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text(AppLocalizations.of(context)?.aiRecommendedCrop ?? 'AI RECOMMENDED CROP', style: AppTextStyles.caption.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(crop.toUpperCase(), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified, color: Colors.amber, size: 20),
              const SizedBox(width: 8),
              Text('$confidence% ${AppLocalizations.of(context)?.matchConfidence ?? 'Match Confidence'}', style: AppTextStyles.body1.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFertilizerCard(BuildContext context, String fertilizer, String quantity) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(fertilizer, style: AppTextStyles.heading1.copyWith(color: AppColors.primaryLight)),
          const SizedBox(height: 8),
          const Text('Custom formulation for maximum yield based on your soil profile.', style: AppTextStyles.body2),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DOSAGE', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(quantity.split(' ')[0], style: AppTextStyles.heading1.copyWith(color: Colors.white)),
                      const SizedBox(width: 4),
                      Text('kg / acre', style: AppTextStyles.body2),
                    ],
                  ),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)?.shopComingSoon ?? 'Shop integration coming soon'))),
                icon: const Icon(Icons.shopping_cart, size: 18),
                label: Text(AppLocalizations.of(context)?.open ?? 'Buy Now', style: const TextStyle(fontWeight: FontWeight.bold)),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTimeline(String totalQuantity) {
    // Basic logic to split quantity roughly
    double total = double.tryParse(totalQuantity.split(' ')[0]) ?? 50.0;
    String basal = (total * 0.4).toStringAsFixed(1);
    String top1 = (total * 0.3).toStringAsFixed(1);
    String top2 = (total * 0.3).toStringAsFixed(1);

    return Column(
      children: [
        _buildTimelineItem(
          title: 'Pre-Sowing (Basal)',
          subtitle: 'Applied during land preparation.',
          amount: '$basal kg',
          method: 'Broadcast',
          status: 'Phase 1',
          isCompleted: false,
          isActive: true,
          badgeColor: AppColors.primary.withValues(alpha: 0.2),
          badgeTextColor: AppColors.primaryLight,
        ),
        _buildTimelineItem(
          title: 'Vegetative Phase',
          subtitle: 'Support rapid leaf and stem growth.',
          amount: '$top1 kg',
          method: 'Top Dress',
          status: 'Wait 15 Days',
          isLocked: true,
          badgeColor: AppColors.surfaceHighlight,
          badgeTextColor: AppColors.textSecondary,
        ),
        _buildTimelineItem(
          title: 'Flowering Phase',
          subtitle: 'Crucial for kernel filling.',
          amount: '$top2 kg',
          method: 'Foliar Spray',
          status: 'Wait 30 Days',
          isLocked: true,
          badgeColor: AppColors.surfaceHighlight,
          badgeTextColor: AppColors.textSecondary,
          isLast: true,
        ),
      ],
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String subtitle,
    required String amount,
    required String method,
    required String status,
    bool isCompleted = false,
    bool isActive = false,
    bool isLocked = false,
    required Color badgeColor,
    required Color badgeTextColor,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline line and icon
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? AppColors.primary : (isActive ? AppColors.surfaceHighlight : AppColors.surfaceHighlight),
                  border: Border.all(color: isActive ? AppColors.primary : Colors.transparent, width: 2),
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : (isLocked ? const Icon(Icons.lock, size: 12, color: AppColors.textSecondary) : const Icon(Icons.more_horiz, size: 16, color: AppColors.primary)),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.surfaceHighlight,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(title, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold, color: isLocked ? AppColors.textSecondary : AppColors.textPrimary)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(status, style: AppTextStyles.caption.copyWith(color: badgeTextColor, fontWeight: FontWeight.bold, fontSize: 10)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(subtitle, style: AppTextStyles.body2.copyWith(fontStyle: FontStyle.italic)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildInfoBadge('AMOUNT', amount),
                      const SizedBox(width: 12),
                      if (method.isNotEmpty) _buildInfoBadge('METHOD', method),
                    ],
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildInfoBadge(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Text(label, style: AppTextStyles.caption.copyWith(fontSize: 10, letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildOrganicAlternativeCard(BuildContext context, String dynamicOrganic) {
    return SizedBox(
      height: 220,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildAlternativeItem(context, dynamicOrganic, 'Highly recommended organic substitute for this specific crop variant. Apply to soil base.', true),
          const SizedBox(width: 16),
          _buildAlternativeItem(context, 'Neem Cake', 'Provides nitrogen and protects roots from soil-borne nematodes.', false),
        ],
      ),
    );
  }

  Widget _buildAlternativeItem(BuildContext context, String title, String desc, bool isFirst) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.iconBackgroundSoil),
                child: const Icon(Icons.eco, color: AppColors.iconSoil, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold)),
                    if (isFirst) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('SLOW RELEASE', style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                      )
                    ]
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: Text(desc, style: AppTextStyles.body2, maxLines: 3, overflow: TextOverflow.ellipsis)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                side: const BorderSide(color: AppColors.surfaceHighlight),
              ),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)?.applyMixLogged ?? 'Apply Mix logged'))),
              child: Text(AppLocalizations.of(context)?.applyMix ?? 'Apply Mix', style: const TextStyle(color: AppColors.textPrimary)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSafetyGrid(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildSafetyCard(Icons.pan_tool, Colors.orange, loc?.wearGloves ?? 'Wear Gloves', 'Avoid direct skin contact with granules.'),
        _buildSafetyCard(Icons.air, Colors.blue, loc?.checkWeather ?? 'Check Weather', "Don't apply during high winds or rain."),
        _buildSafetyCard(Icons.water_drop, Colors.green, loc?.irrigateAfter ?? 'Irrigate After', 'Water soil lightly after broadcasting.'),
        _buildSafetyCard(Icons.dangerous, Colors.red, loc?.keepAway ?? 'Keep Away', 'Store bags away from kids & pets.'),
      ],
    );
  }

  Widget _buildSafetyCard(IconData icon, Color color, String title, String desc) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(title, style: AppTextStyles.body2.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(
            desc,
            style: AppTextStyles.caption.copyWith(fontSize: 10),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

