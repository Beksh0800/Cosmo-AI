import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar.large(
                title: Text(s.t('info_title')),
                centerTitle: false,
                pinned: true,
                bottom: TabBar(
                  tabs: [
                    Tab(text: s.t('info_tab_project')),
                    Tab(text: s.t('info_tab_objects')),
                  ],
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              _ProjectTab(theme: theme, s: s),
              _ObjectsTab(theme: theme, s: s),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectTab extends StatelessWidget {
  final ThemeData theme;
  final AppLocalizations s;

  const _ProjectTab({required this.theme, required this.s});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.t('info_project_intro_title'),
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                s.t('info_project_intro_body'),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: s.t('info_project_how_it_works_title'),
                body: s.t('info_project_how_it_works_body'),
              ),
              const SizedBox(height: 12),
              _SectionCard(
                title: s.t('info_project_sources_title'),
                body: s.t('info_project_sources_body'),
              ),
              const SizedBox(height: 12),
              _SectionCard(
                title: s.t('info_project_disclaimer_title'),
                body: s.t('info_project_disclaimer_body'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ObjectsTab extends StatelessWidget {
  final ThemeData theme;
  final AppLocalizations s;

  const _ObjectsTab({required this.theme, required this.s});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          s.t('info_objects_intro_title'),
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          s.t('info_objects_intro_body'),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        _DefinitionTile(
          icon: Icons.satellite_alt_outlined,
          title: s.t('info_object_satellite_title'),
          body: s.t('info_object_satellite_body'),
        ),
        _DefinitionTile(
          icon: Icons.delete_outline,
          title: s.t('info_object_debris_title'),
          body: s.t('info_object_debris_body'),
        ),
        _DefinitionTile(
          icon: Icons.rocket_launch_outlined,
          title: s.t('info_object_rocket_body_title'),
          body: s.t('info_object_rocket_body_body'),
        ),
        _DefinitionTile(
          icon: Icons.do_not_disturb_on_outlined,
          title: s.t('info_object_inactive_satellite_title'),
          body: s.t('info_object_inactive_satellite_body'),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: s.t('info_object_tle_title'),
          body: s.t('info_object_tle_body'),
        ),
      ],
    );
  }
}

class _DefinitionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _DefinitionTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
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

class _SectionCard extends StatelessWidget {
  final String title;
  final String body;

  const _SectionCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
