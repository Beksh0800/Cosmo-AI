import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../models/risk_event.dart';
import '../models/space_object.dart';
import '../services/analysis_service.dart';
import 'ai_report_screen.dart';
import 'objects_overview_screen.dart';
import '../services/real_analysis_engine.dart';

class ResultsListScreen extends StatelessWidget {
  final String satelliteName;
  final List<RiskEvent> events;
  final AnalysisMode analysisMode;
  final int totalObjectsAnalyzed;
  final int totalObjectsAvailable;
  final Duration? analysisTime;
  final SpaceObject? targetSatellite;
  final List<ConjunctionData>? conjunctions;

  const ResultsListScreen({
    super.key,
    required this.satelliteName,
    required this.events,
    this.analysisMode = AnalysisMode.mock,
    this.totalObjectsAnalyzed = 0,
    this.totalObjectsAvailable = 0,
    this.analysisTime,
    this.targetSatellite,
    this.conjunctions,
  });

  String _formatDistance(AppLocalizations s, double km) {
    if (km >= 1) {
      return '${km.toStringAsFixed(2)} ${s.t('unit_km')}';
    }

    final meters = km * 1000;
    if (meters >= 10) {
      return '${meters.toStringAsFixed(0)} ${s.t('unit_m')}';
    }
    if (meters >= 1) {
      return '${meters.toStringAsFixed(1)} ${s.t('unit_m')}';
    }
    return '<1 ${s.t('unit_m')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 900;

          return CustomScrollView(
            slivers: [
              SliverAppBar.large(
                title: Text(s.t('results_title')),
                centerTitle: true,
                expandedHeight: 120,
                pinned: true,
              ),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: _buildSummaryCard(context, s, colorScheme),
                    ),
                  ),
                ),
              ),
              if (events.isEmpty && totalObjectsAnalyzed < totalObjectsAvailable)
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: _buildRecommendationCard(context, s, colorScheme),
                    ),
                  ),
                ),
              if (events.isNotEmpty && events.first.closestDistance > 500)
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: _buildInfoBanner(
                          context, 
                          s.t('events_shown_far').replaceFirst('{count}', events.length.toString()),
                          Icons.info_outline,
                          Colors.orange,
                        ),
                      ),
                    ),
                  ),
                ),
              if (events.isEmpty)
                 SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(context, s, colorScheme),
                ),
              if (events.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  sliver: isWide
                      ? SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 16,
                            childAspectRatio: 2.2,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return _buildEventCard(context, events[index], colorScheme);
                            },
                            childCount: events.length,
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return _buildEventCard(context, events[index], colorScheme);
                            },
                            childCount: events.length,
                          ),
                        ),
                ),
               const SliverToBoxAdapter(
                 child: SizedBox(height: 100), // Padding for bottom buttons
               ),
            ],
          );
        },
      ),
      bottomSheet: events.isNotEmpty ? _buildBottomSheet(context, s, colorScheme) : null,
    );
  }

  Widget _buildSummaryCard(BuildContext context, AppLocalizations s, ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest.withAlpha((0.5 * 255).round()),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.satellite_alt, color: colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.t('satellite_label'),
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        satelliteName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildAnalysisBadge(s, colorScheme),
              ],
            ),
            if (totalObjectsAnalyzed > 0) ...[
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatItem(
                    context, 
                    s.t('events_found'), 
                    events.length.toString(), 
                    events.isNotEmpty ? colorScheme.error : colorScheme.primary
                  ),
                  _buildStatItem(
                    context, 
                    s.t('analyzed_of').split(':')[0], 
                    '$totalObjectsAnalyzed', 
                    colorScheme.onSurface
                  ),
                  if (analysisTime != null)
                    _buildStatItem(
                      context, 
                      s.t('time'), 
                      '${analysisTime!.inSeconds}${s.t('seconds_short')}', 
                      colorScheme.onSurface
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisBadge(AppLocalizations s, ColorScheme colorScheme) {
    final isReal = analysisMode == AnalysisMode.real;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isReal
            ? Colors.green.withAlpha((0.1 * 255).round())
            : Colors.orange.withAlpha((0.1 * 255).round()),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isReal
              ? Colors.green.withAlpha((0.5 * 255).round())
              : Colors.orange.withAlpha((0.5 * 255).round()),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isReal ? Icons.check_circle : Icons.info,
            size: 14,
            color: isReal ? Colors.green[700] : Colors.orange[700],
          ),
          const SizedBox(width: 6),
          Text(
            isReal ? s.t('analysis_mode_sgp4_short') : s.t('analysis_mode_demo_short'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isReal ? Colors.green[700] : Colors.orange[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(BuildContext context, AppLocalizations s, ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withAlpha((0.5 * 255).round()),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.secondaryContainer),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('recommendation'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
                Text(
                  s.t('no_events_found'),
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSecondaryContainer.withAlpha((0.8 * 255).round()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner(BuildContext context, String message, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha((0.1 * 255).round()),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha((0.3 * 255).round())),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations s, ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.green.withAlpha((0.1 * 255).round()),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield_outlined,
              size: 64,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            s.t('no_events_found'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
           Text(
            s.t('results_empty_subtitle'),
             style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, RiskEvent event, ColorScheme colorScheme) {
    final s = AppLocalizations.of(context);
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    final riskColor = _getRiskColor(event.riskLevel);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      shadowColor: riskColor.withAlpha((0.2 * 255).round()),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: riskColor.withAlpha((0.3 * 255).round()), width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // Future: Show detailed view
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: riskColor.withAlpha((0.1 * 255).round()),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      event.riskLevel.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.approachingObject.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _getObjectTypeName(s, event.approachingObject.type),
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatDistance(s, event.closestDistance),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: riskColor,
                        ),
                      ),
                      Text(
                        s.t('min_distance'),
                        style: TextStyle(
                          fontSize: 11,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDetailItem(
                    Icons.access_time_filled, 
                    _formatLocalDateTime(event.timeOfClosestApproach, dateFormat),
                    colorScheme,
                  ),
                   Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: riskColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getRiskLevelName(s, event.riskLevel),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getObjectTypeName(AppLocalizations s, ObjectType type) {
    switch (type) {
      case ObjectType.debris:
        return s.t('filter_debris_short');
      case ObjectType.rocketBody:
        return s.t('filter_rocket_short');
      case ObjectType.inactiveSatellite:
        return s.t('filter_inactive_short');
      case ObjectType.activeSatellite:
        return s.t('filter_active_short');
    }
  }

  String _formatLocalDateTime(DateTime utcTime, DateFormat formatter) {
    final local = utcTime.toLocal();
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    final tz = 'UTC$sign$hours:$minutes';
    return '${formatter.format(local)} $tz';
  }

  String _getRiskLevelName(AppLocalizations s, RiskLevel level) {
    switch (level) {
      case RiskLevel.high:
        return s.t('risk_high');
      case RiskLevel.medium:
        return s.t('risk_medium');
      case RiskLevel.low:
        return s.t('risk_low');
    }
  }

  Widget _buildDetailItem(IconData icon, String text, ColorScheme colorScheme) {
    return Row(
      children: [
        Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSheet(BuildContext context, AppLocalizations s, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.1 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (targetSatellite != null && conjunctions != null && conjunctions!.isNotEmpty)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ObjectsOverviewScreen(
                          targetSatellite: targetSatellite!,
                          conjunctions: conjunctions!,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.bar_chart),
                  label: Text(s.t('overview_button')),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            const SizedBox(width: 16),
            Expanded(
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AIReportScreen(
                        satelliteName: satelliteName,
                        events: events,
                        analysisMode: analysisMode,
                        totalObjectsAnalyzed: totalObjectsAnalyzed,
                        totalObjectsAvailable: totalObjectsAvailable,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_awesome),
                label: Text(s.t('ai_report_button')),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRiskColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.high:
        return Colors.red;
      case RiskLevel.medium:
        return Colors.orange;
      case RiskLevel.low:
        return Colors.green;
    }
  }
}
