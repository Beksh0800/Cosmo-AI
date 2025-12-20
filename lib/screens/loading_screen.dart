import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/satellite.dart';
import '../models/space_object.dart';
import '../services/celestrak_service.dart';
import '../services/analysis_service.dart';
import '../utils/app_exception.dart';
import 'results_list_screen.dart';

class LoadingScreen extends StatefulWidget {
  final Satellite selectedSatellite;
  final Map<ObjectType, bool> selectedFilters;
  final int objectLimit;

  const LoadingScreen({
    super.key,
    required this.selectedSatellite,
    required this.selectedFilters,
    this.objectLimit = 150,
  });

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  final List<String> _steps = [
    'loading_step_tle',
    'loading_step_filters',
    'loading_step_analyze',
    'loading_step_report',
  ];

  late AppLocalizations _s;
  bool _started = false;

  int _currentStep = 0;
  String _statusMessage = '';
  String _etaMessage = '';
  DateTime? _analysisStartUtc;

  @override
  void initState() {
    super.initState();
  }

  String _estimateEtaText(int objectCount, int limit, AppLocalizations s) {
    final count = objectCount.clamp(0, limit);
    String range;
    if (count <= 100) {
      range = '~10-15';
    } else if (count <= 150) {
      range = '~15-25';
    } else if (count <= 200) {
      range = '~25-40';
    } else if (count <= 250) {
      range = '~40-55';
    } else if (count <= 300) {
      range = '~55-75';
    } else {
      range = '~75-110';
    }

    return 'ETA: $range ${s.t('seconds_short')}';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _s = AppLocalizations.of(context);
    if (!_started) {
      _started = true;
      _runAnalysis();
    }
  }

  Future<void> _runAnalysis() async {
    final s = _s;
    try {
      setState(() {
        _analysisStartUtc = DateTime.now().toUtc();
        _currentStep = 0;
        _statusMessage = s.t('loading_connect');
      });

      await Future.delayed(const Duration(milliseconds: 500));

      final celestrakService = CelesTrakService();
      final threatLists = <List<SpaceObject>>[];

      if (widget.selectedFilters[ObjectType.debris] == true) {
        setState(() => _statusMessage = s.t('loading_debris'));
        final debris = await celestrakService.fetchDebris();
        threatLists.add(debris);
      }

      if (widget.selectedFilters[ObjectType.rocketBody] == true) {
        setState(() => _statusMessage = s.t('loading_rocket'));
        final rockets = await celestrakService.fetchRocketBodies();
        threatLists.add(rockets);
      }

      if (widget.selectedFilters[ObjectType.inactiveSatellite] == true) {
        setState(() => _statusMessage = s.t('loading_inactive'));
        final inactive = await celestrakService.fetchInactiveSatellites();
        threatLists.add(inactive);
      }

      final allObjects = _interleaveThreatLists(threatLists);

      final targetSatellite = await celestrakService.fetchSatelliteByNoradId(
        widget.selectedSatellite.noradId,
      );

      if (targetSatellite == null) {
        _showError(s.t('loading_error_target'));
        return;
      }

      // Фильтрация: убираем дубликаты по noradId и исключаем целевой объект
      final seenNoradIds = <String>{};
      final filteredObjects = <SpaceObject>[];
      
      for (final obj in allObjects) {
        if (obj.noradId != targetSatellite.noradId && !seenNoradIds.contains(obj.noradId)) {
          seenNoradIds.add(obj.noradId);
          filteredObjects.add(obj);
        }
      }
      
      allObjects.clear();
      allObjects.addAll(filteredObjects);

      setState(() {
        _currentStep = 1;
        _statusMessage = s.t('loading_loaded_objects').replaceFirst('{count}', allObjects.length.toString());
        _etaMessage = _estimateEtaText(allObjects.length, widget.objectLimit, s);
      });

      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _currentStep = 2;
        _statusMessage = s.t('loading_analyze_start');
      });

      final analysisService = AnalysisService();
      final result = await analysisService.analyzeConjunctions(
        targetSatellite: targetSatellite,
        potentialThreats: allObjects,
        mode: AnalysisMode.real,
        objectLimit: widget.objectLimit,
        onProgress: (progress, status) {
          if (mounted) {
            setState(() {
              final percent = (progress * 100).clamp(0, 100).round();
              _statusMessage = '${s.t('loading_analyze_start')} $percent%';
            });
          }
        },
      );

      setState(() {
        _currentStep = 3;
        final modeStr = result.mode == AnalysisMode.real
            ? s.t('analysis_mode_sgp4_short')
            : s.t('analysis_mode_demo_short');
        _statusMessage = '${s.t('events_found')}: ${result.events.length} ($modeStr)';
      });

      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      final totalElapsed = _analysisStartUtc == null
          ? result.analysisTime
          : DateTime.now().toUtc().difference(_analysisStartUtc!);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultsListScreen(
            satelliteName: widget.selectedSatellite.name,
            events: result.events,
            analysisMode: result.mode,
            totalObjectsAnalyzed: result.totalObjectsAnalyzed,
            totalObjectsAvailable: result.totalObjectsAvailable,
            analysisTime: totalElapsed,
            targetSatellite: result.targetSatellite,
            conjunctions: result.conjunctions,
          ),
        ),
      );
    } on AppException catch (e) {
      _showError(s.t(e.localizationKey));
    } catch (e) {
      _showError('${s.t('analysis_error')}: $e');
    }
  }

  List<SpaceObject> _interleaveThreatLists(List<List<SpaceObject>> lists) {
    if (lists.isEmpty) return <SpaceObject>[];

    final result = <SpaceObject>[];
    var index = 0;
    while (true) {
      var addedAny = false;
      for (final list in lists) {
        if (index < list.length) {
          result.add(list[index]);
          addedAny = true;
        }
      }
      if (!addedAny) break;
      index++;
    }
    return result;
  }

  void _showError(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_s.t('error_title')),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (mounted) {
                _runAnalysis();
              }
            },
            child: Text(_s.t('retry')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(_s.t('back')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  Center(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer.withAlpha((0.3 * 255).round()),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                             SizedBox(
                              width: 120,
                              height: 120,
                              child: CircularProgressIndicator(
                                strokeWidth: 4,
                                valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                              ),
                            ),
                            Icon(
                              Icons.satellite_alt, 
                              size: 48, 
                              color: colorScheme.primary
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    _statusMessage.isEmpty ? s.t('loading_connect') : _statusMessage,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  if (_etaMessage.isNotEmpty) ...[
                    Text(
                      _etaMessage,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                     '${((_currentStep) / (_steps.length - 1) * 100).clamp(0, 100).toInt()}%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),
                  Card(
                    elevation: 0,
                    color: colorScheme.surfaceContainerHighest.withAlpha((0.4 * 255).round()),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: BorderSide(color: colorScheme.outlineVariant.withAlpha((0.5 * 255).round())),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: _steps.asMap().entries.map((entry) {
                          final index = entry.key;
                          final step = s.t(entry.value);
                          return _buildStepItem(index, step, colorScheme);
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepItem(int index, String step, ColorScheme colorScheme) {
    final isCompleted = index < _currentStep;
    final isCurrent = index == _currentStep;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted
                  ? Colors.green
                  : isCurrent
                      ? colorScheme.primary
                      : colorScheme.surfaceContainerHighest,
              border: Border.all(
                color: isCurrent ? colorScheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : isCurrent
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              step,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                color: isCompleted || isCurrent 
                    ? colorScheme.onSurface 
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
