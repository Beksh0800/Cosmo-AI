import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/space_object.dart';
import '../services/real_analysis_engine.dart';

class DebrisCatalogScreen extends StatefulWidget {
  final SpaceObject targetSatellite;
  final List<ConjunctionData> conjunctions;

  const DebrisCatalogScreen({
    super.key,
    required this.targetSatellite,
    required this.conjunctions,
  });

  @override
  State<DebrisCatalogScreen> createState() => _DebrisCatalogScreenState();
}

class _DebrisCatalogScreenState extends State<DebrisCatalogScreen> {
  Set<ObjectType> _selectedFilters = {
    ObjectType.debris,
    ObjectType.rocketBody,
    ObjectType.inactiveSatellite,
    ObjectType.activeSatellite,
  };
  String _sortBy = 'distance';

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

  List<ConjunctionData> get _filteredConjunctions {
    var filtered = widget.conjunctions.where((conjunction) {
      final obj = conjunction.approachingObject;

      return _selectedFilters.contains(obj.type);
    }).toList();

    if (_sortBy == 'distance') {
      filtered.sort((a, b) => a.closestDistance.compareTo(b.closestDistance));
    } else if (_sortBy == 'time') {
      filtered.sort((a, b) => a.timeOfClosestApproach.compareTo(b.timeOfClosestApproach));
    }

    return filtered;
  }

  String _getObjectType(SpaceObject obj, AppLocalizations s) {
    switch (obj.type) {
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

  Color _getTypeColor(ObjectType type) {
    switch (type) {
      case ObjectType.debris:
        return Colors.orange;
      case ObjectType.rocketBody:
        return Colors.purple;
      case ObjectType.inactiveSatellite:
        return Colors.grey;
      case ObjectType.activeSatellite:
        return Colors.blue;
    }
  }

  String _getTypeEmoji(ObjectType type) {
    switch (type) {
      case ObjectType.debris:
        return '☄';
      case ObjectType.rocketBody:
        return '🚀';
      case ObjectType.inactiveSatellite:
        return '📡';
      case ObjectType.activeSatellite:
        return '🛰';
    }
  }

  String _getOrbitType(SpaceObject obj) {
    return 'LEO';
  }

  String _estimateAltitude(SpaceObject obj, AppLocalizations s) {
    return '~780 ${s.t('unit_km')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final filteredList = _filteredConjunctions;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 900;
          final crossAxisCount = isWide ? 2 : 1;

          return CustomScrollView(
            slivers: [
              SliverAppBar.large(
                title: Text(s.t('catalog_title')),
                centerTitle: true,
                expandedHeight: 120,
                pinned: true,
                actions: [
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.sort),
                    tooltip: s.t('sort_by'),
                    onSelected: (value) {
                      setState(() {
                        _sortBy = value;
                      });
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'distance',
                        child: Row(
                          children: [
                            Icon(Icons.straighten, 
                              size: 18, 
                              color: _sortBy == 'distance' ? cs.primary : cs.onSurfaceVariant
                            ),
                            const SizedBox(width: 12),
                            Text(
                              s.t('sort_by_distance'),
                              style: TextStyle(
                                fontWeight: _sortBy == 'distance' ? FontWeight.bold : FontWeight.normal,
                                color: _sortBy == 'distance' ? cs.primary : cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'time',
                        child: Row(
                          children: [
                            Icon(Icons.access_time, 
                              size: 18, 
                              color: _sortBy == 'time' ? cs.primary : cs.onSurfaceVariant
                            ),
                            const SizedBox(width: 12),
                            Text(
                              s.t('sort_by_time'),
                              style: TextStyle(
                                fontWeight: _sortBy == 'time' ? FontWeight.bold : FontWeight.normal,
                                color: _sortBy == 'time' ? cs.primary : cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFilterSection(s, cs),
                      const SizedBox(height: 16),
                      _buildStatsBar(filteredList.length, s, cs),
                    ],
                  ),
                ),
              ),
              if (filteredList.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(s, cs),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: isWide
                      ? SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 2.5,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final conjunction = filteredList[index];
                              return _buildObjectCard(conjunction, s, cs);
                            },
                            childCount: filteredList.length,
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final conjunction = filteredList[index];
                              return _buildObjectCard(conjunction, s, cs);
                            },
                            childCount: filteredList.length,
                          ),
                        ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterSection(AppLocalizations s, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.t('filters'),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip(ObjectType.debris, s.t('filter_debris_short'), Colors.orange, cs),
            _buildFilterChip(ObjectType.rocketBody, s.t('filter_rocket_short'), Colors.purple, cs),
            _buildFilterChip(ObjectType.inactiveSatellite, s.t('filter_inactive_short'), Colors.grey, cs),
            _buildFilterChip(ObjectType.activeSatellite, s.t('filter_active_short'), Colors.blue, cs),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterChip(ObjectType type, String display, Color color, ColorScheme cs) {
    final isSelected = _selectedFilters.contains(type);
    
    return FilterChip(
      label: Text(display),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _selectedFilters.add(type);
          } else {
            _selectedFilters.remove(type);
          }
        });
      },
      showCheckmark: false,
      labelStyle: TextStyle(
        color: isSelected ? cs.surface : cs.onSurfaceVariant,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      backgroundColor: cs.surfaceContainerHighest,
      selectedColor: color,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      avatar: isSelected ? null : CircleAvatar(
        radius: 4,
        backgroundColor: color,
      ),
    );
  }

  Widget _buildStatsBar(int count, AppLocalizations s, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withAlpha((0.5 * 255).round()),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.list_alt, size: 20, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    '${s.t('found_objects')}:',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _sortBy == 'distance' ? Icons.straighten : Icons.access_time, 
                  size: 14, 
                  color: cs.secondary
                ),
                const SizedBox(width: 6),
                Text(
                  _sortBy == 'distance' ? s.t('sort_distance_label') : s.t('sort_time_label'),
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations s, ColorScheme cs) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.filter_alt_off,
              size: 48,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            s.t('empty_filters'),
            style: TextStyle(
              color: cs.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _selectedFilters = {
                  ObjectType.debris,
                  ObjectType.rocketBody,
                  ObjectType.inactiveSatellite,
                  ObjectType.activeSatellite,
                };
              });
            },
            icon: const Icon(Icons.refresh),
            label: Text(s.t('reset_filters')),
          ),
        ],
      ),
    );
  }

