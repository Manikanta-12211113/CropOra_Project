import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../shared/widgets.dart';
import '../../core/api_client.dart';
import 'package:intl/intl.dart';

final reportsProvider = FutureProvider<List<dynamic>>((ref) async {
  final response = await apiClient.get('/reports');
  return response.data;
});

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(reportsProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Scan History', style: AppTextStyles.heading2),
        automaticallyImplyLeading: false,
      ),
      body: reportsAsync.when(
        data: (reports) {
          if (reports.isEmpty) {
            return const Center(
              child: Text('No reports found. Analyze soil to create one!', style: AppTextStyles.body2),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(reportsProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: reports.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final report = reports[index];
                final date = DateTime.parse(report['created_at']);
                final formattedDate = DateFormat('MMM d, yyyy').format(date);
                
                return GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: AppColors.iconBackgroundReport,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.psychology, color: AppColors.iconReport),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(report['recommended_crop'] ?? 'Analysis', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(formattedDate, style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
                    ],
                  ),
                  onTap: () {
                    _showReportDetails(context, report);
                  },
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (error, _) => Center(child: Text('Failed to load reports: $error', style: const TextStyle(color: Colors.red))),
      ),
    );
  }

  void _showReportDetails(BuildContext context, Map<String, dynamic> report) {
    final soil = report['soil_record'];
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4, 
                  width: 40, 
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))
                )
              ),
              const SizedBox(height: 24),
              Text('Analysis Inputs', style: AppTextStyles.heading2),
              const SizedBox(height: 8),
              Text(report['recommended_crop']?.toString().toUpperCase() ?? 'CROP', style: AppTextStyles.heading3.copyWith(color: AppColors.primaryLight)),
              const SizedBox(height: 24),
              if (soil == null)
                const Text('No soil record found for this historical report.', style: AppTextStyles.body2)
              else ...[
                _buildInputRow('Nitrogen (N)', '${soil['nitrogen']} mg/kg'),
                _buildInputRow('Phosphorus (P)', '${soil['phosphorus']} mg/kg'),
                _buildInputRow('Potassium (K)', '${soil['potassium']} mg/kg'),
                _buildInputRow('Soil pH', '${soil['ph']}'),
                const Divider(color: Colors.white12, height: 32),
                _buildInputRow('Temperature', '${soil['temperature']} °C'),
                _buildInputRow('Humidity', '${soil['humidity']} %'),
                _buildInputRow('Rainfall', '${soil['rainfall']} mm'),
                if (soil['location'] != null) ...[
                  const SizedBox(height: 12),
                  _buildInputRow('Location', soil['location']),
                ],
              ],
              const SizedBox(height: 32),
            ],
          ),
        );
      }
    );
  }

  Widget _buildInputRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary)),
          Expanded(child: Text(value, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.right, maxLines: 2, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
