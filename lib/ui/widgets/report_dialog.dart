import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/enums.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';

Future<void> showContentReport(
  BuildContext context, {
  required ContentType contentType,
  required String contentId,
}) async {
  final auth = context.read<AuthProvider>();
  if (!auth.isAuthenticated) {
    final go = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Entre para denunciar'),
        content: const Text(
          'A denúncia ajuda a manter o acervo seguro. Entre na sua conta para continuar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Agora nao'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Entrar'),
          ),
        ],
      ),
    );
    if (go == true && context.mounted) context.push('/login');
    return;
  }
  final reasonController = TextEditingController();
  final reason = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Denunciar conteudo'),
      content: TextField(
        controller: reasonController,
        maxLines: 4,
        decoration: const InputDecoration(
          labelText: 'Motivo',
          hintText: 'Descreva o problema encontrado',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            final text = reasonController.text.trim();
            if (text.length >= 5) Navigator.pop(dialogContext, text);
          },
          child: const Text('Enviar denuncia'),
        ),
      ],
    ),
  );
  reasonController.dispose();
  if (reason == null || reason.isEmpty || !context.mounted) return;
  try {
    await context.read<CatalogProvider>().submitReport(
          contentType: contentType,
          contentId: contentId,
          reason: reason,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Denúncia enviada para a moderação.'),
        ),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível enviar a denúncia agora.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
