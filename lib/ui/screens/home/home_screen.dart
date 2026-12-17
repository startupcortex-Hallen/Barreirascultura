import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/config/carnaval_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/collection.dart';
import '../../../models/enums.dart';
import '../../../models/home_banner.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../../providers/navigation_provider.dart';
import '../../widgets/animated_card_entry.dart';
import '../../widgets/app_brand_bar.dart';
import '../../widgets/app_states.dart';
import '../../widgets/carnaval/carnaval_home_card.dart';
import '../../widgets/category_card.dart';
import '../../widgets/content_card.dart';
import '../../widgets/hero_carousel.dart';
import '../../widgets/home_banner_carousel.dart';
import '../../widgets/home_summary_card.dart';
import '../../widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CatalogProvider>().loadIfNeeded();
      context.read<AuthProvider>();
    });
  }

  void _openEntry(CatalogEntry entry) {
    switch (entry.type) {
      case ContentType.media:
        context.push('/midia/${entry.id}');
        break;
      case ContentType.entity:
        context.push('/entidade/${entry.id}');
        break;
      case ContentType.project:
        context.push('/projeto/${entry.id}');
        break;
      case ContentType.artist:
        context.push('/artista/${entry.id}');
        break;
      case ContentType.space:
        context.push('/espaco/${entry.id}');
        break;
      case ContentType.event:
        context.push('/evento/${entry.id}');
        break;
    }
  }

  void _openBanner(HomeBanner banner) {
    final route = banner.effectiveRoute;
    if (route.isNotEmpty) context.push(route);
  }

  String? _categoryImage(CatalogProvider catalog, String slug) {
    for (final category in catalog.categories) {
      if (category.slug == slug && category.coverUrl != null) {
        return category.coverUrl;
      }
    }
    for (final category in catalog.categories) {
      if (category.coverUrl != null) return category.coverUrl;
    }
    return catalog.media.isEmpty ? null : catalog.media.first.thumbnailEfetiva;
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          AppBrandBar(showAdmin: auth.canModerate),
          Expanded(
            child: RefreshIndicator(
              onRefresh: catalog.refresh,
              color: AppColors.brandGreenLight,
              backgroundColor: AppColors.surface,
              child: _buildBody(catalog, auth),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(CatalogProvider catalog, AuthProvider auth) {
    if (catalog.loading && catalog.media.isEmpty) {
      return const _HomeSkeleton();
    }
    if (catalog.error != null && catalog.media.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.6,
            child: AppErrorState(
              message: catalog.error!,
              onRetry: catalog.refresh,
            ),
          ),
        ],
      );
    }

    final banners = catalog.homeBanners;
    final heroes = catalog.featuredEntries;
    final sections = catalog.homeSections
        .where(
          (section) => section.active && section.type != HomeSectionType.hero,
        )
        .toList();

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (CarnavalConfig.homeVisibleAt(DateTime.now()))
          SliverToBoxAdapter(
            child: CarnavalHomeCard(onTap: () => context.go('/carnaval')),
          ),
        if (banners.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
              child: HomeBannerCarousel(banners: banners, onOpen: _openBanner),
            ),
          )
        else if (heroes.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
              child: HeroCarousel(
                entries: heroes,
                onOpen: _openEntry,
                onPlay: _openEntry,
              ),
            ),
          ),
        SliverToBoxAdapter(child: _summaryRail(catalog)),
        SliverToBoxAdapter(
          child: _ContributeBanner(
            authenticated: auth.isAuthenticated,
            canContribute: auth.canContribute,
            onTap: () {
              if (auth.isAuthenticated) {
                context.push('/contribuir');
              } else {
                context.push('/login');
              }
            },
          ),
        ),
        for (final section in sections)
          if (section.type == HomeSectionType.categoryRail)
            SliverToBoxAdapter(child: _categoryRail(catalog, section))
          else
            SliverToBoxAdapter(child: _sectionRail(catalog, section)),
        SliverToBoxAdapter(
          child: _Footer(
            demo: auth.isDemo,
            onExplore: () => context.read<NavigationProvider>().goToTab(1),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 110)),
      ],
    );
  }

  Widget _summaryRail(CatalogProvider catalog) {
    final items = [
      _SummaryItem(
        title: 'Áreas culturais',
        count: catalog.categoryCount,
        imageUrl: _categoryImage(catalog, 'literatura'),
        icon: Icons.category_rounded,
        onTap: () => context.push('/areas'),
      ),
      _SummaryItem(
        title: 'Entidades',
        count: catalog.entityCount,
        imageUrl: _categoryImage(catalog, 'capoeira'),
        icon: Icons.groups_rounded,
        onTap: () => context.push('/entidades'),
      ),
      _SummaryItem(
        title: 'Artistas',
        count: catalog.artistCount,
        imageUrl: _categoryImage(catalog, 'musica'),
        icon: Icons.person_rounded,
        onTap: () => context.push('/artistas'),
      ),
      _SummaryItem(
        title: 'Projetos',
        count: catalog.projectCount,
        imageUrl: _categoryImage(catalog, 'literatura'),
        icon: Icons.folder_rounded,
        onTap: () => context.push('/projetos'),
      ),
      _SummaryItem(
        title: 'Acervo',
        count: catalog.mediaCount,
        imageUrl: _categoryImage(catalog, 'hiphop'),
        icon: Icons.video_library_rounded,
        onTap: () => context.push('/midias'),
      ),
      _SummaryItem(
        title: 'Espaços',
        count: catalog.spaceCount,
        imageUrl: _categoryImage(catalog, 'memoria'),
        icon: Icons.location_city_rounded,
        onTap: () => context.push('/espacos'),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Resumo da cultura',
          subtitle: 'Tudo o que já faz parte do acervo de Barreiras',
          topPadding: 22,
        ),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              return AnimatedCardEntry(
                index: index,
                animate: index < 6,
                child: HomeSummaryCard(
                  title: item.title,
                  count: item.count,
                  imageUrl: item.imageUrl,
                  icon: item.icon,
                  onTap: item.onTap,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _categoryRail(CatalogProvider catalog, HomeSection section) {
    if (catalog.categories.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: section.title,
          subtitle: section.subtitle,
          actionLabel: 'Ver todas',
          onAction: () => context.push('/areas'),
        ),
        SizedBox(
          height: 126,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: catalog.categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = catalog.categories[index];
              return AnimatedCardEntry(
                index: index,
                animate: index < 6,
                child: CategoryCard(
                  category: category,
                  onTap: () => context.push('/categoria/${category.id}'),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _sectionRail(CatalogProvider catalog, HomeSection section) {
    final entries = catalog.entriesForSection(section);
    if (entries.isEmpty) return const SizedBox.shrink();
    final action = _actionForSection(section);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: section.title,
          subtitle: section.subtitle,
          actionLabel: action == null ? null : 'Ver tudo',
          onAction: action,
        ),
        SizedBox(
          height: 258,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return AnimatedCardEntry(
                index: index,
                animate: index < 6,
                child: ContentCard(
                  entry: entry,
                  width: 170,
                  height: 255,
                  onTap: () => _openEntry(entry),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  VoidCallback? _actionForSection(HomeSection section) {
    if (section.type == HomeSectionType.mediaRail) {
      if (section.collectionId != null && section.collectionId!.isNotEmpty) {
        return () => context.push('/colecao/${section.collectionId}');
      }
      if (section.categoryId != null && section.categoryId!.isNotEmpty) {
        return () => context.push('/categoria/${section.categoryId}');
      }
      return () => context.push('/midias');
    }
    if (section.type == HomeSectionType.entityRail) {
      return () => context.push('/entidades');
    }
    if (section.type == HomeSectionType.artistRail) {
      return () => context.push('/artistas');
    }
    if (section.type == HomeSectionType.projectRail) {
      return () => context.push('/projetos');
    }
    if (section.type == HomeSectionType.spaceRail) {
      return () => context.push('/espacos');
    }
    return null;
  }
}

class _SummaryItem {
  const _SummaryItem({
    required this.title,
    required this.count,
    required this.imageUrl,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final int count;
  final String? imageUrl;
  final IconData icon;
  final VoidCallback onTap;
}

class _ContributeBanner extends StatelessWidget {
  const _ContributeBanner({
    required this.authenticated,
    required this.canContribute,
    required this.onTap,
  });

  final bool authenticated;
  final bool canContribute;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                AppColors.brandBlueDeep.withValues(alpha: 0.9),
                AppColors.brandGreen.withValues(alpha: 0.9),
                AppColors.brandRed.withValues(alpha: 0.75),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.diversity_3_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authenticated
                            ? canContribute
                                  ? 'Compartilhe sua cultura'
                                  : 'Sua conta é de visitante'
                            : 'A cultura de Barreiras é feita por muitas mãos',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        authenticated
                            ? canContribute
                                  ? 'Cadastre sua entidade, projeto ou registro cultural.'
                                  : 'Solicite permissão de colaborador para enviar conteúdo.'
                            : 'Crie sua conta para enviar registros, projetos e memórias.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white70,
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        AppSkeleton(height: 420, radius: 20),
        SizedBox(height: 24),
        AppSkeleton(width: 180, height: 20),
        SizedBox(height: 12),
        SizedBox(
          height: 112,
          child: Row(
            children: [
              Expanded(child: AppSkeleton(height: 108, radius: 14)),
              SizedBox(width: 10),
              Expanded(child: AppSkeleton(height: 108, radius: 14)),
            ],
          ),
        ),
        SizedBox(height: 28),
        AppSkeleton(width: 220, height: 20),
        SizedBox(height: 12),
        SizedBox(
          height: 255,
          child: Row(
            children: [
              SizedBox(width: 170, child: AppSkeleton(height: 255, radius: 14)),
              SizedBox(width: 10),
              SizedBox(width: 170, child: AppSkeleton(height: 255, radius: 14)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.demo, required this.onExplore});

  final bool demo;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
      child: Column(
        children: [
          const Divider(),
          const SizedBox(height: 18),
          Text(
            'BARREIRAS CULTURA',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              letterSpacing: 3,
              color: AppColors.brandGreenLight,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Acervo cultural vivo de Barreiras, Bahia. Documentar, preservar, '
            'organizar e divulgar a cultura local.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          if (demo)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                'MODO DEMONSTRACAO - dados de exemplo',
                style: TextStyle(
                  color: AppColors.onPrimaryContainer,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: onExplore,
            child: const Text('Explorar todo o acervo'),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
