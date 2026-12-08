import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/artist.dart';
import '../../../models/enums.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../widgets/form_scaffold.dart';
import '../../widgets/image_url_field.dart';

class ArtistFormScreen extends StatefulWidget {
  const ArtistFormScreen({
    super.key,
    this.artist,
    this.adminMode = false,
  });

  final CulturalArtist? artist;
  final bool adminMode;

  @override
  State<ArtistFormScreen> createState() => _ArtistFormScreenState();
}

class _ArtistFormScreenState extends State<ArtistFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _artisticName;
  late final TextEditingController _biography;
  late final TextEditingController _photo;
  late final TextEditingController _contact;
  late final TextEditingController _instagram;
  String? _categoryId;
  ContentStatus _status = ContentStatus.pending;

  @override
  void initState() {
    super.initState();
    final artist = widget.artist;
    final params = GoRouterState.of(context).uri.queryParameters;
    _name = TextEditingController(text: artist?.name ?? '');
    _artisticName = TextEditingController(text: artist?.artisticName ?? '');
    _biography = TextEditingController(text: artist?.biography ?? '');
    _photo = TextEditingController(text: artist?.photoUrl ?? '');
    _contact = TextEditingController(text: artist?.contact ?? '');
    _instagram = TextEditingController(text: artist?.instagramUrl ?? '');
    _categoryId = artist?.categoryId ?? params['category'];
    _status = artist?.status ?? ContentStatus.pending;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _artisticName,
      _biography,
      _photo,
      _contact,
      _instagram,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = context.read<AuthProvider>().profile;
    if (profile == null) return;
    final artist = CulturalArtist(
      id: widget.artist?.id ?? '',
      name: _name.text.trim(),
      artisticName: _artisticName.text.trim().isEmpty
          ? null
          : _artisticName.text.trim(),
      biography: _biography.text.trim(),
      categoryId: _categoryId,
      photoUrl: _photo.text.trim().isEmpty ? null : _photo.text.trim(),
      contact: _contact.text.trim().isEmpty ? null : _contact.text.trim(),
      instagramUrl:
          _instagram.text.trim().isEmpty ? null : _instagram.text.trim(),
      status: widget.adminMode ? _status : ContentStatus.pending,
      imageCredit: widget.artist?.imageCredit,
      imageSourceUrl: widget.artist?.imageSourceUrl,
      createdBy: widget.artist?.createdBy ?? profile.id,
    );
    final admin = context.read<AdminProvider>();
    final submissions = context.read<SubmissionProvider>();
    final success = widget.adminMode
        ? await admin.saveArtist(artist) != null
        : await submissions.submitArtist(artist);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.adminMode
                ? 'Artista salvo.'
                : 'Artista enviado para moderação.',
          ),
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar o artista.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final saving = context.watch<SubmissionProvider>().saving ||
        context.watch<AdminProvider>().saving;
    return FormScreenScaffold(
      title: widget.artist == null ? 'Novo artista' : 'Editar artista',
      formKey: _formKey,
      saving: saving,
      submitLabel: widget.adminMode ? 'Salvar' : 'Enviar para moderacao',
      onSave: _save,
      children: [
        const FormSection(
          title: 'Identificação',
          subtitle: 'Artista, mestre, produtor ou agente cultural',
          children: [],
        ),
        TextFormField(
          controller: _name,
          decoration: formDecoration('Nome civil'),
          validator: (value) => Validators.requiredText(value, label: 'o nome'),
        ),
        const FormGap(),
        TextFormField(
          controller: _artisticName,
          decoration: formDecoration('Nome artístico'),
        ),
        const FormGap(),
        DropdownButtonFormField<String>(
          initialValue: _categoryId,
          decoration: formDecoration('Area cultural'),
          items: [
            for (final category in catalog.categories)
              DropdownMenuItem(value: category.id, child: Text(category.name)),
          ],
          onChanged: (value) => setState(() => _categoryId = value),
        ),
        const FormGap(),
        TextFormField(
          controller: _biography,
          maxLines: 6,
          decoration: formDecoration('Biografia'),
          validator: (value) =>
              Validators.requiredText(value, label: 'a biografia'),
        ),
        const FormSection(title: 'Imagem e contato', children: []),
        ImageUrlField(
          controller: _photo,
          label: 'Foto do artista',
          aspectRatio: 4 / 5,
        ),
        const FormGap(),
        TextFormField(
          controller: _contact,
          decoration: formDecoration('Contato'),
        ),
        const FormGap(),
        TextFormField(
          controller: _instagram,
          decoration: formDecoration('Instagram (URL)'),
          validator: Validators.url,
        ),
        if (widget.adminMode) ...[
          const FormSection(title: 'Moderação', children: []),
          DropdownButtonFormField<ContentStatus>(
            initialValue: _status,
            decoration: formDecoration('Status'),
            items: [
              for (final status in ContentStatus.values)
                DropdownMenuItem(value: status, child: Text(status.label)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _status = value);
            },
          ),
        ],
      ],
    );
  }
}
