import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../shared/widgets.dart';
import '../../core/api_client.dart';
import 'package:dio/dio.dart';
import '../advisory/analysis_result_screen.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/location_provider.dart';
import '../dashboard/home_screen.dart';
import 'package:frontend/l10n/app_localizations.dart';

final soilAnalysisProvider = StateNotifierProvider<SoilAnalysisNotifier, SoilAnalysisState>((ref) {
  return SoilAnalysisNotifier();
});

class SoilAnalysisState {
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? result;

  SoilAnalysisState({this.isLoading = false, this.error, this.result});

  SoilAnalysisState copyWith({bool? isLoading, String? error, Map<String, dynamic>? result}) {
    return SoilAnalysisState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      result: result ?? this.result,
    );
  }
}

class SoilAnalysisNotifier extends StateNotifier<SoilAnalysisState> {
  SoilAnalysisNotifier() : super(SoilAnalysisState());

  Future<bool> analyzeSoil(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await apiClient.post('/analyze', data: data);
      state = state.copyWith(isLoading: false, result: response.data);
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false, 
        error: e.response?.data['detail'] ?? 'Analysis failed. Please try again.'
      );
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

class SoilInputScreen extends ConsumerStatefulWidget {
  final AnalysisType type;
  const SoilInputScreen({super.key, required this.type});

