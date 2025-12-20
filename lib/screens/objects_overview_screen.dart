import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/space_object.dart';
import '../services/real_analysis_engine.dart';
import 'debris_catalog_screen.dart';

class ObjectsOverviewScreen extends StatelessWidget {
  final SpaceObject targetSatellite;
  final List<ConjunctionData> conjunctions;

  const ObjectsOverviewScreen({
    super.key,
    required this.targetSatellite,
    required this.conjunctions,
  });

  Map<ObjectType, int> _getObjectTypeStats() {
    final stats = <ObjectType, int>{
      ObjectType.debris: 0,
      ObjectType.rocketBody: 0,
      ObjectType.inactiveSatellite: 0,
      ObjectType.activeSatellite: 0,
    };

    for (final conjunction in conjunctions) {
      final obj = conjunction.approachingObject;

      // Prefer explicit enum classification.
      if (stats.containsKey(obj.type)) {
        stats[obj.type] = stats[obj.type]! + 1;
        continue;
      }

      // Fallback heuristic.
      final name = obj.name.toUpperCase();
      if (name.contains('DEB') || name.contains('DEBRIS')) {
        stats[ObjectType.debris] = stats[ObjectType.debris]! + 1;
      } else if (name.contains('R/B') || name.contains('ROCKET')) {
        stats[ObjectType.rocketBody] = stats[ObjectType.rocketBody]! + 1;
      } else {
        stats[ObjectType.activeSatellite] = stats[ObjectType.activeSatellite]! + 1;
      }
    }

    return stats;
  }

