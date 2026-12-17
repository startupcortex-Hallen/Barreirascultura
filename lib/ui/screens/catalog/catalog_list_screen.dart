import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/enums.dart';
import '../../../providers/catalog_provider.dart';
import '../../navigation/open_entry.dart';
import '../../widgets/animated_card_entry.dart';
import '../../widgets/app_states.dart';
import '../../widgets/content_card.dart';

class CatalogListScreen extends StatelessWidget {
  const CatalogListScreen({super.key, required this.type, this.categoryId});

  final ContentType type;
  final String? categoryId;

  String get _title => switch (type) {
    ContentType.media => 'Acervo cultural',
    ContentType.entity => 'Entidades e coletivos',
    ContentType.project => 'Projetos culturais',
    ContentType.artist => 'Artistas e agentes',
    ContentType.space => 'Espaços culturais',
    ContentType.event => 'Temporadas e eventos',
  };

  String get _subtitle => switch (type) {
    ContentType.media => 'Vídeos, entrevistas, fotografias e registros',
    ContentType.entity => 'Quem organiza e faz a cultura acontecer',
    ContentType.project => 'Iniciativas que transformam a cidade',
    ContentType.artist => 'Vozes, corpos e imagens da cultura local',
    ContentType.space => 'Praças, parques e lugares de encontro',
    ContentType.event => 'Eventos organizados em temporadas e episódios',
  };

  List<CatalogEntry> _entries(CatalogProvider catalog) {
    final entries = switch (type) {
      ContentType.media =>
        catalog.media
            .where(
              (item) => categoryId == null || item.categoryId == categoryId,
            )
            .map(CatalogEntry.fromMedia),
      ContentType.entity =>
        catalog.entities
            .where(
              (item) => categoryId == null || item.categoryId == categoryId,
            )
            .map(CatalogEntry.fromEntity),
      ContentType.project =>
        catalog.projects
            .where(
              (item) => categoryId == null || item.categoryId == categoryId,
            )
            .map(CatalogEntry.fromProject),
      ContentType.artist =>
        catalog.artists
            .where(
              (item) => categoryId == null || item.categoryId == categoryId,
            )
            .map(CatalogEntry.fromArtist),
      ContentType.space =>
        catalog.spaces
            .where(
              (item) => categoryId == null || item.categoryId == categoryId,
            )
            .map(CatalogEntry.fromSpace),
      ContentType.event =>
        catalog.events
            .where(
              (item) => categoryId == null || item.categoryId == categoryId,
            )
            .map(CatalogEntry.fromEvent),
    };
    return entries.toList();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final entries = _entries(catalog);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(
            onPressed: catalog.refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: catalog.loading && entries.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                    child: Text(
                      _subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                ),
                if (entries.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyState(
                      icon: Icons.photo_library_outlined,
                      title: 'Nada por aqui ainda',
                      message:
                          'Os conteúdos aprovados aparecerão nesta listagem.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount =
                            constraints.crossAxisExtent >= 1100
                            ? 4
                            : constraints.crossAxisExtent >= 760
                            ? 3
                            : 2;
                        final width =
                            (constraints.crossAxisExtent -
                                10 * (crossAxisCount - 1)) /
                            crossAxisCount;
                        final height = width * 1.4;
                        return SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                childAspectRatio: width / height,
                              ),
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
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
