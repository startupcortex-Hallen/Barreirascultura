import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/artist.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/cultural_entity.dart';
import '../../../models/cultural_event.dart';
import '../../../models/cultural_project.dart';
import '../../../models/cultural_space.dart';
import '../../../models/enums.dart';
import '../../../models/media_item.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../navigation/open_entry.dart';
import '../../widgets/app_brand_bar.dart';
import '../../widgets/content_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/theme_mode_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CatalogProvider>().loadIfNeeded();
      if (context.read<AuthProvider>().isAuthenticated) {
        context.read<SubmissionProvider>().loadMine();
      }
    });
  }

  Future<void> _editProfile(AuthProvider auth) async {
    final profile = auth.profile;
    if (profile == null) return;
    final nameController = TextEditingController(text: profile.fullName);
    final phoneController = TextEditingController(text: profile.phone ?? '');
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar perfil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nome completo'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Telefone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (result != true || !mounted) {
      nameController.dispose();
      phoneController.dispose();
      return;
    }
    await auth.updateProfile(
      fullName: nameController.text.trim(),
      phone: phoneController.text.trim(),
    );
    nameController.dispose();
    phoneController.dispose();
  }

  Future<void> _editEntry(
    SubmissionProvider submissions,
    CatalogEntry entry,
  ) async {
    final adminMode = context.read<AuthProvider>().canModerate;
    switch (entry.type) {
      case ContentType.media:
        final MediaItem? item = _find(
          submissions.media,
          entry.id,
          (media) => media.id,
        );
        if (item == null) return;
        context.push(
          adminMode ? '/admin/midia' : '/contribuir/midia',
          extra: item,
        );
        break;
      case ContentType.entity:
        final CulturalEntity? item = _find(
          submissions.entities,
          entry.id,
          (entity) => entity.id,
        );
        if (item == null) return;
        context.push(
          adminMode ? '/admin/entidade' : '/contribuir/entidade',
          extra: item,
        );
        break;
      case ContentType.project:
        final CulturalProject? item = _find(
          submissions.projects,
          entry.id,
          (project) => project.id,
        );
        if (item == null) return;
        context.push(
          adminMode ? '/admin/projeto' : '/contribuir/projeto',
          extra: item,
        );
        break;
      case ContentType.artist:
        final CulturalArtist? item = _find(
          submissions.artists,
          entry.id,
          (artist) => artist.id,
        );
        if (item == null) return;
        context.push(
          adminMode ? '/admin/artista' : '/contribuir/artista',
          extra: item,
        );
        break;
      case ContentType.space:
        final CulturalSpace? item = _find(
          submissions.spaces,
          entry.id,
          (space) => space.id,
        );
        if (item == null) return;
        context.push(
          adminMode ? '/admin/espaco' : '/contribuir/espaco',
          extra: item,
        );
        break;
      case ContentType.event:
        final CulturalEvent? item = _find(
          submissions.events,
          entry.id,
          (event) => event.id,
        );
        if (item == null) return;
        context.push(
          adminMode ? '/admin/evento' : '/contribuir/evento',
          extra: item,
        );
        break;
    }
  }

  T? _find<T>(List<T> items, String id, String Function(T item) idOf) {
    for (final item in items) {
      if (idOf(item) == id) return item;
    }
    return null;
  }

  Future<void> _deleteEntry(
    SubmissionProvider submissions,
    CatalogEntry entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir contribuicao'),
        content: Text(
          'Deseja excluir "${entry.title}"? Esta acao nao pode ser desfeita.',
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
    if (confirmed != true || !mounted) return;
    final ok = await submissions.deleteOwnContent(entry.type, entry.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Contribuicao excluida.'
              : 'Nao foi possivel excluir a contribuicao.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final catalog = context.watch<CatalogProvider>();
    final submissions = context.watch<SubmissionProvider>();
    final profile = auth.profile;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          AppBrandBar(showAdmin: auth.canModerate),
          Expanded(
            child: profile == null
                ? _GuestProfile(auth: auth)
                : RefreshIndicator(
                    onRefresh: () async {
                      await catalog.refresh();
                      await submissions.loadMine();
                      await catalog.refreshUserData();
                    },
                    color: AppColors.brandGreenLight,
                    backgroundColor: AppColors.surface,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                      children: [
                        _ProfileHeader(
                          name: profile.fullName.isEmpty
                              ? profile.email
                              : profile.fullName,
                          email: profile.email,
                          role: profile.role,
                          avatarUrl: profile.avatarUrl,
                          demo: auth.isDemo,
                          onEdit: () => _editProfile(auth),
                        ),
                        const SizedBox(height: 14),
                        const ThemeModeTile(),
                        const SizedBox(height: 10),
                        _actions(auth),
                        const SizedBox(height: 8),
                        const SectionHeader(
                          title: 'Minhas contribuições',
                          subtitle:
                              'Conteúdos enviados por você e seu status de moderação',
                          topPadding: 14,
                        ),
                        if (submissions.loading)
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (submissions.myEntries.isEmpty)
                          _emptyContributions()
                        else
                          for (final entry in submissions.myEntries)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _SubmissionTile(
                                entry: entry,
                                canManage: auth.canContribute,
                                onEdit: () => _editEntry(submissions, entry),
                                onDelete: () =>
                                    _deleteEntry(submissions, entry),
                                onTap: () => openCatalogEntry(context, entry),
                              ),
                            ),
                        if (catalog.favoriteIds.isNotEmpty) ...[
                          const SectionHeader(
                            title: 'Favoritos',
                            subtitle: 'Registros que você guardou no acervo',
                          ),
                          SizedBox(
                            height: 236,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: catalog.favoriteIds.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                final id = catalog.favoriteIds.elementAt(index);
                                final media = catalog.mediaById(id);
                                if (media == null) {
                                  return const SizedBox.shrink();
                                }
                                final entry = CatalogEntry.fromMedia(media);
                                return ContentCard(
                                  entry: entry,
                                  onTap: () => openCatalogEntry(context, entry),
                                );
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        OutlinedButton.icon(
                          onPressed: () => auth.signOut(),
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: const Text('Sair da conta'),
                        ),
                        if (auth.isDemo) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Você está no modo demonstração. Os dados ficam '
                            'somente nesta sessão.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.hint,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _actions(AuthProvider auth) {
    return Column(
      children: [
        if (auth.canContribute)
          InkWell(
            onTap: () => context.push('/contribuir'),
            borderRadius: BorderRadius.circular(14),
            child: Ink(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.add_circle_outline_rounded,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Enviar para o acervo',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        Text(
                          'Entidade, projeto, espaco ou registro cultural.',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white70,
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined, color: AppColors.brandBlue),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Sua conta é de visitante. Solicite à administração a '
                    'permissão de colaborador para enviar conteúdos.',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.secondaryText,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (auth.canModerate) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => context.push('/admin'),
            icon: const Icon(Icons.dashboard_customize_outlined, size: 18),
            label: const Text('Painel administrativo'),
          ),
        ],
      ],
    );
  }

  Widget _emptyContributions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, color: AppColors.hint, size: 36),
          const SizedBox(height: 8),
          Text(
            'Nenhuma contribuição enviada ainda.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.push('/contribuir'),
            child: const Text('Contribuir agora'),
          ),
        ],
      ),
    );
  }
}