  int _getRiskCount() {
    return conjunctions.where((c) => c.closestDistance < 50.0).length;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final stats = _getObjectTypeStats();
    final totalObjects = conjunctions.length;
    final riskCount = _getRiskCount();
    final debrisCount = stats[ObjectType.debris] ?? 0;
    final rocketBodiesCount = stats[ObjectType.rocketBody] ?? 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: Text(s.t('overview_title')),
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 800;
                final isDesktop = constraints.maxWidth > 1100;

                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatCards(
                        totalObjects,
                        debrisCount,
                        rocketBodiesCount,
                        riskCount,
                        s,
                        cs,
                        isWide,
                      ),
                      const SizedBox(height: 24),
                      _buildSectionTitle(s.t('distribution_title'), context),
                      const SizedBox(height: 16),
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                children: [
                                  _buildTypeDistribution(stats, totalObjects, s, cs),
                                  const SizedBox(height: 24),
                                  _buildOrbitVisualization(s, cs),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  _buildExplanationText(s, cs),
                                  const SizedBox(height: 24),
                                  _buildActionButtons(context, s, cs),
                                ],
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildTypeDistribution(stats, totalObjects, s, cs),
                            const SizedBox(height: 32),
                            _buildOrbitVisualization(s, cs),
                            const SizedBox(height: 32),
                            _buildExplanationText(s, cs),
                            const SizedBox(height: 32),
                            _buildActionButtons(context, s, cs),
                          ],
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildStatCards(
    int total,
    int debris,
    int rockets,
    int risks,
    AppLocalizations s,
    ColorScheme cs,
    bool isWide,
  ) {
    final cards = [
      _buildStatCard(
        Icons.satellite_alt,
        s.t('active_satellites'),
        '1',
        cs.primary,
        cs,
      ),
      _buildStatCard(
        Icons.delete_outline,
        s.t('space_debris'),
        debris.toString(),
        Colors.orange,
        cs,
      ),
      _buildStatCard(
        Icons.rocket_launch,
        s.t('rocket_bodies'),
        rockets.toString(),
        Colors.purple,
        cs,
      ),
      _buildStatCard(
        Icons.warning_amber_rounded,
        s.t('risks'),
        risks.toString(),
        Colors.red,
        cs,
        isHighRisk: risks > 0,
      ),
    ];

    if (isWide) {
      return Row(
        children: cards
            .map((card) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    child: card,
                  ),
                ))
            .toList(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: cards[0],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: cards[1],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: cards[2],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: cards[3],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    IconData icon,
    String label,
    String value,
    Color color,
    ColorScheme cs, {
    bool isHighRisk = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighRisk ? color.withAlpha((0.15 * 255).round()) : cs.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isHighRisk ? color.withAlpha((0.5 * 255).round()) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha((0.1 * 255).round()),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: cs.onSurface,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: cs.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTypeDistribution(Map<ObjectType, int> stats, int total, AppLocalizations s, ColorScheme cs) {
    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest.withAlpha((0.3 * 255).round()),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildDistributionBar(
              s.t('filter_debris_short'),
              stats[ObjectType.debris] ?? 0,
              total,
              Colors.orange,
              cs,
            ),
            const SizedBox(height: 16),
            _buildDistributionBar(
              s.t('filter_rocket_short'),
              stats[ObjectType.rocketBody] ?? 0,
              total,
              Colors.purple,
              cs,
            ),
            const SizedBox(height: 16),
            _buildDistributionBar(
              s.t('filter_inactive_short'),
              stats[ObjectType.inactiveSatellite] ?? 0,
              total,
              Colors.grey,
              cs,
            ),
            const SizedBox(height: 16),
            _buildDistributionBar(
              s.t('filter_active_short'),
              stats[ObjectType.activeSatellite] ?? 0,
              total,
              Colors.blue,
              cs,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDistributionBar(
    String label,
    int count,
    int total,
    Color color,
    ColorScheme cs,
  ) {
    final percentage = total > 0 ? (count / total * 100) : 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: cs.onSurface,
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: 8,
              width: double.infinity,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            FractionallySizedBox(
              widthFactor: (percentage / 100).clamp(0.0, 1.0),
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrbitVisualization(AppLocalizations s, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.primary.withAlpha((0.05 * 255).round()),
            cs.secondary.withAlpha((0.05 * 255).round()),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.outlineVariant.withAlpha((0.5 * 255).round())),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.public, color: cs.primary),
              const SizedBox(width: 8),
              Text(
                s.t('orbit_levels'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildOrbitLevel(s.t('orbit_geo'), '~36,000 ${s.t('unit_km')}', Colors.blue, 1, s, cs),
                    Container(width: 2, height: 24, color: cs.outlineVariant),
                    _buildOrbitLevel(s.t('orbit_meo'), '2,000-35,786 ${s.t('unit_km')}', Colors.purple, 3, s, cs),
                    Container(width: 2, height: 24, color: cs.outlineVariant),
                    _buildOrbitLevel(
                      s.t('orbit_leo'),
                      '160-2,000 ${s.t('unit_km')}',
                      Colors.orange,
                      conjunctions.length,
                      s,
                      cs,
                      isHighlight: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrbitLevel(
    String name, 
    String altitude, 
    Color color, 
    int objectCount, 
    AppLocalizations s,
    ColorScheme cs, {
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHighlight ? cs.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isHighlight ? Border.all(color: color.withAlpha((0.5 * 255).round())) : null,
        boxShadow: isHighlight 
            ? [BoxShadow(color: color.withAlpha((0.1 * 255).round()), blurRadius: 10, offset: const Offset(0, 4))]
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: color.withAlpha((0.1 * 255).round()),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              name,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  altitude,
                  style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
                Text(
                  '$objectCount ${s.t('objects_count_suffix')}',
                  style: TextStyle(
                    color: cs.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExplanationText(AppLocalizations s, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.secondaryContainer.withAlpha((0.3 * 255).round()),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.secondaryContainer.withAlpha((0.5 * 255).round())),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: cs.onSecondaryContainer, size: 20),
              const SizedBox(width: 8),
              Text(
                s.t('about_debris_title'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: cs.onSecondaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            s.t('about_debris_body'),
            style: TextStyle(
              color: cs.onSecondaryContainer.withAlpha((0.9 * 255).round()),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            s.t('about_debris_source'),
            style: TextStyle(
              color: cs.onSecondaryContainer.withAlpha((0.7 * 255).round()),
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, AppLocalizations s, ColorScheme cs) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton.tonalIcon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DebrisCatalogScreen(
                    targetSatellite: targetSatellite,
                    conjunctions: conjunctions,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.list_alt),
            label: Text(s.t('open_catalog')),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: Text(s.t('back_to_results')),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }
}
