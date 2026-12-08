import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/helpers/youtube_url.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/enums.dart';
import '../../../models/media_item.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../widgets/form_scaffold.dart';
import '../../widgets/image_url_field.dart';

class MediaFormScreen extends StatefulWidget {
  const MediaFormScreen({super.key, this.media, this.adminMode = false});

  final MediaItem? media;
  final bool adminMode;

  @override
  State<MediaFormScreen> createState() => _MediaFormScreenState();
}

class _MediaFormScreenState extends State<MediaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _youtube;
  late final TextEditingController _thumbnail;
  late final TextEditingController _external;
  late final TextEditingController _author;
  late final TextEditingController _duration;
  late final TextEditingController _tags;
  late final TextEditingController _displayOrder;
  MediaKind _kind = MediaKind.video;
  MediaVisibility _visibility = MediaVisibility.public;
  ContentStatus _status = ContentStatus.pending;
  String? _categoryId;
  String? _entityId;
  String? _projectId;
  String? _eventId;
  String? _artistId;
  DateTime? _recordedAt;
  bool _featured = false;

  @override
  void initState() {
    super.initState();
    final media = widget.media;
    final params = GoRouterState.of(context).uri.queryParameters;
    _title = TextEditingController(text: media?.title ?? '');
    _description = TextEditingController(text: media?.description ?? '');
    _youtube = TextEditingController(text: media?.youtubeVideoId ?? '');
    _thumbnail = TextEditingController(text: media?.thumbnailUrl ?? '');
    _external = TextEditingController(text: media?.externalUrl ?? '');
    _author = TextEditingController(text: media?.author ?? '');
    _duration = TextEditingController(
      text: media?.durationSeconds?.toString() ?? '',
    );
    _tags = TextEditingController(text: media?.tags.join(', ') ?? '');
    _displayOrder = TextEditingController(
      text: media?.displayOrder.toString() ?? '0',
    );
    _kind = media?.kind ?? MediaKind.video;
    _visibility = media?.visibility ?? MediaVisibility.public;
    _status = media?.status ?? ContentStatus.pending;
    _categoryId = media?.categoryId ?? params['category'];
    _entityId = media?.entityId ?? params['entity'];
    _projectId = media?.projectId ?? params['project'];
    _eventId = media?.eventId ?? params['event'];
    _artistId = media?.artistId;
    _recordedAt = media?.recordedAt;
    _featured = media?.featured ?? false;
  }

  @override
  void dispose() {
    for (final controller in [
      _title,
      _description,
      _youtube,
      _thumbnail,
      _external,
      _author,
      _duration,
      _tags,
      _displayOrder,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _recordedAt ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _recordedAt = date);
  }

  String get _recordedLabel {
    final date = _recordedAt;
    if (date == null) return 'Selecionar data do registro';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = context.read<AuthProvider>().profile;
    if (profile == null) return;
    final videoId = YoutubeUrl.extractId(_youtube.text);
    if (_kind.isPlayable && videoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Informe uma URL ou ID válido do YouTube para vídeos, entrevistas '
            'e documentários.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final media = MediaItem(
      id: widget.media?.id ?? '',
      title: _title.text.trim(),
      description: _description.text.trim(),
      kind: _kind,
      youtubeVideoId: videoId,
      thumbnailUrl: _thumbnail.text.trim().isEmpty
          ? null
          : _thumbnail.text.trim(),
      externalUrl: _external.text.trim().isEmpty ? null : _external.text.trim(),
      categoryId: _categoryId,
      entityId: _entityId,
      projectId: _projectId,
      eventId: _eventId,
      artistId: _artistId,
      author: _author.text.trim().isEmpty ? null : _author.text.trim(),
      recordedAt: _recordedAt,
      durationSeconds: int.tryParse(_duration.text.trim()),
      tags: _tags.text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
      visibility: _visibility,
      status: widget.adminMode ? _status : ContentStatus.pending,
      featured: widget.adminMode ? _featured : false,
      displayOrder: int.tryParse(_displayOrder.text.trim()) ?? 0,
      imageCredit: widget.media?.imageCredit,
      imageSourceUrl: widget.media?.imageSourceUrl,
      createdBy: widget.media?.createdBy ?? profile.id,
    );
    final admin = context.read<AdminProvider>();
    final submissions = context.read<SubmissionProvider>();
    final success = widget.adminMode
        ? await admin.saveMedia(media) != null
        : await submissions.submitMedia(media);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.adminMode
                ? 'Registro salvo.'
                : 'Registro enviado para moderação.',
          ),
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar o registro.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final adminEvents = context.watch<AdminProvider>().events;
    final events = widget.adminMode ? adminEvents : catalog.events;
    final saving =
        context.watch<SubmissionProvider>().saving ||
        context.watch<AdminProvider>().saving;
    return FormScreenScaffold(
      title: widget.media == null ? 'Novo registro' : 'Editar registro',
      formKey: _formKey,
      saving: saving,
      submitLabel: widget.adminMode ? 'Salvar' : 'Enviar para moderacao',
      onSave: _save,
      children: [
        const FormSection(
          title: 'Registro',
          subtitle: 'Vídeos, entrevistas, documentários, fotos e memórias',
          children: [],
        ),
        TextFormField(
          controller: _title,
          decoration: formDecoration('Título'),
          validator: (value) =>
              Validators.requiredText(value, label: 'o título'),
        ),
        const FormGap(),
        DropdownButtonFormField<MediaKind>(
          initialValue: _kind,
          decoration: formDecoration('Tipo de registro'),
          items: [
            for (final kind in MediaKind.values)
              DropdownMenuItem(value: kind, child: Text(kind.label)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _kind = value);
          },
        ),
        const FormGap(),
        TextFormField(
          controller: _description,
          maxLines: 5,
          decoration: formDecoration('Descrição'),
          validator: (value) =>
              Validators.requiredText(value, label: 'a descrição'),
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
        const FormSection(
          title: 'Vínculos',
          subtitle: 'Relacione o registro a uma entidade, projeto ou artista',
          children: [],
        ),
        DropdownButtonFormField<String>(
          initialValue: _entityId,
          decoration: formDecoration('Entidade (opcional)'),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('Sem entidade'),
            ),
            for (final entity in catalog.entities)
              DropdownMenuItem(value: entity.id, child: Text(entity.name)),
          ],
          onChanged: (value) => setState(() => _entityId = value),
        ),
        const FormGap(),
        DropdownButtonFormField<String>(
          initialValue: _projectId,
          decoration: formDecoration('Projeto (opcional)'),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('Sem projeto'),
            ),
            for (final project in catalog.projects)
              DropdownMenuItem(value: project.id, child: Text(project.title)),
          ],
          onChanged: (value) => setState(() => _projectId = value),
        ),
        const FormGap(),
        DropdownButtonFormField<String>(
          initialValue: _eventId,
          decoration: formDecoration('Temporada/evento (opcional)'),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('Sem temporada'),
            ),
            for (final event in events)
              DropdownMenuItem(value: event.id, child: Text(event.title)),
          ],
          onChanged: (value) => setState(() => _eventId = value),
        ),
        const FormGap(),
        DropdownButtonFormField<String>(
          initialValue: _artistId,
          decoration: formDecoration('Artista (opcional)'),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('Sem artista'),
            ),
            for (final artist in catalog.artists)
              DropdownMenuItem(
                value: artist.id,
                child: Text(artist.displayName),
              ),
          ],
          onChanged: (value) => setState(() => _artistId = value),
        ),
        const FormSection(
          title: 'Mídia',
          subtitle:
              'Use o player oficial do YouTube. Não retransmita vídeos de terceiros.',
          children: [],
        ),
        TextFormField(
          controller: _youtube,
          decoration: formDecoration(
            'URL ou ID do vídeo no YouTube',
            hint: 'https://www.youtube.com/watch?v=...',
          ),
          validator: (value) {
            if (!_kind.isPlayable) return null;
            if (YoutubeUrl.extractId(value) == null) {
              return 'Informe uma URL ou ID válido do YouTube';
            }
            return null;
          },
        ),
        const FormGap(),
        ImageUrlField(controller: _thumbnail, label: 'Capa / thumbnail'),
        const FormGap(),
        TextFormField(
          controller: _external,
          decoration: formDecoration(
            'Link externo (opcional)',
            hint: 'Documento, áudio ou página oficial',
          ),
          validator: Validators.url,
        ),
        const FormGap(),
        DropdownButtonFormField<MediaVisibility>(
          initialValue: _visibility,
          decoration: formDecoration('Visibilidade'),
          items: [
            for (final visibility in MediaVisibility.values)
              DropdownMenuItem(
                value: visibility,
                child: Text(visibility.label),
              ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _visibility = value);
          },
        ),
        const FormSection(title: 'Detalhes do acervo', children: []),
        TextFormField(
          controller: _author,
          decoration: formDecoration('Autor ou responsável'),
        ),
        const FormGap(),
        TextFormField(
          controller: _duration,
          keyboardType: TextInputType.number,
          decoration: formDecoration('Duração em segundos (opcional)'),
        ),
        const FormGap(),
        OutlinedButton(onPressed: _pickDate, child: Text(_recordedLabel)),
        const FormGap(),
        TextFormField(
          controller: _tags,
          decoration: formDecoration(
            'Tags',
            hint: 'Separe por vírgula. Ex: poesia, memória, capoeira',
          ),
        ),
        if (widget.adminMode) ...[
          const FormSection(title: 'Moderação e destaque', children: []),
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
          const FormGap(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _featured,
            onChanged: (value) => setState(() => _featured = value),
            title: const Text('Destacar na home'),
            subtitle: const Text(
              'Aparece nos banners principais quando aprovado.',
              style: TextStyle(fontSize: 10),
            ),
          ),
          TextFormField(
            controller: _displayOrder,
            keyboardType: TextInputType.number,
            decoration: formDecoration('Ordem de exibição'),
          ),
        ],
      ],
    );
  }
}