class _GuestProfile extends StatelessWidget {
  const _GuestProfile({required this.auth});

  final AuthProvider auth;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
      children: [
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.brandGradient,
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Colors.white,
              size: 42,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Sua cultura, sua voz',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          'Entre para favoritar registros, acompanhar suas contribuições e '
          'ajudar a construir o acervo cultural de Barreiras.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.secondaryText,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        const ThemeModeTile(),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => context.push('/login'),
          child: const Text('Entrar'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => context.push('/registro'),
          child: const Text('Criar conta'),
        ),
        if (auth.isDemo) ...[
          const SizedBox(height: 22),
          const Divider(),
          const SizedBox(height: 14),
          Text(
            'Modo demonstração',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.brandGreenLight,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              await auth.signInDemo();
              if (context.mounted) {
                context.read<CatalogProvider>().refreshUserData();
              }
            },
            icon: const Icon(Icons.shield_outlined, size: 18),
            label: const Text('Entrar como administrador demo'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await auth.signInDemo(role: UserRole.contributor);
              if (context.mounted) {
                context.read<CatalogProvider>().refreshUserData();
              }
            },
            icon: const Icon(Icons.edit_note_rounded, size: 18),
            label: const Text('Entrar como colaborador demo'),
          ),
        ],
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.role,
    required this.onEdit,
    required this.demo,
    this.avatarUrl,
  });

  final String name;
  final String email;
  final UserRole role;
  final VoidCallback onEdit;
  final bool demo;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.brandGradient,
            ),
            alignment: Alignment.center,
            child: Text(
              name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    RoleChip(label: role.label),
                    if (demo)
                      StatusChip(label: 'DEMO', color: AppColors.brandBlue),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 20),
            tooltip: 'Editar perfil',
          ),
        ],
      ),
    );
  }
}

class _SubmissionTile extends StatelessWidget {
  const _SubmissionTile({
    required this.entry,
    required this.onTap,
    this.canManage = false,
    this.onEdit,
    this.onDelete,
  });

  final CatalogEntry entry;
  final VoidCallback onTap;
  final bool canManage;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  Color _statusColor(ContentStatus status) {
    switch (status) {
      case ContentStatus.approved:
        return AppColors.brandGreenLight;
      case ContentStatus.rejected:
        return AppColors.error;
      case ContentStatus.archived:
        return AppColors.hint;
      case ContentStatus.draft:
        return AppColors.brandBlue;
      case ContentStatus.pending:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${entry.badge ?? entry.type.label} • ${entry.subtitle ?? 'Barreiras Cultura'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusChip(
              label: entry.status.label,
              color: _statusColor(entry.status),
            ),
            if (canManage)
              PopupMenuButton<String>(
                tooltip: 'Gerenciar contribuicao',
                onSelected: (value) {
                  if (value == 'edit') onEdit?.call();
                  if (value == 'delete') onDelete?.call();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('Editar contribuicao'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Excluir contribuicao'),
                  ),
                ],
              )
            else
              Icon(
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
