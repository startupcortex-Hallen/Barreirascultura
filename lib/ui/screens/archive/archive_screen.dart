import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/enums.dart';
import '../../../models/media_item.dart';
import '../../../providers/catalog_provider.dart';
import '../../widgets/animated_card_entry.dart';
import '../../widgets/app_brand_bar.dart';
import '../../widgets/app_states.dart';
import '../../widgets/content_card.dart';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CatalogProvider>().loadIfNeeded();
    });
  }

  List<MediaItem> _items(CatalogProvider catalog) {
    if (_filter == 'all') return catalog.media;
    final kind = MediaKind.fromWire(_filter);
    return catalog.media.where((item) => item.kind == kind).toList();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final items = _items(catalog);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppBrandBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Acervo cultural',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Vídeos, entrevistas, documentários, fotografias e memórias.',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.secondaryText,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _filters(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: catalog.refresh,
              color: AppColors.brandGreenLight,
              backgroundColor: AppColors.surface,
              child: catalog.loading && catalog.media.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : items.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height:
                                  MediaQuery.sizeOf(context).height * 0.5,
                              child: const AppEmptyState(
                                icon: Icons.video_library_outlined,
                                title: 'Acervo em construção',
                                message:
                                    'Os registros aprovados aparecerão aqui.',
                              ),
                            ),
                          ],
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final cardWidth =
                                (constraints.maxWidth - 42) / 2;
                            final cardHeight = cardWidth * 1.5;
                            return GridView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                10,
                                16,
                                110,
                              ),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                childAspectRatio: cardWidth / cardHeight,
                              ),
                              itemCount: items.length,
                              itemBuilder: (context, index) {
                                final item = items[index];
                                return AnimatedCardEntry(
                                  index: index,
                                  animate: index < 8,
                                  child: ContentCard(
                                    entry: CatalogEntry.fromMedia(item),
                                    width: cardWidth,
                                    height: cardHeight,
                                    onTap: () => context.push(
                                      '/midia/${item.id}',
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filters() {
    const filters = [
      ('all', 'Tudo'),
      ('video', 'Vídeos'),
      ('interview', 'Entrevistas'),
      ('documentary', 'Documentários'),
      ('photo', 'Fotografias'),
      ('historic', 'Registros históricos'),
      ('audio', 'Áudios'),
      ('document', 'Documentos'),
    ];
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final filter in filters) ...[
            ChoiceChip(
              label: Text(filter.$2),
              selected: _filter == filter.$1,
              onSelected: (_) => setState(() => _filter = filter.$1),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