  @override
  ConsumerState<SoilInputScreen> createState() => _SoilInputScreenState();
}

class _SoilInputScreenState extends ConsumerState<SoilInputScreen> {
  double _nitrogen = 45;
  double _phosphorus = 30;
  double _potassium = 82;
  double _ph = 6.8;
  double _temperature = 24.5;
  double _humidity = 65;
  double _rainfall = 205.4;
  bool _isFetchingLocation = false;
  bool _weatherAutoFilled = false;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isFetchingLocation = false;
          });
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _isFetchingLocation = false;
        });
        return;
      }
      
      Position position = await Geolocator.getCurrentPosition();
      
      // We rely on LocationProvider for the text name in the UI, but we fetch weather ourselves
      // using the coordinates to keep SoilInputScreen's logic self-contained.
      setState(() {
      });

      // Fetch Weather
      try {
        final weatherResp = await apiClient.get('/weather?lat=${position.latitude}&lng=${position.longitude}');
        final weatherData = weatherResp.data;
        if (weatherData != null && mounted) {
           setState(() {
             _temperature = (weatherData['temperature'] as num).toDouble();
             _humidity = (weatherData['humidity'] as num).toDouble();
             // Simple mock multiplier to turn instantaneous precip into a pseudo-annual metric for the slider
             double rawPrecip = (weatherData['rainfall'] as num).toDouble();
             _rainfall = rawPrecip == 0 ? 150.0 : (rawPrecip * 100).clamp(0, 400).toDouble();
             _weatherAutoFilled = true;
           });
        }
      } catch (e) {
        debugPrint("Weather fetch failed: $e");
      }

    } catch (e) {
      setState(() {
      });
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  void _handleAnalyze() async {
    _showAnalyzingOverlay();

    // Give the UI time to show the first step
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _loadingStep = 1); // "Synthesizing environment data..."

    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _loadingStep = 2); // "Querying ML models..."
    
    final success = await ref.read(soilAnalysisProvider.notifier).analyzeSoil({
      'nitrogen': _nitrogen,
      'phosphorus': _phosphorus,
      'potassium': _potassium,
      'ph': _ph,
      'temperature': _temperature,
      'humidity': _humidity,
      'rainfall': _rainfall,
      'location': ref.read(locationProvider).locationName
    });

    if (!mounted) return;
    Navigator.of(context).pop(); // Dismiss overlay

    if (success) {
      final result = ref.read(soilAnalysisProvider).result;
      if (result != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AnalysisResultScreen(data: result, type: widget.type),
          ),
        );
      }
    } else {
      final error = ref.read(soilAnalysisProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      }
    }
  }

  int _loadingStep = 0;
  List<String> _getLoadingMessages(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return [
      loc?.analyzingNPK ?? "Analyzing NPK levels...",
      loc?.synthesizingData ?? "Synthesizing environment data...",
      loc?.queryingML ?? "Querying ML models...",
    ];
  }

  void _showAnalyzingOverlay() {
    final loc = AppLocalizations.of(context);
    setState(() => _loadingStep = 0);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final loc = AppLocalizations.of(context);
            // Keep dialog state in sync with screen state changes (via the delays in handleAnalyze)
            // A more robust way in Riverpod is a dedicated provider, but this works for local state.
            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Center(
                child: GlassCard(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          strokeWidth: 4,
                          color: AppColors.primaryLight,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        _getLoadingMessages(context)[_loadingStep],
                        style: AppTextStyles.heading3.copyWith(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        loc?.pleaseWaitAI ?? "Please wait while our AI processes your soil data...",
                        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      )
                    ],
                  ),
                ),
              ),
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(soilAnalysisProvider);
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(loc?.soilDataInput ?? 'Soil Data Input', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: AppColors.textPrimary),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(loc?.helpDocsComingSoon ?? 'Help docs coming soon'))),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                loc?.enterSoilResults ?? 'Enter your soil test results for the most\naccurate AI crop recommendation.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body2,
              ),
            ),
            const SizedBox(height: 32),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(loc?.nutrientsNPK ?? 'Nutrients (NPK)', style: AppTextStyles.heading3.copyWith(color: AppColors.primaryLight)),
                Text(loc?.mgkg ?? 'MG/KG', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            _buildSliderCard(loc?.nitrogen ?? 'Nitrogen (N)', _nitrogen, 0, 150, (v) => setState(() => _nitrogen = v)),
            const SizedBox(height: 12),
            _buildSliderCard(loc?.phosphorus ?? 'Phosphorus (P)', _phosphorus, 0, 100, (v) => setState(() => _phosphorus = v)),
            const SizedBox(height: 12),
            _buildSliderCard(loc?.potassium ?? 'Potassium (K)', _potassium, 0, 150, (v) => setState(() => _potassium = v)),
            
            const SizedBox(height: 32),
            Text(loc?.phLevel ?? 'pH Level', style: AppTextStyles.heading3.copyWith(color: AppColors.primaryLight)),
            const SizedBox(height: 16),
            _buildPhCard(context),

            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(loc?.envFactors ?? 'Environment Factors', style: AppTextStyles.heading3.copyWith(color: AppColors.primaryLight)),
                if (_weatherAutoFilled)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.cloud_sync, color: Colors.green, size: 12),
                        const SizedBox(width: 4),
                        Text(loc?.liveData ?? 'LIVE DATA', style: AppTextStyles.caption.copyWith(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 10)),
                      ],
                    ),
                  )
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildValueBox(loc?.temperature ?? 'TEMPERATURE', _temperature.toStringAsFixed(1), '°C')),
                const SizedBox(width: 16),
                Expanded(child: _buildValueBox(loc?.humidity ?? 'HUMIDITY', _humidity.toStringAsFixed(0), '%')),
              ],
            ),
            const SizedBox(height: 16),
            _buildValueBox(loc?.rainfall ?? 'ANNUAL RAINFALL', _rainfall.toStringAsFixed(1), 'mm', fullWidth: true),
            
            const SizedBox(height: 16),
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(loc?.location ?? 'Location', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  _isFetchingLocation
                      ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                      : Expanded(
                          child: Text(
                            ref.watch(locationProvider).locationName, 
                            style: AppTextStyles.caption,
                            textAlign: TextAlign.end,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            PrimaryButton(
              text: widget.type == AnalysisType.fertility ? (loc?.calculateFertility ?? 'Calculate Fertility') : (loc?.analyzeSoil ?? 'Analyze Soil'),
              icon: Icons.auto_awesome,
              isLoading: state.isLoading,
              onPressed: () => _handleAnalyze(),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderCard(String title, double value, double min, double max, Function(double) onChanged) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(title, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  Icon(Icons.info, size: 16, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                ],
              ),
              Text(value.toStringAsFixed(0), style: AppTextStyles.heading3.copyWith(color: AppColors.primaryLight)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.progressBackground,
              overlayColor: AppColors.primaryLight.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPhCard(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(loc?.phLevel ?? 'pH Level', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(loc?.neutral ?? 'NEUTRAL', style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 10)),
                  ),
                ],
              ),
              Text(_ph.toStringAsFixed(1), style: AppTextStyles.heading3.copyWith(color: AppColors.primaryLight)),
            ],
          ),
          const SizedBox(height: 16),
          // Custom pH gradient bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0 ${loc?.acidic ?? 'Acidic'}', style: AppTextStyles.caption.copyWith(fontSize: 10)),
              Text('7 ${loc?.neutral ?? 'Neutral'}', style: AppTextStyles.caption.copyWith(fontSize: 10)),
              Text('14 ${loc?.alkaline ?? 'Alkaline'}', style: AppTextStyles.caption.copyWith(fontSize: 10)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: const LinearGradient(
                colors: [Colors.orange, AppColors.primary, Colors.blue],
              ),
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.transparent,
              inactiveTrackColor: Colors.transparent,
              thumbColor: AppColors.primaryLight,
              overlayColor: AppColors.primaryLight.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: _ph,
              min: 0,
              max: 14,
              onChanged: (v) => setState(() => _ph = v),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildValueBox(String title, String value, String unit, {bool fullWidth = false}) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: AppTextStyles.heading2),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(unit, style: AppTextStyles.body2),
              ),
            ],
          )
        ],
      ),
    );
  }
}