  Widget _buildObjectCard(ConjunctionData conjunction, AppLocalizations s, ColorScheme cs) {
    final obj = conjunction.approachingObject;
    final typeName = _getObjectType(obj, s);
    final typeColor = _getTypeColor(obj.type);
    final emoji = _getTypeEmoji(obj.type);
    final orbit = _getOrbitType(obj);
    final altitude = _estimateAltitude(obj, s);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: cs.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withAlpha((0.5 * 255).round())),
      ),
      child: InkWell(
        onTap: () => _showObjectDetails(conjunction, s, cs),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: typeColor.withAlpha((0.1 * 255).round()),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          obj.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: typeColor.withAlpha((0.1 * 255).round()),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                typeName,
                                style: TextStyle(
                                  color: typeColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${s.t('norad')}: ${obj.noradId}',
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                fontSize: 11,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: cs.onSurfaceVariant.withAlpha((0.5 * 255).round())),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: cs.outlineVariant.withAlpha((0.5 * 255).round()), height: 1),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      Icons.public,
                      s.t('orbit'),
                      orbit,
                      cs,
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      Icons.height,
                      s.t('altitude'),
                      altitude,
                      cs,
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      Icons.straighten,
                      s.t('distance'),
                      _formatDistance(s, conjunction.closestDistance),
                      cs,
                      isHighlight: true,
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

  Widget _buildInfoItem(IconData icon, String label, String value, ColorScheme cs, {bool isHighlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: cs.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: isHighlight ? cs.primary : cs.onSurface,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showObjectDetails(ConjunctionData conjunction, AppLocalizations s, ColorScheme cs) {
    final obj = conjunction.approachingObject;
    final typeName = _getObjectType(obj, s);
    final typeColor = _getTypeColor(obj.type);
    final emoji = _getTypeEmoji(obj.type);

    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: cs.onSurfaceVariant.withAlpha((0.3 * 255).round()),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: typeColor.withAlpha((0.1 * 255).round()),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: typeColor.withAlpha((0.1 * 255).round()),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                typeName,
                                style: TextStyle(
                                  color: typeColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              obj.name,
                              style: TextStyle(
                                color: cs.onSurface,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader(s.t('overview_title'), cs),
                  const SizedBox(height: 16),
                  _buildDetailCard(
                    [
                      _buildDetailRow(s.t('norad'), obj.noradId, cs.onSurface),
                      _buildDetailRow(s.t('source'), 'CelesTrak', Colors.blue),
                      _buildDetailRow(s.t('orbit'), _getOrbitType(obj), cs.onSurface),
                      _buildDetailRow(s.t('altitude'), _estimateAltitude(obj, s), cs.onSurface),
                    ],
                    cs,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader(s.t('analysis_params_title'), cs),
                  const SizedBox(height: 16),
                  _buildDetailCard(
                    [
                      _buildDetailRow(
                        s.t('closest_distance'), 
                        _formatDistance(s, conjunction.closestDistance), 
                        conjunction.closestDistance < 50 ? cs.error : cs.primary,
                        isBold: true
                      ),
                      _buildDetailRow(
                        s.t('approach_time_short'), 
                        _formatDateTime(conjunction.timeOfClosestApproach), 
                        cs.onSurface
                      ),
                      _buildDetailRow(
                        s.t('in_risks'),
                        conjunction.closestDistance < 50.0 ? s.t('yes_short') : s.t('no_short'),
                        conjunction.closestDistance < 50.0 ? cs.error : Colors.green,
                        isBold: true
                      ),
                    ],
                    cs,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.tonal(
                      onPressed: () => Navigator.pop(context),
                      child: Text(s.t('close')),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, ColorScheme cs) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: cs.onSurface,
      ),
    );
  }

  Widget _buildDetailCard(List<Widget> children, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withAlpha((0.3 * 255).round())),
      ),
      child: Column(
        children: children.asMap().entries.map((entry) {
          final index = entry.key;
          final child = entry.value;
          return Column(
            children: [
              if (index > 0) 
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: cs.outlineVariant.withAlpha((0.3 * 255).round()), height: 1),
                ),
              child,
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}.${dateTime.month.toString().padLeft(2, '0')}.${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
