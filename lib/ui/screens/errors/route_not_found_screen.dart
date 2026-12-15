import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../widgets/app_states.dart';

class RouteNotFoundScreen extends StatelessWidget {
  const RouteNotFoundScreen({super.key, this.location});

  final String? location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pagina nao encontrada')),
      body: AppEmptyState(
        icon: Icons.explore_off_outlined,
        title: 'Este caminho nao existe',
        message: location == null || location!.isEmpty
            ? 'O link pode estar incorreto ou o conteudo foi movido.'
            : 'O endereco "$location" nao foi encontrado no aplicativo.',
        actionLabel: 'Voltar ao inicio',
        onAction: () => context.go('/'),
      ),
    );
  }
}
