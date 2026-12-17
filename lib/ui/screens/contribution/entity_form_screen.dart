import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/cultural_entity.dart';
import '../../../models/enums.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../widgets/form_scaffold.dart';
import '../../widgets/image_url_field.dart';

class EntityFormScreen extends StatefulWidget {
  const EntityFormScreen({super.key, this.entity, this.adminMode = false});

  final CulturalEntity? entity;
  final bool adminMode;

  @override
  State<EntityFormScreen> createState() => _EntityFormScreenState();
}

class _EntityFormScreenState extends State<EntityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _history;
  late final TextEditingController _logo;
  late final TextEditingController _cover;
  late final TextEditingController _contact;
  late final TextEditingController _email;
  late final TextEditingController _instagram;
  late final TextEditingController _youtube;
  late final TextEditingController _whatsapp;
  late final TextEditingController _address;
  late final TextEditingController _neighborhood;
  late final TextEditingController _district;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  String? _categoryId;
  ContentStatus _status = ContentStatus.pending;

  @override
  void initState() {
    super.initState();
    final entity = widget.entity;
    final preset = GoRouterState.of(context).uri.queryParameters['category'];
    _name = TextEditingController(text: entity?.name ?? '');
    _description = TextEditingController(text: entity?.description ?? '');
    _history = TextEditingController(text: entity?.history ?? '');
    _logo = TextEditingController(text: entity?.logoUrl ?? '');
    _cover = TextEditingController(text: entity?.coverUrl ?? '');
    _contact = TextEditingController(text: entity?.contact ?? '');
    _email = TextEditingController(text: entity?.email ?? '');
    _instagram = TextEditingController(text: entity?.instagramUrl ?? '');
    _youtube = TextEditingController(text: entity?.youtubeUrl ?? '');
    _whatsapp = TextEditingController(text: entity?.whatsapp ?? '');
    _address = TextEditingController(text: entity?.address ?? '');
    _neighborhood = TextEditingController(text: entity?.neighborhood ?? '');
    _district = TextEditingController(text: entity?.district ?? 'Barreiras');
    _latitude = TextEditingController(text: entity?.latitude?.toString() ?? '');
    _longitude = TextEditingController(
      text: entity?.longitude?.toString() ?? '',
    );
    _categoryId = entity?.categoryId ?? preset;
    _status = entity?.status ?? ContentStatus.pending;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _history,
      _logo,
      _cover,
      _contact,
      _email,
      _instagram,
      _youtube,
      _whatsapp,
      _address,
      _neighborhood,
      _district,
      _latitude,
      _longitude,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final profile = auth.profile;
    if (profile == null) {
      if (mounted) context.push('/login');
      return;
    }
    final entity = CulturalEntity(
      id: widget.entity?.id ?? '',
      name: _name.text.trim(),
      description: _description.text.trim(),
      history: _history.text.trim(),
      categoryId: _categoryId,
      logoUrl: _logo.text.trim().isEmpty ? null : _logo.text.trim(),
      coverUrl: _cover.text.trim().isEmpty ? null : _cover.text.trim(),
      contact: _contact.text.trim().isEmpty ? null : _contact.text.trim(),
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      instagramUrl: _instagram.text.trim().isEmpty
          ? null
          : _instagram.text.trim(),
      youtubeUrl: _youtube.text.trim().isEmpty ? null : _youtube.text.trim(),
      whatsapp: _whatsapp.text.trim().isEmpty ? null : _whatsapp.text.trim(),
      address: _address.text.trim().isEmpty ? null : _address.text.trim(),
      neighborhood: _neighborhood.text.trim().isEmpty
          ? null
          : _neighborhood.text.trim(),
      district: _district.text.trim().isEmpty ? null : _district.text.trim(),
      latitude: double.tryParse(_latitude.text.replaceAll(',', '.')),
      longitude: double.tryParse(_longitude.text.replaceAll(',', '.')),
      status: widget.adminMode ? _status : ContentStatus.pending,
      imageCredit: widget.entity?.imageCredit,
      imageSourceUrl: widget.entity?.imageSourceUrl,
      createdBy: widget.entity?.createdBy ?? profile.id,
    );
    final admin = context.read<AdminProvider>();
    final submissions = context.read<SubmissionProvider>();
    final success = widget.adminMode
        ? await admin.saveEntity(entity) != null
        : await submissions.submitEntity(entity);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.adminMode
                ? 'Entidade salva.'
                : 'Entidade enviada para moderação.',
          ),
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível salvar a entidade.'),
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
      title: widget.entity == null ? 'Nova entidade' : 'Editar entidade',
      formKey: _formKey,
      saving: saving,
      submitLabel: widget.adminMode ? 'Salvar' : 'Enviar para moderacao',
      onSave: _save,
      children: [
        const FormSection(
          title: 'Identificação',
          subtitle: 'Dados principais da entidade ou coletivo',
          children: [],
        ),
        TextFormField(
          controller: _name,
          decoration: formDecoration('Nome da entidade'),
          validator: (value) => Validators.requiredText(value, label: 'o nome'),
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
          controller: _description,
          maxLines: 4,
          decoration: formDecoration('Descrição curta'),
          validator: (value) =>
              Validators.requiredText(value, label: 'a descrição'),
        ),
        const FormGap(),
        TextFormField(
          controller: _history,
          maxLines: 6,
          decoration: formDecoration('História da entidade'),
        ),
        const FormSection(title: 'Imagens', children: []),
        ImageUrlField(controller: _logo, label: 'Logotipo'),
        const FormGap(),
        ImageUrlField(controller: _cover, label: 'Imagem de capa'),
        const FormSection(
          title: 'Contato e redes',
          subtitle: 'Informações públicas para a comunidade encontrar você',
          children: [],
        ),
        TextFormField(
          controller: _contact,
          decoration: formDecoration('Contato'),
        ),
        const FormGap(),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: formDecoration('E-mail'),
          validator: (value) {
            if (value == null || value.trim().isEmpty) return null;
            return Validators.email(value);
          },
        ),
        const FormGap(),
        TextFormField(
          controller: _instagram,
          decoration: formDecoration('Instagram (URL)'),
          validator: Validators.url,
        ),
        const FormGap(),
        TextFormField(
          controller: _youtube,
          decoration: formDecoration('YouTube (URL)'),
          validator: Validators.url,
        ),
        const FormGap(),
        TextFormField(
          controller: _whatsapp,
          keyboardType: TextInputType.phone,
          decoration: formDecoration('WhatsApp'),
        ),
        const FormSection(
          title: 'Localização',
          subtitle: 'Bairro, endereço e coordenadas para o mapa cultural',
          children: [],
        ),
        TextFormField(
          controller: _address,
          decoration: formDecoration('Endereço'),
        ),
        const FormGap(),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _neighborhood,
                decoration: formDecoration('Bairro ou povoado'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: _district,
                decoration: formDecoration('Município'),
              ),
            ),
          ],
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
        ] else ...[
          const SizedBox(height: 18),
          Text(
            'Seu envio ficará pendente até a aprovação de um moderador.',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.hint,
              fontSize: 10,
            ),
          ),
        ],
      ],
    );
  }
}
