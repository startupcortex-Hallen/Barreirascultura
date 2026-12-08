import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/cultural_event.dart';
import '../../../models/enums.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../widgets/form_scaffold.dart';
import '../../widgets/image_url_field.dart';

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.event, this.adminMode = false});

  final CulturalEvent? event;
  final bool adminMode;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _cover;
  late final TextEditingController _location;
  late final TextEditingController _neighborhood;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  String? _categoryId;
  String? _entityId;
  String? _projectId;
  DateTime? _startAt;
  DateTime? _endAt;
  ContentStatus _status = ContentStatus.pending;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    final params = GoRouterState.of(context).uri.queryParameters;
    _title = TextEditingController(text: event?.title ?? '');
    _description = TextEditingController(text: event?.description ?? '');
    _cover = TextEditingController(text: event?.coverUrl ?? '');
    _location = TextEditingController(text: event?.location ?? '');
    _neighborhood = TextEditingController(text: event?.neighborhood ?? '');
    _latitude = TextEditingController(text: event?.latitude?.toString() ?? '');
    _longitude = TextEditingController(
      text: event?.longitude?.toString() ?? '',
    );
    _categoryId = event?.categoryId ?? params['category'];
    _entityId = event?.entityId ?? params['entity'];
    _projectId = event?.projectId ?? params['project'];
    _startAt = event?.startAt;
    _endAt = event?.endAt;
    _status = event?.status ?? ContentStatus.pending;
  }

  @override
  void dispose() {
    for (final controller in [
      _title,
      _description,
      _cover,
      _location,
      _neighborhood,
      _latitude,
      _longitude,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start
        ? (_startAt ?? DateTime.now())
        : (_endAt ?? _startAt ?? DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    setState(() {
      if (start) {
        _startAt = DateTime(date.year, date.month, date.day);
      } else {
        _endAt = DateTime(date.year, date.month, date.day);
      }
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Selecionar';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = context.read<AuthProvider>().profile;
    if (profile == null) return;
    final event = CulturalEvent(
      id: widget.event?.id ?? '',
      title: _title.text.trim(),
      description: _description.text.trim(),
      categoryId: _categoryId,
      entityId: _entityId,
      projectId: _projectId,
      coverUrl: _cover.text.trim().isEmpty ? null : _cover.text.trim(),
      location: _location.text.trim().isEmpty ? null : _location.text.trim(),
      neighborhood: _neighborhood.text.trim().isEmpty
          ? null
          : _neighborhood.text.trim(),
      latitude: double.tryParse(_latitude.text.replaceAll(',', '.')),
      longitude: double.tryParse(_longitude.text.replaceAll(',', '.')),
      startAt: _startAt,
      endAt: _endAt,
      status: widget.adminMode ? _status : ContentStatus.pending,
      imageCredit: widget.event?.imageCredit,
      imageSourceUrl: widget.event?.imageSourceUrl,
      sourceUrl: widget.event?.sourceUrl,
      createdBy: widget.event?.createdBy ?? profile.id,
    );
    final admin = context.read<AdminProvider>();
    final submissions = context.read<SubmissionProvider>();
    final success = widget.adminMode
        ? await admin.saveEvent(event) != null
        : await submissions.submitEvent(event);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.adminMode
                ? 'Evento salvo.'
                : 'Evento enviado para moderação.',
          ),
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar o evento.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final saving =
        context.watch<SubmissionProvider>().saving ||
        context.watch<AdminProvider>().saving;
    return FormScreenScaffold(
      title: widget.event == null ? 'Nova temporada' : 'Editar temporada',
      formKey: _formKey,
      saving: saving,
      submitLabel: widget.adminMode ? 'Salvar' : 'Enviar para moderacao',
      onSave: _save,
      children: [
        const FormSection(
          title: 'Evento ou temporada',
          subtitle:
              'A temporada agrupa os vídeos de um evento no padrão de episódios',
          children: [],
        ),
        TextFormField(
          controller: _title,
          decoration: formDecoration('Nome do evento'),
          validator: (value) =>
              Validators.requiredText(value, label: 'o nome do evento'),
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
        DropdownButtonFormField<String>(
          initialValue: _entityId,
          decoration: formDecoration('Entidade responsável (opcional)'),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('Sem entidade vinculada'),
            ),
            for (final entity in catalog.entities)
              DropdownMenuItem(value: entity.id, child: Text(entity.name)),
          ],
          onChanged: (value) => setState(() => _entityId = value),
        ),
        const FormGap(),
        DropdownButtonFormField<String>(
          initialValue: _projectId,
          decoration: formDecoration('Projeto relacionado (opcional)'),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('Sem projeto vinculado'),
            ),
            for (final project in catalog.projects)
              DropdownMenuItem(value: project.id, child: Text(project.title)),
          ],
          onChanged: (value) => setState(() => _projectId = value),
        ),
        const FormGap(),
        TextFormField(
          controller: _description,
          maxLines: 5,
          decoration: formDecoration('Descrição'),
          validator: (value) =>
              Validators.requiredText(value, label: 'a descrição'),
        ),
        const FormSection(title: 'Imagem e período', children: []),
        ImageUrlField(controller: _cover, label: 'Capa da temporada'),
        const FormGap(),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _pickDate(start: true),
                child: Text('Início: ${_formatDate(_startAt)}'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () => _pickDate(start: false),
                child: Text('Fim: ${_formatDate(_endAt)}'),
              ),
            ),
          ],
        ),
        const FormSection(
          title: 'Localização',
          subtitle: 'Onde o evento acontece',
          children: [],
        ),
        TextFormField(
          controller: _location,
          decoration: formDecoration('Local'),
        ),
        const FormGap(),
        TextFormField(
          controller: _neighborhood,
          decoration: formDecoration('Bairro ou povoado'),
        ),
        const FormGap(),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _latitude,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: formDecoration('Latitude'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: _longitude,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: formDecoration('Longitude'),
              ),
            ),
          ],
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
