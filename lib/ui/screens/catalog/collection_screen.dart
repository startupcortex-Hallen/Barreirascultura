import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/catalog_provider.dart';
import '../../navigation/open_entry.dart';
import '../../widgets/animated_card_entry.dart';
import '../../widgets/app_states.dart';
import '../../widgets/content_card.dart';
import '../../widgets/detail_hero_carousel.dart';
import '../../widgets/image_credit_line.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key, required this.collectionId});

  final String collectionId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final collection = catalog.collectionById(collectionId);
    final entries = catalog.entriesForCollectionId(collectionId);
    final images = <String>[
      if (collection?.coverUrl != null) collection!.coverUrl!,
      for (final entry in entries)
        if (!entry.playable) entry.imageUrl ?? '',
    ];
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(collection?.title ?? 'Coleção')),
      body: CustomScrollView(
        slivers: [
          if (collection != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: DetailHeroCarousel(
                  images: images,
                  badge: 'Colecao',
                  fallbackIcon: Icons.collections_bookmark_outlined,
                ),
              ),
            ),
          if (collection != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      collection.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (collection.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        collection.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.secondaryText,
                          height: 1.5,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      '${entries.length} conteúdos',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.brandGreenLight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    ImageCreditLine(
                      credit: collection.imageCredit,
                      sourceUrl: collection.imageSourceUrl,
                    ),
                  ],
                ),
              ),
            ),
          if (entries.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: AppEmptyState(
                icon: Icons.collections_bookmark_outlined,
                title: 'Coleção em construção',
                message: 'Os conteúdos aprovados aparecerão aqui.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.crossAxisExtent - 10) / 2;
                  final height = width * 1.5;
                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: width / height,
                    ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final entry = entries[index];
                      return AnimatedCardEntry(
                        index: index,
                        animate: index < 8,
                        child: ContentCard(
                          entry: entry,
                          width: width,
                          height: height,
                          onTap: () => openCatalogEntry(context, entry),
                        ),
                      );
                    }, childCount: entries.length),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
