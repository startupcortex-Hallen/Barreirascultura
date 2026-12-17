import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/artist.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/cultural_entity.dart';
import '../../../models/cultural_project.dart';
import '../../../models/cultural_space.dart';
import '../../../models/category.dart';
import '../../../models/collection.dart';
import '../../../models/enums.dart';
import '../../../models/home_banner.dart';
import '../../../models/media_item.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/app_states.dart';
import '../../widgets/image_url_field.dart';
import '../../widgets/status_chip.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<AuthProvider>().canModerate) {
        context.read<AdminProvider>().load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(title: const Text('Painel administrativo')),
        body: const AppEmptyState(
          icon: Icons.lock_outline_rounded,
          title: 'Acesso restrito',
          message: 'Entre com uma conta de moderador ou administrador.',
        ),
      );
    }
    if (!auth.canModerate) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(title: const Text('Painel administrativo')),
        body: const AppEmptyState(
          icon: Icons.block_rounded,
          title: 'Sem permissao',
          message:
              'Seu perfil não tem permissão para acessar o painel. Fale com um administrador.',
        ),
      );
    }
    final admin = context.watch<AdminProvider>();
    final isAdmin = auth.isAdmin;
    final tabs = <Tab>[
      const Tab(text: 'Visao geral'),
      Tab(text: 'Moderacao (${admin.pendingCount})'),
      const Tab(text: 'Categorias'),
      const Tab(text: 'Home'),
      Tab(text: 'Temporadas (${admin.events.length})'),
      const Tab(text: 'Acervo'),
      const Tab(text: 'Entidades'),
      const Tab(text: 'Projetos'),
      const Tab(text: 'Artistas'),
      const Tab(text: 'Espacos'),
      if (isAdmin) const Tab(text: 'Usuarios'),
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Painel Barreiras Cultura'),
          actions: [
            IconButton(
              onPressed: admin.loading ? null : admin.load,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Atualizar',
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            dividerColor: Colors.white24,
            tabs: tabs,
          ),
        ),
        body: admin.loading && admin.media.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _OverviewTab(admin: admin),
                  _ModerationTab(admin: admin),
                  _CategoriesTab(admin: admin),
                  _HomeTab(admin: admin),
                  _ContentTab(
                    admin: admin,
                    title: 'Temporadas e eventos',
                    items: admin.events
                        .map(
                          (item) => _AdminItem(
                            title: item.title,
                            subtitle:
                                '${item.categoryName ?? 'Sem area'} • '
                                '${admin.media.where((media) => media.eventId == item.id && media.isPlayable).length} episodios',
                            imageUrl: item.coverUrl,
                            status: item.status,
                            onEdit: () =>
                                context.push('/admin/evento', extra: item),
                            onDelete: () => _confirmDelete(
                              context,
                              ContentType.event,
                              item.id,
                              item.title,
                            ),
                          ),
                        )
                        .toList(),
                    onAdd: () => context.push('/admin/evento'),
                  ),
                  _ContentTab(
                    admin: admin,
                    title: 'Acervo',
                    items: admin.media
                        .map(
                          (item) => _AdminItem(
                            title: item.title,
                            subtitle:
                                '${item.kind.label} • ${item.eventName ?? item.categoryName ?? 'Sem area'}',
                            imageUrl: item.thumbnailEfetiva,
                            status: item.status,
                            onEdit: () =>
                                context.push('/admin/midia', extra: item),
                            onDelete: () => _confirmDelete(
                              context,
                              ContentType.media,
                              item.id,
                              item.title,
                            ),
                          ),
                        )
                        .toList(),
                    onAdd: () => context.push('/admin/midia'),
                  ),
                  _ContentTab(
                    admin: admin,
                    title: 'Entidades',
                    items: admin.entities
                        .map(
                          (item) => _AdminItem(
                            title: item.name,
                            subtitle: item.categoryName ?? 'Sem area',
                            imageUrl: item.logoUrl ?? item.coverUrl,
                            status: item.status,
                            onEdit: () =>
                                context.push('/admin/entidade', extra: item),
                            onDelete: () => _confirmDelete(
                              context,
                              ContentType.entity,
                              item.id,
                              item.name,
                            ),
                          ),
                        )
                        .toList(),
                    onAdd: () => context.push('/admin/entidade'),
                  ),
                  _ContentTab(
                    admin: admin,
                    title: 'Projetos',
                    items: admin.projects
                        .map(
                          (item) => _AdminItem(
                            title: item.title,
                            subtitle:
                                item.entityName ?? item.categoryName ?? '',
                            imageUrl: item.coverUrl,
                            status: item.status,
                            onEdit: () =>
                                context.push('/admin/projeto', extra: item),
                            onDelete: () => _confirmDelete(
                              context,
                              ContentType.project,
                              item.id,
                              item.title,
                            ),
                          ),
                        )
                        .toList(),
                    onAdd: () => context.push('/admin/projeto'),
                  ),
                  _ContentTab(
                    admin: admin,
                    title: 'Artistas',
                    items: admin.artists
                        .map(
                          (item) => _AdminItem(
                            title: item.displayName,
                            subtitle: item.categoryName ?? 'Sem area',
                            imageUrl: item.photoUrl,
                            status: item.status,
                            onEdit: () =>
                                context.push('/admin/artista', extra: item),
                            onDelete: () => _confirmDelete(
                              context,
                              ContentType.artist,
                              item.id,
                              item.displayName,
                            ),
                          ),
                        )
                        .toList(),
                    onAdd: () => context.push('/admin/artista'),
                  ),
                  _ContentTab(
                    admin: admin,
                    title: 'Espacos',
                    items: admin.spaces
                        .map(
                          (item) => _AdminItem(
                            title: item.name,
                            subtitle: item.categoryName ?? '',
                            imageUrl: item.imageUrl,
                            status: item.status,
                            onEdit: () =>
                                context.push('/admin/espaco', extra: item),
                            onDelete: () => _confirmDelete(
                              context,
                              ContentType.space,
                              item.id,
                              item.name,
                            ),
                          ),
                        )
                        .toList(),
                    onAdd: () => context.push('/admin/espaco'),
                  ),
                  if (isAdmin) _UsersTab(admin: admin),
                ],
              ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ContentType type,
    String id,
    String title,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir conteudo'),
        content: Text(
          'Deseja excluir "$title"? Esta acao nao pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AdminProvider>().delete(type, id);
    }
  }
}

