import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/app_brand_bar.dart';
import '../../widgets/brand_logo.dart';

class ContributionHubScreen extends StatelessWidget {
  const ContributionHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final params = GoRouterState.of(context).uri.queryParameters;
    final category = params['category'] ?? '';
    final entity = params['entity'] ?? '';
    final project = params['project'] ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppBrandBar(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
              children: [
                const Center(
                  child: BrandLogo(size: 64, showName: true),
                ),
                const SizedBox(height: 18),
                Text(
                  'Contribua com o acervo',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Artistas, entidades, coletivos, grupos e agentes culturais '
                  'podem cadastrar suas informações, projetos e registros. '
                  'Todo conteúdo enviado passa por moderação antes de ser '
                  'publicado.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondaryText,
                        height: 1.55,
                      ),
                ),
                const SizedBox(height: 22),
                if (!auth.isAuthenticated)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.brandGreenLight,
                          size: 30,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Entre para enviar sua contribuição.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => context.push('/login'),
                            child: const Text('Entrar ou criar conta'),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (!auth.canContribute)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.brandBlue,
                          size: 30,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sua conta está como visitante.',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Para enviar entidades, projetos e registros, solicite '
                          'à administração a permissão de colaborador ou gestor '
                          'de entidade.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.secondaryText,
                                height: 1.5,
                              ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  _ContributionCard(
                    icon: Icons.groups_rounded,
                    title: 'Entidade ou coletivo',
                    description:
                        'Cadastre a história, a categoria, a localização e os '
                        'contatos do seu grupo.',
                    onTap: () => context.push(
                      '/contribuir/entidade?category=$category',
                    ),
                  ),
                  _ContributionCard(
                    icon: Icons.folder_rounded,
                    title: 'Projeto cultural',
                    description:
                        'Registre uma iniciativa, oficina, festival ou ação '
                        'cultural realizada em Barreiras.',
                    onTap: () => context.push(
                      '/contribuir/projeto?category=$category&entity=$entity',
                    ),
                  ),
                  _ContributionCard(
                    icon: Icons.event_outlined,
                    title: 'Evento ou temporada',
                    description:
                        'Cadastre um evento e agrupe os vídeos dele em uma '
                        'temporada com episódios.',
                    onTap: () => context.push(
                      '/contribuir/evento?category=$category&entity=$entity&project=$project',
                    ),
                  ),
                  _ContributionCard(
                    icon: Icons.video_library_rounded,
                    title: 'Registro do acervo',
                    description:
                        'Envie vídeos do YouTube, entrevistas, documentários, '
                        'fotografias e registros históricos.',
                    onTap: () => context.push(
                      '/contribuir/midia?category=$category&entity=$entity&project=$project',
                    ),
                  ),
                  _ContributionCard(
                    icon: Icons.location_city_rounded,
                    title: 'Espaço cultural',
                    description:
                        'Cadastre praças, centros culturais, ateliês, pistas e '
                        'outros lugares de prática cultural.',
                    onTap: () => context.push(
                      '/contribuir/espaco?category=$category',
                    ),
                  ),
                  _ContributionCard(
                    icon: Icons.person_rounded,
                    title: 'Artista ou agente cultural',
                    description:
                        'Apresente artistas, mestres, produtores e agentes que '
                        'atuam na cultura de Barreiras.',
                    onTap: () => context.push(
                      '/contribuir/artista?category=$category',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.brandBlueDeep.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.brandBlue,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Conteúdos enviados ficam como pendentes até a '
                            'aprovação de um moderador. Você pode acompanhar '
                            'o status em seu perfil.',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.secondaryText,
                                  height: 1.5,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContributionCard extends StatelessWidget {
  const _ContributionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.secondaryText,
                            height: 1.4,
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.hint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
