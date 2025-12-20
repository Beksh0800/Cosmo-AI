import 'package:flutter/material.dart';
import '../models/satellite.dart';
import '../models/space_object.dart';
import '../core/theme.dart';
import '../widgets/app_page_scaffold.dart';
import 'loading_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final Map<ObjectType, bool> _selectedFilters = {
    ObjectType.debris: true,
    ObjectType.rocketBody: true,
    ObjectType.inactiveSatellite: false,
  };

  Satellite? _selectedSatellite;
  final List<Satellite> _satellites = Satellite.getDefaultSatellites();
  
  int _objectLimit = 150;

  @override
  void initState() {
    super.initState();
    _selectedSatellite = _satellites.first;
  }

  String _getEstimatedTime(int objects) {
    if (objects <= 100) return '~10-15 сек';
    if (objects <= 150) return '~15-20 сек';
    if (objects <= 200) return '~25-30 сек';
    if (objects <= 250) return '~35-45 сек';
    return '~50-60 сек';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppPageScaffold(
      title: 'Cosmo AI',
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSection(
              title: '🛰️ Выберите спутник для анализа',
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingL),
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colorScheme.outline),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<Satellite>(
                      isExpanded: true,
                      value: _selectedSatellite,
                      items: _satellites.map((satellite) {
                        return DropdownMenuItem(
                          value: satellite,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                satellite.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                satellite.description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withAlpha((0.6 * 255).round()),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (Satellite? value) {
                        setState(() {
                          _selectedSatellite = value;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
            
            AppSection(
              title: '🔍 Фильтры объектов',
              subtitle: const Text('Выберите типы объектов для анализа сближений'),
              children: [
                Wrap(
                  spacing: AppTheme.spacingS,
                  runSpacing: AppTheme.spacingS,
                  children: [
                    _buildFilterChip(
                      ObjectType.debris,
                      '🗑️ Космический мусор',
                      'Обломки разрушенных спутников и ракет',
                    ),
                    _buildFilterChip(
                      ObjectType.rocketBody,
                      '🚀 Останки ракет',
                      'Отработанные ступени ракет-носителей',
                    ),
                    _buildFilterChip(
                      ObjectType.inactiveSatellite,
                      '🛰️ Космические станции',
                      'МКС, Тяньгун и докованные объекты',
                    ),
                  ],
                ),
              ],
            ),
            
            AppSection(
              title: '⚙️ Параметры анализа',
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: AppTheme.spacingS),
                            Text(
                              'Настройки анализа',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacingM),
                        Text(
                          '• Временной диапазон: 24 часа\n'
                          '• Шаг расчёта: 10 минут\n'
                          '• Источник данных: CelesTrak TLE\n'
                          '• AI-анализ: OpenRouter',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withAlpha((0.7 * 255).round()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: AppTheme.spacingL),
                
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Объектов: $_objectLimit',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _getEstimatedTime(_objectLimit),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: _objectLimit > 200 
                                    ? theme.colorScheme.error 
                                    : theme.colorScheme.onSurface.withAlpha((0.7 * 255).round()),
                                fontWeight: _objectLimit > 200 
                                    ? FontWeight.w600 
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacingM),
                        Slider(
                          value: _objectLimit.toDouble(),
                          min: 50,
                          max: 300,
                          divisions: 5,
                          label: '$_objectLimit объектов',
                          onChanged: (value) {
                            setState(() {
                              _objectLimit = value.toInt();
                            });
                          },
                        ),
                        if (_objectLimit > 200)
                          Container(
                            margin: const EdgeInsets.only(top: AppTheme.spacingM),
                            padding: const EdgeInsets.all(AppTheme.spacingM),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.error.withAlpha((0.1 * 255).round()),
                              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                              border: Border.all(
                                color: theme.colorScheme.error.withAlpha((0.3 * 255).round()),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.warning_amber,
                                  size: 16,
                                  color: theme.colorScheme.error,
                                ),
                                const SizedBox(width: AppTheme.spacingS),
                                Expanded(
                                  child: Text(
                                    'Увеличенный лимит: анализ займёт больше времени',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppTheme.spacingXxl),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _hasSelectedFilters() ? _startAnalysis : null,
                child: const Text('Начать анализ'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(ObjectType type, String title, String subtitle) {
    final theme = Theme.of(context);
    final isSelected = _selectedFilters[type] ?? false;

    return FilterChip(
      label: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isSelected 
                    ? theme.colorScheme.onPrimary.withAlpha((0.9 * 255).round())
                    : theme.colorScheme.onSurface.withAlpha((0.6 * 255).round()),
              ),
            ),
        ],
      ),
      selected: isSelected,
      onSelected: (bool? value) {
        setState(() {
          _selectedFilters[type] = value ?? false;
        });
      },
      backgroundColor: theme.colorScheme.surface,
      selectedColor: theme.colorScheme.primary,
      checkmarkColor: theme.colorScheme.onPrimary,
      labelStyle: TextStyle(
        color: isSelected 
            ? theme.colorScheme.onPrimary 
            : theme.colorScheme.onSurface,
        fontSize: 13,
      ),
      side: BorderSide(
        color: isSelected 
            ? theme.colorScheme.primary 
            : theme.colorScheme.outline,
      ),
      padding: const EdgeInsets.all(AppTheme.spacingM),
    );
  }

  bool _hasSelectedFilters() {
    return _selectedFilters.values.any((selected) => selected);
  }

  void _startAnalysis() {
    if (_selectedSatellite == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LoadingScreen(
          selectedSatellite: _selectedSatellite!,
          selectedFilters: _selectedFilters,
          objectLimit: _objectLimit,
        ),
      ),
    );
  }
}
