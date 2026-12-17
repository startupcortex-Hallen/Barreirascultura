import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/cultural_space.dart';
import '../../../models/enums.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/catalog_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../widgets/form_scaffold.dart';
import '../../widgets/image_url_field.dart';

class SpaceFormScreen extends StatefulWidget {
  const SpaceFormScreen({super.key, this.space, this.adminMode = false});

  final CulturalSpace? space;
  final bool adminMode;

  @override
  State<SpaceFormScreen> createState() => _SpaceFormScreenState();
}

class _SpaceFormScreenState extends State<SpaceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _image;
  late final TextEditingController _address;
  late final TextEditingController _neighborhood;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  late final TextEditingController _contact;
  String? _categoryId;
  ContentStatus _status = ContentStatus.pending;

  @override
  void initState() {
    super.initState();
    final space = widget.space;
    final params = GoRouterState.of(context).uri.queryParameters;
    _name = TextEditingController(text: space?.name ?? '');
    _description = TextEditingController(text: space?.description ?? '');
    _image = TextEditingController(text: space?.imageUrl ?? '');
    _address = TextEditingController(text: space?.address ?? '');
    _neighborhood = TextEditingController(text: space?.neighborhood ?? '');
    _latitude = TextEditingController(text: space?.latitude?.toString() ?? '');
    _longitude = TextEditingController(
      text: space?.longitude?.toString() ?? '',
    );
    _contact = TextEditingController(text: space?.contact ?? '');
    _categoryId = space?.categoryId ?? params['category'];
    _status = space?.status ?? ContentStatus.pending;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _image,
      _address,
      _neighborhood,
      _latitude,
      _longitude,
      _contact,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = context.read<AuthProvider>().profile;
    if (profile == null) return;
    final space = CulturalSpace(
      id: widget.space?.id ?? '',
      name: _name.text.trim(),
      description: _description.text.trim(),
      categoryId: _categoryId,
      address: _address.text.trim().isEmpty ? null : _address.text.trim(),
      neighborhood: _neighborhood.text.trim().isEmpty
          ? null
          : _neighborhood.text.trim(),
      latitude: double.tryParse(_latitude.text.replaceAll(',', '.')),
      longitude: double.tryParse(_longitude.text.replaceAll(',', '.')),
      imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
      contact: _contact.text.trim().isEmpty ? null : _contact.text.trim(),
      status: widget.adminMode ? _status : ContentStatus.pending,
      imageCredit: widget.space?.imageCredit,
      imageSourceUrl: widget.space?.imageSourceUrl,
      createdBy: widget.space?.createdBy ?? profile.id,
    );
    final admin = context.read<AdminProvider>();
    final submissions = context.read<SubmissionProvider>();
    final success = widget.adminMode
        ? await admin.saveSpace(space) != null
        : await submissions.submitSpace(space);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.adminMode
                ? 'Espaco salvo.'
                : 'Espaco enviado para moderação.',
          ),
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível salvar o espaço.'),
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
      title: widget.space == null ? 'Novo espaco' : 'Editar espaco',
      formKey: _formKey,
      saving: saving,
      submitLabel: widget.adminMode ? 'Salvar' : 'Enviar para moderacao',
      onSave: _save,
      children: [
        const FormSection(
          title: 'Identificação',
          subtitle:
              'Praças, centros culturais, ateliês, pistas e outros lugares',
          children: [],
        ),
        TextFormField(
          controller: _name,
          decoration: formDecoration('Nome do espaço'),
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
          maxLines: 5,
          decoration: formDecoration('Descrição'),
          validator: (value) =>
              Validators.requiredText(value, label: 'a descrição'),
        ),
        const FormSection(title: 'Imagem', children: []),
        ImageUrlField(controller: _image, label: 'Imagem do espaço'),
        const FormSection(title: 'Localização e contato', children: []),
        TextFormField(
          controller: _address,
          decoration: formDecoration('Endereço'),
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
        const FormGap(),
        TextFormField(
          controller: _contact,
          decoration: formDecoration('Contato'),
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
