import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../l10n/app_localizations.dart';
import '../models/risk_event.dart';
import '../services/openrouter_service.dart';
import '../services/analysis_service.dart';
import 'objects_overview_screen.dart';
import '../services/real_analysis_engine.dart';
import '../utils/app_exception.dart';

class AIReportScreen extends StatefulWidget {
  final String satelliteName;
  final List<RiskEvent> events;
  final AnalysisMode analysisMode;
  final int totalObjectsAnalyzed;
  final int totalObjectsAvailable;

  const AIReportScreen({
    super.key,
    required this.satelliteName,
    required this.events,
    this.analysisMode = AnalysisMode.mock,
    this.totalObjectsAnalyzed = 0,
    this.totalObjectsAvailable = 0,
  });

  @override
  State<AIReportScreen> createState() => _AIReportScreenState();
}

class _AIReportScreenState extends State<AIReportScreen> {
  bool _isLoading = true;
  String _report = '';
  String? _error;

  late AppLocalizations _s;
  bool _started = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _s = AppLocalizations.of(context);
    if (!_started) {
      _started = true;
      _generateReport();
    }
  }

  Future<void> _generateReport() async {
    final s = _s;
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final service = OpenRouterService();
      final report = await service.generateReport(
        widget.events,
        widget.satelliteName,
        isRealAnalysis: widget.analysisMode == AnalysisMode.real,
        totalObjectsAnalyzed: widget.totalObjectsAnalyzed,
        totalObjectsAvailable: widget.totalObjectsAvailable,
        languageCode: Localizations.localeOf(context).languageCode,
      );

      if (mounted) {
        setState(() {
          _report = report;
          _isLoading = false;
        });
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _error = s.t(e.localizationKey);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '${s.t('ai_error')}: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: Text(s.t('ai_report_title')),
            centerTitle: true,
            expandedHeight: 120,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.home_outlined),
                tooltip: s.t('home'),
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildHeaderCard(context, s, colorScheme),
                      const SizedBox(height: 16),
                      if (_isLoading)
                        _buildLoadingState(s, colorScheme)
                      else if (_error != null)
                        _buildErrorState(s, colorScheme)
                      else
                        _buildReportContent(context, colorScheme),
                      const SizedBox(height: 80), // Bottom padding for FAB
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: widget.events.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                final conjunctions = <ConjunctionData>[];
                for (final event in widget.events) {
                  conjunctions.add(
                    ConjunctionData(
                      targetSatellite: event.targetSatellite,
                      approachingObject: event.approachingObject,
                      closestDistance: event.closestDistance,
                      timeOfClosestApproach: event.timeOfClosestApproach,
                    ),
                  );
                }
                
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ObjectsOverviewScreen(
                      targetSatellite: widget.events.first.targetSatellite,
                      conjunctions: conjunctions,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.bar_chart),
              label: Text(s.t('overview_button')),
            )
          : null,
    );
  }

  Widget _buildHeaderCard(BuildContext context, AppLocalizations s, ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest.withAlpha((0.5 * 255).round()),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.withAlpha((0.1 * 255).round()),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.deepPurple,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('ai_analysis'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${s.t('satellite_label')}: ${widget.satelliteName}',
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
             Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (widget.analysisMode == AnalysisMode.real)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withAlpha((0.1 * 255).round()),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.withAlpha((0.5 * 255).round())),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, size: 12, color: Colors.green[700]),
                        const SizedBox(width: 4),
                        Text(
                          s.t('analysis_mode_sgp4_short'),
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                if (widget.totalObjectsAnalyzed > 0)
                  Text(
                    '${widget.totalObjectsAnalyzed}${s.t('objects_count_suffix')}',
                    style: TextStyle(
                      fontSize: 10,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(AppLocalizations s, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        children: [
          const SizedBox(height: 24),
          CircularProgressIndicator(
            strokeWidth: 3,
            color: colorScheme.primary,
          ),
          const SizedBox(height: 24),
          Text(
            s.t('ai_generating'),
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            s.t('ai_loading_subtitle'),
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(AppLocalizations s, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer.withAlpha((0.2 * 255).round()),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.errorContainer),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: colorScheme.error,
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220),
            child: SingleChildScrollView(
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _generateReport,
            icon: const Icon(Icons.refresh),
            label: Text(s.t('ai_try_again')),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportContent(BuildContext context, ColorScheme colorScheme) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectionArea(
              child: MarkdownBody(
                data: _report,
                styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                  p: TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: colorScheme.onSurface.withAlpha((0.9 * 255).round()),
                    letterSpacing: 0.2,
                  ),
                  h1: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                    height: 1.5,
                  ),
                  h2: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                    height: 1.5,
                  ),
                  h3: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                    height: 1.5,
                  ),
                  listBullet: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 16,
                  ),
                  blockquote: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                  blockquoteDecoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withAlpha((0.3 * 255).round()),
                    borderRadius: BorderRadius.circular(8),
                    border: Border(left: BorderSide(color: colorScheme.primary, width: 4)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 20, color: colorScheme.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).t('ai_footer_info'),
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
