import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/cultural_project.dart';
import '../../../models/enums.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../widgets/form_scaffold.dart';
import '../../widgets/image_url_field.dart';

class ProjectFormScreen extends StatefulWidget {
  const ProjectFormScreen({
    super.key,
    this.project,
    this.adminMode = false,
  });

  final CulturalProject? project;
  final bool adminMode;

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _objectives;
  late final TextEditingController _cover;
  late final TextEditingController _location;
  late final TextEditingController _neighborhood;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  late final TextEditingController _collaborators;
  String? _categoryId;
  String? _entityId;
  DateTime? _startDate;
  DateTime? _endDate;
  ContentStatus _status = ContentStatus.pending;

  @override
  void initState() {
    super.initState();
    final project = widget.project;
    final params = GoRouterState.of(context).uri.queryParameters;
    _title = TextEditingController(text: project?.title ?? '');
    _description = TextEditingController(text: project?.description ?? '');
    _objectives = TextEditingController(text: project?.objectives ?? '');
    _cover = TextEditingController(text: project?.coverUrl ?? '');
    _location = TextEditingController(text: project?.location ?? '');
    _neighborhood = TextEditingController(text: project?.neighborhood ?? '');
    _latitude =
        TextEditingController(text: project?.latitude?.toString() ?? '');
    _longitude =
        TextEditingController(text: project?.longitude?.toString() ?? '');
    _collaborators = TextEditingController(
      text: project?.collaborators.join(', ') ?? '',
    );
    _categoryId = project?.categoryId ?? params['category'];
    _entityId = project?.entityId ?? params['entity'];
    _startDate = project?.startDate;
    _endDate = project?.endDate;
    _status = project?.status ?? ContentStatus.pending;
  }

  @override
  void dispose() {
    for (final controller in [
      _title,
      _description,
      _objectives,
      _cover,
      _location,
      _neighborhood,
      _latitude,
      _longitude,
      _collaborators,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start
        ? (_startDate ?? DateTime.now())
        : (_endDate ?? _startDate ?? DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    setState(() {
      if (start) {
        _startDate = date;
      } else {
        _endDate = date;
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
    final project = CulturalProject(
      id: widget.project?.id ?? '',
      title: _title.text.trim(),
      description: _description.text.trim(),
      objectives: _objectives.text.trim(),
      categoryId: _categoryId,
      entityId: _entityId,
      coverUrl: _cover.text.trim().isEmpty ? null : _cover.text.trim(),
      location: _location.text.trim().isEmpty ? null : _location.text.trim(),
      neighborhood: _neighborhood.text.trim().isEmpty
          ? null
          : _neighborhood.text.trim(),
      latitude: double.tryParse(_latitude.text.replaceAll(',', '.')),
      longitude: double.tryParse(_longitude.text.replaceAll(',', '.')),
      startDate: _startDate,
      endDate: _endDate,
      collaborators: _collaborators.text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
      status: widget.adminMode ? _status : ContentStatus.pending,
      imageCredit: widget.project?.imageCredit,
      imageSourceUrl: widget.project?.imageSourceUrl,
      createdBy: widget.project?.createdBy ?? profile.id,
    );
    final admin = context.read<AdminProvider>();
    final submissions = context.read<SubmissionProvider>();
    final success = widget.adminMode
        ? await admin.saveProject(project) != null
        : await submissions.submitProject(project);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.adminMode
                ? 'Projeto salvo.'
                : 'Projeto enviado para moderação.',
          ),
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar o projeto.'),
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
      title: widget.project == null ? 'Novo projeto' : 'Editar projeto',
      formKey: _formKey,
      saving: saving,
      submitLabel: widget.adminMode ? 'Salvar' : 'Enviar para moderacao',
      onSave: _save,
      children: [
        const FormSection(
          title: 'Identificação',
          subtitle: 'Apresente o projeto cultural',
          children: [],
        ),
        TextFormField(
          controller: _title,
          decoration: formDecoration('Nome do projeto'),
          validator: (value) =>
              Validators.requiredText(value, label: 'o nome do projeto'),
        ),
        const FormGap(),
        DropdownButtonFormField<String>(
          initialValue: _categoryId,
          decoration: formDecoration('Area cultural'),
          items: [
            for (final category in catalog.categories)
              DropdownMenuItem(
                value: category.id,
                child: Text(category.name),
              ),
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
              DropdownMenuItem(
                value: entity.id,
                child: Text(entity.name),
              ),
          ],
          onChanged: (value) => setState(() => _entityId = value),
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
        TextFormField(
          controller: _objectives,
          maxLines: 4,
          decoration: formDecoration('Objetivos'),
        ),
        const FormSection(title: 'Imagem e período', children: []),
        ImageUrlField(controller: _cover, label: 'Capa do projeto'),
        const FormGap(),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _pickDate(start: true),
                child: Text('Início: ${_formatDate(_startDate)}'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () => _pickDate(start: false),
                child: Text('Fim: ${_formatDate(_endDate)}'),
              ),
            ),
          ],
        ),
        const FormGap(),
        TextFormField(
          controller: _collaborators,
          decoration: formDecoration(
            'Colaboradores',
            hint: 'Separe os nomes por vírgula',
          ),
        ),
        const FormSection(
          title: 'Localização',
          subtitle: 'Onde o projeto acontece',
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
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: formDecoration('Latitude'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: _longitude,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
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
