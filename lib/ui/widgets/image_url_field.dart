import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/storage_service.dart';
import '../../providers/auth_provider.dart';
import 'smart_image.dart';

class ImageUrlField extends StatefulWidget {
  const ImageUrlField({
    super.key,
    required this.controller,
    required this.label,
    this.hint = 'https://... ou assets/demo/...',
    this.aspectRatio = 16 / 9,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final double aspectRatio;

  @override
  State<ImageUrlField> createState() => _ImageUrlFieldState();
}

class _ImageUrlFieldState extends State<ImageUrlField> {
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    final auth = context.read<AuthProvider>();
    if (auth.isDemo) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Upload de imagem disponível com o Supabase configurado. '
              'No modo demonstração, use uma URL ou caminho de asset.',
            ),
          ),
        );
      }
      return;
    }
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1800,
      imageQuality: 82,
    );
    if (file == null || !mounted) return;
    setState(() => _uploading = true);
    try {
      final bytes = await file.readAsBytes();
      final profile = auth.profile;
      if (profile == null) throw StateError('Entre para enviar imagens.');
      final url = await StorageService().uploadImage(
        userId: profile.id,
        fileName: file.name,
        bytes: bytes,
      );
      widget.controller.text = url;
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Falha no upload: $error'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.controller.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.secondaryText,
              ),
        ),
        const SizedBox(height: 6),
        if (url.trim().isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: widget.aspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SmartImage(url: url),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: IconButton.filledTonal(
                      onPressed: () {
                        widget.controller.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded, size: 16),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.55),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (url.trim().isNotEmpty) const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  isDense: true,
                  prefixIcon: const Icon(Icons.link_rounded, size: 18),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              onPressed: _uploading ? null : _pickAndUpload,
              tooltip: 'Enviar imagem',
              icon: _uploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_rounded),
            ),
          ],
        ),
      ],
    );
  }
}
