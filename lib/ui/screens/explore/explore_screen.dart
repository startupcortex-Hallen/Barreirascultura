import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/category.dart';
import '../../../models/enums.dart';
import '../../../providers/catalog_provider.dart';
import '../../navigation/open_entry.dart';
import '../../widgets/animated_card_entry.dart';
import '../../widgets/app_brand_bar.dart';
import '../../widgets/app_states.dart';
import '../../widgets/category_icon.dart';
import '../../widgets/smart_image.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _categoryId;
  String _type = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CatalogProvider>().loadIfNeeded();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CatalogEntry> _results(CatalogProvider catalog) {
    final type = switch (_type) {
      'media' => ContentType.media,
      'entity' => ContentType.entity,
      'project' => ContentType.project,
      'artist' => ContentType.artist,
      'space' => ContentType.space,
      _ => null,
    };
    var entries = catalog.searchEntries(
      _query,
      categoryId: _categoryId,
      type: type,
    );
    if (_type == 'videos') {
      entries = entries.where((entry) => entry.playable).toList();
    }
    return entries;
  }

  bool get _hasFilter =>
      _query.trim().isNotEmpty || _categoryId != null || _type != 'all';

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final results = _results(catalog);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppBrandBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: SearchInput(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: catalog.loading && catalog.categories.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _hasFilter
                    ? _buildResults(results)
                    : _buildDiscovery(catalog),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(List<CatalogEntry> results) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _filters(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            results.isEmpty
                ? 'Nenhum resultado'
                : '${results.length} resultado${results.length == 1 ? '' : 's'}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.secondaryText,
                ),
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? const AppEmptyState(
                  icon: Icons.travel_explore_rounded,
                  title: 'Nada encontrado por aqui',
                  message:
                      'Tente outra palavra ou remova os filtros para ampliar a busca.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final entry = results[index];
                    return AnimatedCardEntry(
                      index: index,
                      animate: index < 8,
                      child: _ResultTile(
                        entry: entry,
                        onTap: () => openCatalogEntry(context, entry),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDiscovery(CatalogProvider catalog) {
    final featured = catalog.featuredEntries.take(5).toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        _filters(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Áreas culturais',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
        ),
        for (final category in catalog.categories)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: _CategoryTile(
              category: category,
              onTap: () => context.push('/categoria/${category.id}'),
            ),
          ),
        if (featured.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
            child: Text(
              'Em destaque no acervo',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
          for (var index = 0; index < featured.length; index++)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: AnimatedCardEntry(
                index: index,
                animate: index < 5,
                child: _ResultTile(
                  entry: featured[index],
                  onTap: () => openCatalogEntry(context, featured[index]),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _filters() {
    final catalog = context.watch<CatalogProvider>();
    const types = [
      ('all', 'Tudo'),
      ('videos', 'Videos'),
      ('media', 'Acervo'),
      ('entity', 'Entidades'),
      ('project', 'Projetos'),
      ('artist', 'Artistas'),
      ('space', 'Espacos'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              ChoiceChip(
                label: const Text('Todas as areas'),
                selected: _categoryId == null,
                onSelected: (_) => setState(() => _categoryId = null),
              ),
              const SizedBox(width: 8),
              for (final category in catalog.categories) ...[
                ChoiceChip(
                  label: Text(category.name),
                  selected: _categoryId == category.id,
                  onSelected: (_) => setState(
                    () => _categoryId = _categoryId == category.id
                        ? null
                        : category.id,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final type in types) ...[
                FilterChip(
                  label: Text(type.$2),
                  selected: _type == type.$1,
                  onSelected: (_) => setState(() => _type = type.$1),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final CulturalCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        height: 92,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.outline),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Row(
            children: [
              SizedBox(
                width: 112,
                height: 92,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SmartImage(
                      url: category.coverUrl,
                      fallbackIcon: CategoryIcon.iconFor(category.icon),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.transparent,
                            AppColors.surface.withValues(alpha: 0.92),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(2, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          CategoryIcon(
                            iconKey: category.icon,
                            size: 16,
                            color: AppColors.brandGreenLight,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              category.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        category.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.secondaryText,
                              height: 1.4,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.hint,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.entry, required this.onTap});

  final CatalogEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.outline),
        ),
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 86,
                height: 112,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SmartImage(url: entry.imageUrl),
                    if (entry.playable)
                      Center(
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (entry.badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.brandBlueDeep,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              entry.badge!.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        const Spacer(),
                        if (entry.status != ContentStatus.approved)
                          Text(
                            entry.status.label,
                            style: const TextStyle(
                              color: AppColors.brandGreenLight,
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                    ),
                    if (entry.subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        entry.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.brandGreenLight,
                              fontSize: 9,
                            ),
                      ),
                    ],
                    if (entry.description != null) ...[
                      const SizedBox(height: 5),
                      Text(
                        entry.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.secondaryText,
                              fontSize: 10,
                              height: 1.35,
                            ),
                      ),
                    ],
                    if (entry.meta != null) ...[
                      const SizedBox(height: 5),
                      Text(
                        entry.meta!,
                        style: const TextStyle(
                          color: AppColors.hint,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.hint,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
