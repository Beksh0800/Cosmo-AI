import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/satellite.dart';
import '../models/space_object.dart';
import '../services/openrouter_service.dart';
import '../state/locale_controller.dart';
import '../utils/app_exception.dart';
import 'info_screen.dart';
import 'loading_screen.dart';
import 'ai_assistant_screen.dart';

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

  String _getEstimatedTime(AppLocalizations s, int objects) {
    final unit = s.t('seconds_short');
    if (objects <= 100) return '~10-15 $unit';
    if (objects <= 150) return '~15-20 $unit';
    if (objects <= 200) return '~25-30 $unit';
    if (objects <= 250) return '~35-45 $unit';
    if (objects <= 300) return '~50-60 $unit';
    if (objects <= 400) return '~70-85 $unit';
    return '~90-120 $unit';
  }

  Future<void> _showAiTips(BuildContext context, String objectName) async {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final openRouterService = Provider.of<OpenRouterService>(context, listen: false);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final tips = await openRouterService.getObjectSelectionTips(
        objectName, 
        'beginner', 
        s.locale.languageCode
      );

      if (!context.mounted) return;
      navigator.pop(); // Close loading
      _showTipsBottomSheet(context, s, theme, tips);
    } on AppException catch (e) {
      if (!context.mounted) return;
      navigator.pop(); // Close loading
      
      messenger.showSnackBar(
        SnackBar(
          content: Text(s.t(e.localizationKey)),
          backgroundColor: theme.colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      navigator.pop(); // Close loading

      messenger.showSnackBar(
        SnackBar(
          content: Text(s.t('error_unknown')),
          backgroundColor: theme.colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showTipsBottomSheet(
    BuildContext context,
    AppLocalizations s,
    ThemeData theme,
    String tips,
  ) {
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final colorScheme = theme.colorScheme;
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ).borderRadius,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurfaceVariant.withAlpha((0.4 * 255).round()),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.lightbulb, color: colorScheme.primary),
                              const SizedBox(width: 12),
                              Text(
                                s.t('ai_tips_title'),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            tips,
                            style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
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

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final localeController = LocaleControllerScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('setup_title'), style: const TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: s.t('language'),
            icon: const Icon(Icons.language),
            onPressed: () => _showLanguageDialog(context, localeController),
          ),
          IconButton(
            tooltip: s.t('info_title'),
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const InfoScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AIAssistantScreen()),
          );
        },
        icon: const Icon(Icons.smart_toy),
        label: const Text('AI Assistant'),
        elevation: 4,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderWithAction(
                  title: s.t('select_satellite_title'),
                  actionIcon: Icons.tips_and_updates_outlined,
                  onAction: () => _showAiTips(context, _selectedSatellite?.name ?? 'Satellite'),
                  context: context,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 180,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _satellites.length,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    separatorBuilder: (context, index) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      final satellite = _satellites[index];
                      final isSelected = _selectedSatellite == satellite;
                      return _buildSatelliteCard(satellite, isSelected, colorScheme);
                    },
                  ),
                ),
                const SizedBox(height: 32),
                
                Text(
                  s.t('filters_title'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.t('filters_subtitle'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: [
                    _buildFilterChip(
                      ObjectType.debris, 
                      s.t('filter_debris_title'),
                      Icons.delete_outline,
                    ),
                    _buildFilterChip(
                      ObjectType.rocketBody, 
                      s.t('filter_rocket_title'),
                      Icons.rocket_launch_outlined,
                    ),
                    _buildFilterChip(
                      ObjectType.inactiveSatellite, 
                      s.t('filter_inactive_title'),
                      Icons.satellite_alt_outlined,
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                Card(
                  elevation: 0,
                  color: colorScheme.surfaceContainerHighest.withAlpha((0.4 * 255).round()),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Row(
                          children: [
                            Icon(Icons.tune, color: colorScheme.primary),
                            const SizedBox(width: 12),
                            Text(
                              s.t('analysis_params_title'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          s.t('analysis_params_body'),
                          style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.t('limit_title'),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _objectLimit.toString(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Slider(
                          value: _objectLimit.toDouble(),
                          min: 50,
                          max: 500,
                          divisions: 9,
                          label: _objectLimit.toString(),
                          onChanged: (value) {
                            setState(() {
                              _objectLimit = value.toInt();
                            });
                          },
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            _getEstimatedTime(s, _objectLimit),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: _objectLimit > 300 ? colorScheme.error : colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (_objectLimit > 300)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Row(
                              children: [
                                Icon(Icons.warning_rounded, size: 20, color: colorScheme.error),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    s.t('increased_limit_title'),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.error,
                                      fontWeight: FontWeight.w500,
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
                
                const SizedBox(height: 40),
                
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: _hasSelectedFilters() ? _startAnalysis : null,
                    icon: const Icon(Icons.radar),
                    label: Text(
                      s.t('start_analysis'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 80), // Extra space for FAB
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderWithAction({
    required String title,
    required IconData actionIcon,
    required VoidCallback onAction,
    required BuildContext context,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton.filledTonal(
          icon: Icon(actionIcon),
          onPressed: onAction,
        ),
      ],
    );
  }

  Widget _buildSatelliteCard(Satellite satellite, bool isSelected, ColorScheme colorScheme) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSatellite = satellite;
        });
      },
      child: Card(
        elevation: isSelected ? 4 : 0,
        color: isSelected ? colorScheme.primaryContainer : colorScheme.surfaceContainerHighest,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: isSelected ? BorderSide(color: colorScheme.primary, width: 2) : BorderSide.none,
        ),
        child: SizedBox(
          width: 140,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected ? colorScheme.surface : colorScheme.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.satellite_alt,
                    color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                ),
                const Spacer(),
                Text(
                  satellite.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isSelected ? colorScheme.onPrimaryContainer : colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  satellite.noradId,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isSelected
                        ? colorScheme.onPrimaryContainer.withAlpha((0.8 * 255).round())
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(ObjectType type, String label, IconData icon) {
    final isSelected = _selectedFilters[type] ?? false;
    return FilterChip(
      label: Text(label),
      avatar: Icon(icon, size: 18),
      selected: isSelected,
      onSelected: (bool value) {
        setState(() {
          _selectedFilters[type] = value;
        });
      },
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
    );
  }

  bool _hasSelectedFilters() {
    return _selectedFilters.values.any((selected) => selected);
  }

  void _showLanguageDialog(BuildContext context, LocaleController controller) {
    final s = AppLocalizations.of(context);
    final preferred = controller.preferredLocale?.languageCode ?? 'auto';
    showDialog(
      context: context,
      builder: (context) {
        String selected = preferred;
        return AlertDialog(
          title: Text(s.t('language')),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LanguageOptionTile(
                    label: s.t('language_auto'),
                    value: 'auto',
                    selected: selected,
                    onSelect: (value) => setState(() => selected = value),
                  ),
                  _LanguageOptionTile(
                    label: s.t('language_kz'),
                    value: 'kk',
                    selected: selected,
                    onSelect: (value) => setState(() => selected = value),
                  ),
                  _LanguageOptionTile(
                    label: s.t('language_ru'),
                    value: 'ru',
                    selected: selected,
                    onSelect: (value) => setState(() => selected = value),
                  ),
                  _LanguageOptionTile(
                    label: s.t('language_en'),
                    value: 'en',
                    selected: selected,
                    onSelect: (value) => setState(() => selected = value),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(s.t('close')),
            ),
            FilledButton(
              onPressed: () {
                if (selected == 'auto') {
                  controller.setLocale(null);
                } else {
                  controller.setLocale(Locale(selected));
                }
                Navigator.of(context).pop();
              },
              child: Text(s.t('ok')),
            ),
          ],
        );
      },
    );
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

class _LanguageOptionTile extends StatelessWidget {
  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onSelect;

  const _LanguageOptionTile({
    required this.label,
    required this.value,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSelected = value == selected;
    return ListTile(
      title: Text(label),
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
      ),
      onTap: () => onSelect(value),
      selected: isSelected,
      selectedTileColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}