class _AdminItem {
  const _AdminItem({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onEdit,
    required this.onDelete,
    this.imageUrl,
  });

  final String title;
  final String subtitle;
  final String? imageUrl;
  final ContentStatus status;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.admin});

  final AdminProvider admin;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Pendentes',
                value: admin.pendingCount.toString(),
                color: AppColors.warning,
                icon: Icons.pending_actions_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Acervo',
                value: admin.media.length.toString(),
                color: AppColors.brandBlue,
                icon: Icons.video_library_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Entidades',
                value: admin.entities.length.toString(),
                color: AppColors.brandGreen,
                icon: Icons.groups_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Projetos',
                value: admin.projects.length.toString(),
                color: AppColors.brandRed,
                icon: Icons.folder_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Ultimas acoes de moderacao',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        if (admin.logs.isEmpty)
          Text(
            'Nenhuma ação registrada ainda.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
          )
        else
          for (final log in admin.logs.take(20))
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(
                Icons.fact_check_outlined,
                color: AppColors.brandGreenLight,
              ),
              title: Text(
                '${log.contentType.label} • ${log.action}',
                style: const TextStyle(fontSize: 12),
              ),
              subtitle: Text(
                log.reason ?? log.createdAt?.toLocal().toString() ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _ModerationTab extends StatelessWidget {
  const _ModerationTab({required this.admin});

  final AdminProvider admin;

  Future<void> _reject(BuildContext context, CatalogEntry entry) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rejeitar conteudo'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Motivo da rejeicao'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Rejeitar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || reason.isEmpty || !context.mounted) return;
    await admin.updateStatus(
      entry.type,
      entry.id,
      ContentStatus.rejected,
      reason: reason,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pending = admin.pendingEntries;
    if (pending.isEmpty) {
      return const AppEmptyState(
        icon: Icons.task_alt_rounded,
        title: 'Tudo em dia',
        message: 'Nenhum conteúdo aguardando moderação.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      itemCount: pending.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final entry = pending[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  StatusChip(
                    label: entry.status.label,
                    color: AppColors.warning,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${entry.badge ?? entry.type.label} • ${entry.subtitle ?? ''}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
              if (entry.description != null) ...[
                const SizedBox(height: 6),
                Text(
                  entry.description!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryText,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _reject(context, entry),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: const Text('Rejeitar'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(color: AppColors.error),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => admin.updateStatus(
                        entry.type,
                        entry.id,
                        ContentStatus.approved,
                      ),
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Aprovar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoriesTab extends StatelessWidget {
  const _CategoriesTab({required this.admin});

  final AdminProvider admin;

  Future<void> _edit(BuildContext context, [CulturalCategory? category]) async {
    final result = await showDialog<CulturalCategory>(
      context: context,
      builder: (dialogContext) => _CategoryDialog(category: category),
    );
    if (result == null || !context.mounted) return;
    await admin.saveCategory(result);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Areas culturais dinamicas',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _edit(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Nova'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final category in admin.categories)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: AppColors.surfaceVariant,
              child: Text(category.initial),
            ),
            title: Text(category.name),
            subtitle: Text(
              category.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Wrap(
              spacing: 2,
              children: [
                StatusChip(
                  label: category.active ? 'ATIVA' : 'INATIVA',
                  color: category.active
                      ? AppColors.brandGreenLight
                      : AppColors.hint,
                ),
                IconButton(
                  onPressed: () => _edit(context, category),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.category});

  final CulturalCategory? category;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _icon;
  late final TextEditingController _color;
  late final TextEditingController _order;
  late final TextEditingController _cover;
  late final TextEditingController _credit;
  late final TextEditingController _source;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.category?.name ?? '');
    _description = TextEditingController(
      text: widget.category?.description ?? '',
    );
    _icon = TextEditingController(text: widget.category?.icon ?? 'culture');
    _color = TextEditingController(text: widget.category?.color ?? '#1E88E5');
    _order = TextEditingController(
      text: (widget.category?.displayOrder ?? 0).toString(),
    );
    _cover = TextEditingController(text: widget.category?.coverUrl ?? '');
    _credit = TextEditingController(text: widget.category?.coverCredit ?? '');
    _source = TextEditingController(
      text: widget.category?.coverSourceUrl ?? '',
    );
    _active = widget.category?.active ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _icon.dispose();
    _color.dispose();
    _order.dispose();
    _cover.dispose();
    _credit.dispose();
    _source.dispose();
    super.dispose();
  }

  String _slug(String value) {
    const withAccent = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const withoutAccent = 'aaaaaeeeeiiiiooooouuuuc';
    var text = value.trim().toLowerCase();
    for (var i = 0; i < withAccent.length; i++) {
      text = text.replaceAll(withAccent[i], withoutAccent[i]);
    }
    return text
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.category == null ? 'Nova area' : 'Editar area'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _description,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Descrição'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _icon,
              decoration: const InputDecoration(
                labelText: 'Icone',
                hintText:
                    'book, capoeira, hiphop, mic, skate, patins, music, palette, heritage',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _color,
              decoration: const InputDecoration(
                labelText: 'Cor',
                hintText: '#1E88E5',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _order,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Ordem'),
            ),
            const SizedBox(height: 10),
            ImageUrlField(controller: _cover, label: 'Imagem de capa'),
            const SizedBox(height: 10),
            TextField(
              controller: _credit,
              decoration: const InputDecoration(labelText: 'Credito da imagem'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _source,
              decoration: const InputDecoration(
                labelText: 'URL da fonte da imagem',
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _active,
              onChanged: (value) => setState(() => _active = value),
              title: const Text('Ativa'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_name.text.trim().length < 2) return;
            Navigator.pop(
              context,
              CulturalCategory(
                id: widget.category?.id ?? '',
                name: _name.text.trim(),
                slug: widget.category?.slug.trim().isNotEmpty == true
                    ? widget.category!.slug
                    : _slug(_name.text),
                description: _description.text.trim(),
                icon: _icon.text.trim().isEmpty ? 'culture' : _icon.text.trim(),
                color: _color.text.trim().isEmpty ? null : _color.text.trim(),
                coverUrl: _cover.text.trim().isEmpty
                    ? null
                    : _cover.text.trim(),
                coverCredit: _credit.text.trim().isEmpty
                    ? null
                    : _credit.text.trim(),
                coverSourceUrl: _source.text.trim().isEmpty
                    ? null
                    : _source.text.trim(),
                displayOrder: int.tryParse(_order.text.trim()) ?? 0,
                active: _active,
              ),
            );
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.admin});

  final AdminProvider admin;

  Future<void> _edit(BuildContext context, [HomeSection? section]) async {
    final result = await showDialog<HomeSection>(
      context: context,
      builder: (dialogContext) => _HomeSectionDialog(
        section: section,
        categories: admin.categories,
        collections: admin.collections,
      ),
    );
    if (result == null || !context.mounted) return;
    await admin.saveHomeSection(result);
  }

  Future<void> _editBanner(BuildContext context, [HomeBanner? banner]) async {
    final result = await showDialog<HomeBanner>(
      context: context,
      builder: (dialogContext) => _BannerDialog(
        banner: banner,
        categories: admin.categories,
        collections: admin.collections,
        entities: admin.entities,
        projects: admin.projects,
        artists: admin.artists,
        spaces: admin.spaces,
        media: admin.media,
      ),
    );
    if (result == null || !context.mounted) return;
    await admin.saveHomeBanner(result);
  }

  Future<void> _deleteBanner(BuildContext context, HomeBanner banner) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir banner'),
        content: Text('Deseja excluir "${banner.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await admin.deleteHomeBanner(banner.id);
    }
  }

  Future<void> _editCollection(
    BuildContext context, [
    CulturalCollection? collection,
  ]) async {
    final result = await showDialog<CulturalCollection>(
      context: context,
      builder: (dialogContext) =>
          _CollectionDialog(collection: collection, media: admin.media),
    );
    if (result == null || !context.mounted) return;
    await admin.saveCollection(result);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Banners do carrossel',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _editBanner(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Novo'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (final banner in admin.homeBanners)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.view_carousel_rounded,
              color: AppColors.brandGreenLight,
            ),
            title: Text(banner.title),
            subtitle: Text(
              '${banner.targetType} • ordem ${banner.displayOrder}'
              '${banner.active ? '' : ' • inativo'}',
            ),
            trailing: Wrap(
              spacing: 2,
              children: [
                IconButton(
                  onPressed: () => _editBanner(context, banner),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                ),
                IconButton(
                  onPressed: () => _deleteBanner(context, banner),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ),
        const Divider(height: 28),
        Row(
          children: [
            Expanded(
              child: Text(
                'Fileiras e destaques da pagina inicial',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _edit(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Nova'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final section in admin.homeSections)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              section.type == HomeSectionType.hero
                  ? Icons.photo_size_select_actual_rounded
                  : Icons.view_carousel_rounded,
              color: AppColors.brandGreenLight,
            ),
            title: Text(section.title),
            subtitle: Text(
              '${section.type.label} • ordem ${section.displayOrder}'
              '${section.active ? '' : ' • inativa'}',
            ),
            trailing: IconButton(
              onPressed: () => _edit(context, section),
              icon: const Icon(Icons.edit_outlined, size: 18),
            ),
          ),
        const Divider(height: 28),
        Row(
          children: [
            Expanded(
              child: Text(
                'Colecoes',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _editCollection(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Nova'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final collection in admin.collections)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.collections_bookmark_outlined,
              color: AppColors.brandGreenLight,
            ),
            title: Text(collection.title),
            subtitle: Text(
              '${collection.itemIds.length} itens'
              '${collection.active ? '' : ' • inativa'}',
            ),
            trailing: IconButton(
              onPressed: () => _editCollection(context, collection),
              icon: const Icon(Icons.edit_outlined, size: 18),
            ),
          ),
      ],
    );
  }
}

class _HomeSectionDialog extends StatefulWidget {
  const _HomeSectionDialog({
    required this.categories,
    required this.collections,
    this.section,
  });

  final List<CulturalCategory> categories;
  final List<CulturalCollection> collections;
  final HomeSection? section;

  @override
  State<_HomeSectionDialog> createState() => _HomeSectionDialogState();
}

class _HomeSectionDialogState extends State<_HomeSectionDialog> {
  late final TextEditingController _title;
  late final TextEditingController _subtitle;
  late final TextEditingController _order;
  late final TextEditingController _maxItems;
  HomeSectionType _type = HomeSectionType.mediaRail;
  String? _categoryId;
  String? _collectionId;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.section?.title ?? '');
    _subtitle = TextEditingController(text: widget.section?.subtitle ?? '');
    _order = TextEditingController(
      text: (widget.section?.displayOrder ?? 0).toString(),
    );
    _maxItems = TextEditingController(
      text: (widget.section?.maxItems ?? 12).toString(),
    );
    _type = widget.section?.type ?? HomeSectionType.mediaRail;
    _categoryId = widget.section?.categoryId;
    _collectionId = widget.section?.collectionId;
    _active = widget.section?.active ?? true;
  }

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    _order.dispose();
    _maxItems.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.section == null ? 'Nova fileira' : 'Editar fileira'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Titulo'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _subtitle,
              decoration: const InputDecoration(labelText: 'Subtitulo'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<HomeSectionType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: [
                for (final type in HomeSectionType.values)
                  DropdownMenuItem(value: type, child: Text(type.label)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Categoria relacionada',
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('Nenhuma'),
                ),
                for (final category in widget.categories)
                  DropdownMenuItem(
                    value: category.id,
                    child: Text(category.name),
                  ),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _collectionId,
              decoration: const InputDecoration(
                labelText: 'Colecao relacionada',
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('Nenhuma'),
                ),
                for (final collection in widget.collections)
                  DropdownMenuItem(
                    value: collection.id,
                    child: Text(collection.title),
                  ),
              ],
              onChanged: (value) => setState(() => _collectionId = value),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _order,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Ordem'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _maxItems,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Max. itens'),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _active,
              onChanged: (value) => setState(() => _active = value),
              title: const Text('Visivel na home'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_title.text.trim().length < 2) return;
            Navigator.pop(
              context,
              HomeSection(
                id: widget.section?.id ?? '',
                title: _title.text.trim(),
                subtitle: _subtitle.text.trim().isEmpty
                    ? null
                    : _subtitle.text.trim(),
                type: _type,
                categoryId: _categoryId,
                collectionId: _collectionId,
                coverUrl: widget.section?.coverUrl,
                displayOrder: int.tryParse(_order.text.trim()) ?? 0,
                active: _active,
                maxItems: int.tryParse(_maxItems.text.trim()) ?? 12,
              ),
            );
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _BannerDialog extends StatefulWidget {
  const _BannerDialog({
    required this.categories,
    required this.collections,
    required this.entities,
    required this.projects,
    required this.artists,
    required this.spaces,
    required this.media,
    this.banner,
  });

  final List<CulturalCategory> categories;
  final List<CulturalCollection> collections;
  final List<CulturalEntity> entities;
  final List<CulturalProject> projects;
  final List<CulturalArtist> artists;
  final List<CulturalSpace> spaces;
  final List<MediaItem> media;
  final HomeBanner? banner;

  @override
  State<_BannerDialog> createState() => _BannerDialogState();
}

class _BannerDialogState extends State<_BannerDialog> {
  late final TextEditingController _title;
  late final TextEditingController _subtitle;
  late final TextEditingController _image;
  late final TextEditingController _credit;
  late final TextEditingController _source;
  late final TextEditingController _route;
  late final TextEditingController _order;
  String _targetType = 'route';
  String? _targetId;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    final banner = widget.banner;
    _title = TextEditingController(text: banner?.title ?? '');
    _subtitle = TextEditingController(text: banner?.subtitle ?? '');
    _image = TextEditingController(text: banner?.imageUrl ?? '');
    _credit = TextEditingController(text: banner?.imageCredit ?? '');
    _source = TextEditingController(text: banner?.imageSourceUrl ?? '');
    _route = TextEditingController(text: banner?.route ?? '/');
    _order = TextEditingController(
      text: (banner?.displayOrder ?? 0).toString(),
    );
    _targetType = banner?.targetType ?? 'route';
    _targetId = banner?.targetId;
    _active = banner?.active ?? true;
  }

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    _image.dispose();
    _credit.dispose();
    _source.dispose();
    _route.dispose();
    _order.dispose();
    super.dispose();
  }

  List<DropdownMenuItem<String>> _targetItems() {
    switch (_targetType) {
      case 'category':
        return [
          for (final item in widget.categories)
            DropdownMenuItem(value: item.id, child: Text(item.name)),
        ];
      case 'collection':
        return [
          for (final item in widget.collections)
            DropdownMenuItem(value: item.id, child: Text(item.title)),
        ];
      case 'entity':
        return [
          for (final item in widget.entities)
            DropdownMenuItem(value: item.id, child: Text(item.name)),
        ];
      case 'project':
        return [
          for (final item in widget.projects)
            DropdownMenuItem(value: item.id, child: Text(item.title)),
        ];
      case 'artist':
        return [
          for (final item in widget.artists)
            DropdownMenuItem(value: item.id, child: Text(item.displayName)),
        ];
      case 'space':
        return [
          for (final item in widget.spaces)
            DropdownMenuItem(value: item.id, child: Text(item.name)),
        ];
      case 'media':
        return [
          for (final item in widget.media)
            DropdownMenuItem(value: item.id, child: Text(item.title)),
        ];
      default:
        return const [];
    }
  }

  String _routeFor(String type, String id) {
    return switch (type) {
      'category' => '/categoria/$id',
      'media' => '/midia/$id',
      'entity' => '/entidade/$id',
      'project' => '/projeto/$id',
      'artist' => '/artista/$id',
      'space' => '/espaco/$id',
      'collection' => '/colecao/$id',
      _ => '/',
    };
  }

  @override
  Widget build(BuildContext context) {
    final items = _targetItems();
    return AlertDialog(
      title: Text(widget.banner == null ? 'Novo banner' : 'Editar banner'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Titulo'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _subtitle,
                decoration: const InputDecoration(labelText: 'Subtitulo'),
              ),
              const SizedBox(height: 10),
              ImageUrlField(controller: _image, label: 'Imagem do banner'),
              const SizedBox(height: 10),
              TextField(
                controller: _credit,
                decoration: const InputDecoration(
                  labelText: 'Credito da imagem',
                  hintText: 'Autor e licenca',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _source,
                decoration: const InputDecoration(
                  labelText: 'URL da fonte da imagem',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _targetType,
                decoration: const InputDecoration(labelText: 'Destino'),
                items: const [
                  DropdownMenuItem(value: 'route', child: Text('Rota livre')),
                  DropdownMenuItem(value: 'category', child: Text('Categoria')),
                  DropdownMenuItem(value: 'entity', child: Text('Entidade')),
                  DropdownMenuItem(value: 'project', child: Text('Projeto')),
                  DropdownMenuItem(value: 'artist', child: Text('Artista')),
                  DropdownMenuItem(value: 'space', child: Text('Espaco')),
                  DropdownMenuItem(value: 'media', child: Text('Midia')),
                  DropdownMenuItem(value: 'collection', child: Text('Colecao')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _targetType = value;
                    _targetId = null;
                  });
                },
              ),
              const SizedBox(height: 10),
              if (_targetType == 'route')
                TextField(
                  controller: _route,
                  decoration: const InputDecoration(
                    labelText: 'Rota',
                    hintText: '/entidades',
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  initialValue: _targetId,
                  decoration: const InputDecoration(
                    labelText: 'Conteudo de destino',
                  ),
                  items: items,
                  onChanged: (value) => setState(() => _targetId = value),
                ),
              const SizedBox(height: 10),
              TextField(
                controller: _order,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Ordem'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _active,
                onChanged: (value) => setState(() => _active = value),
                title: const Text('Ativo'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_title.text.trim().length < 2) return;
            if (_image.text.trim().isEmpty) return;
            if (_targetType != 'route' &&
                (_targetId == null || _targetId!.isEmpty)) {
              return;
            }
            final route = _targetType == 'route'
                ? _route.text.trim()
                : _routeFor(_targetType, _targetId!);
            Navigator.pop(
              context,
              HomeBanner(
                id: widget.banner?.id ?? '',
                title: _title.text.trim(),
                subtitle: _subtitle.text.trim().isEmpty
                    ? null
                    : _subtitle.text.trim(),
                imageUrl: _image.text.trim(),
                imageCredit: _credit.text.trim().isEmpty
                    ? null
                    : _credit.text.trim(),
                imageSourceUrl: _source.text.trim().isEmpty
                    ? null
                    : _source.text.trim(),
                targetType: _targetType,
                targetId: _targetId,
                route: route.isEmpty ? null : route,
                displayOrder: int.tryParse(_order.text.trim()) ?? 0,
                active: _active,
              ),
            );
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _CollectionDialog extends StatefulWidget {
  const _CollectionDialog({required this.media, this.collection});

  final List<MediaItem> media;
  final CulturalCollection? collection;

  @override
  State<_CollectionDialog> createState() => _CollectionDialogState();
}

class _CollectionDialogState extends State<_CollectionDialog> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _cover;
  late final TextEditingController _credit;
  late final TextEditingController _source;
  late final Set<String> _selected;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.collection?.title ?? '');
    _description = TextEditingController(
      text: widget.collection?.description ?? '',
    );
    _cover = TextEditingController(text: widget.collection?.coverUrl ?? '');
    _credit = TextEditingController(text: widget.collection?.imageCredit ?? '');
    _source = TextEditingController(
      text: widget.collection?.imageSourceUrl ?? '',
    );
    _selected = Set<String>.from(widget.collection?.itemIds ?? const []);
    _active = widget.collection?.active ?? true;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _cover.dispose();
    _credit.dispose();
    _source.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.collection == null ? 'Nova colecao' : 'Editar colecao',
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Titulo'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Descricao'),
            ),
            const SizedBox(height: 10),
            ImageUrlField(controller: _cover, label: 'Imagem da colecao'),
            const SizedBox(height: 10),
            TextField(
              controller: _credit,
              decoration: const InputDecoration(labelText: 'Credito da imagem'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _source,
              decoration: const InputDecoration(
                labelText: 'URL da fonte da imagem',
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _active,
              onChanged: (value) => setState(() => _active = value),
              title: const Text('Ativa'),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Midias da colecao',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.brandGreenLight,
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 260,
              child: widget.media.isEmpty
                  ? const Center(child: Text('Nenhuma midia cadastrada.'))
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: widget.media.length,
                      itemBuilder: (context, index) {
                        final item = widget.media[index];
                        final selected = _selected.contains(item.id);
                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          value: selected,
                          title: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                          subtitle: Text(
                            item.kind.label,
                            style: const TextStyle(fontSize: 10),
                          ),
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _selected.add(item.id);
                              } else {
                                _selected.remove(item.id);
                              }
                            });
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_title.text.trim().length < 2) return;
            Navigator.pop(
              context,
              CulturalCollection(
                id: widget.collection?.id ?? '',
                title: _title.text.trim(),
                description: _description.text.trim(),
                coverUrl: _cover.text.trim().isEmpty
                    ? null
                    : _cover.text.trim(),
                imageCredit: _credit.text.trim().isEmpty
                    ? null
                    : _credit.text.trim(),
                imageSourceUrl: _source.text.trim().isEmpty
                    ? null
                    : _source.text.trim(),
                type: widget.collection?.type ?? CollectionType.rail,
                displayOrder: widget.collection?.displayOrder ?? 0,
                active: _active,
                itemIds: _selected.toList(),
              ),
            );
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _ContentTab extends StatelessWidget {
  const _ContentTab({
    required this.admin,
    required this.title,
    required this.items,
    required this.onAdd,
  });

  final AdminProvider admin;
  final String title;
  final List<_AdminItem> items;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$title (${items.length})',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              ElevatedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Novo'),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const AppEmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'Nenhum item',
                  message: 'Use o botão Novo para cadastrar.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Wrap(
                        spacing: 2,
                        children: [
                          StatusChip(
                            label: item.status.label,
                            color: item.status == ContentStatus.approved
                                ? AppColors.brandGreenLight
                                : item.status == ContentStatus.rejected
                                ? AppColors.error
                                : AppColors.warning,
                          ),
                          IconButton(
                            onPressed: item.onEdit,
                            icon: const Icon(Icons.edit_outlined, size: 18),
                          ),
                          IconButton(
                            onPressed: item.onDelete,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab({required this.admin});

  final AdminProvider admin;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      itemCount: admin.profiles.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final profile = admin.profiles[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            profile.fullName.isEmpty ? profile.email : profile.fullName,
          ),
          subtitle: Text(profile.email),
          trailing: DropdownButton<UserRole>(
            value: profile.role,
            underline: const SizedBox.shrink(),
            items: [
              for (final role in UserRole.values)
                DropdownMenuItem(value: role, child: Text(role.label)),
            ],
            onChanged: (value) {
              if (value != null) admin.updateUserRole(profile.id, value);
            },
          ),
        );
      },
    );
  }
}
