import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/carnaval_colors.dart';
import '../../../data/carnaval_ad_store.dart';
import '../../../data/carnaval_content.dart';
import '../../widgets/carnaval/carnaval_ui.dart';

class EstablishmentPurchaseScreen extends StatefulWidget {
  const EstablishmentPurchaseScreen({
    super.key,
    this.initialName,
    this.initialCategory,
  });

  final String? initialName;
  final String? initialCategory;

  @override
  State<EstablishmentPurchaseScreen> createState() =>
      _EstablishmentPurchaseScreenState();
}

class _AdPlan {
  const _AdPlan({
    required this.name,
    required this.price,
    required this.tagline,
    required this.benefits,
    this.highlighted = false,
  });

  final String name;
  final String price;
  final String tagline;
  final List<String> benefits;
  final bool highlighted;
}

const _plans = [
  _AdPlan(
    name: 'Básico',
    price: 'R\$ 29,90',
    tagline: 'Card na editoria + pin no mapa',
    benefits: [
      'Card com foto na editoria do comércio',
      'Pin no mapa do Carnaval',
      'Selo "Aberto no Carnaval"',
      'Horário, endereço e serviços',
      'Vigência de 05 a 10 de fevereiro',
    ],
  ),
  _AdPlan(
    name: 'Destaque',
    price: 'R\$ 59,90',
    tagline: 'Prioridade no mapa e na Home',
    highlighted: true,
    benefits: [
      'Tudo do plano Básico',
      'Posição prioritária no mapa e na lista',
      'Destaque na seção Carnaval da Home',
      'Foto de capa em evidência',
      'Selo de destaque na editoria',
    ],
  ),
  _AdPlan(
    name: 'Premium',
    price: 'R\$ 99,90',
    tagline: 'Marca em todo o app durante a folia',
    benefits: [
      'Tudo do plano Destaque',
      'Marca em Patrocinadores & apoio',
      'Espaço no banner da Home',
      'Publicação nas redes oficiais do acervo',
      'Relatório de visualizações do anúncio',
    ],
  ),
];

class _EstablishmentPurchaseScreenState
    extends State<EstablishmentPurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ownerController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _scrollController = ScrollController();

  int _selectedPlan = 1;
  String _payment = 'Pix';
  late String _category;
  bool _submitting = false;
  Map<String, dynamic>? _order;

  List<String> get _categories {
    final base = carnavalEstablishmentCategories
        .where((category) => category != 'Todos')
        .toList();
    if (!base.contains('Outro')) base.add('Outro');
    return base;
  }

  @override
  void initState() {
    super.initState();
    final requested = widget.initialCategory;
    _category = requested != null && _categories.contains(requested)
        ? requested
        : _categories.first;
    final name = widget.initialName;
    if (name != null && name.trim().isNotEmpty) {
      _nameController.text = name.trim();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ownerController.dispose();
    _whatsappController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final plan = _plans[_selectedPlan];
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final order = await CarnavalAdStore.save(
      planName: plan.name,
      price: plan.price,
      name: _nameController.text.trim(),
      owner: _ownerController.text.trim(),
      whatsapp: _whatsappController.text.trim(),
      category: _category,
      address: _addressController.text.trim(),
      payment: _payment,
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _order = order;
    });
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: CarnavalColors.ink,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: CarnavalColors.ink,
        body: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: CarnavalColors.nightGlow),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  _topBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 36),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 680),
                          child: order == null
                              ? _buildForm()
                              : _buildSuccess(order),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Voltar',
            onPressed: _back,
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          ),
          const Expanded(
            child: Text(
              'Anuncie no Carnaval',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: CarnavalColors.gold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: CarnavalColors.gold.withValues(alpha: 0.38),
              ),
            ),
            child: const Text(
              'DONO DE ESTABELECIMENTO',
              style: TextStyle(
                color: CarnavalColors.gold,
                fontSize: 7,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    final plan = _plans[_selectedPlan];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: CarnavalColors.carnival,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: CarnavalColors.magenta.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Coloque seu estabelecimento no mapa do Carnaval',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      height: 1.08,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Apareça na editoria do comércio, no mapa e na Home durante o Barreiras Folia 2027. Escolha o plano, preencha os dados e finalize o pedido.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.66),
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const _StepTitle(number: '1', title: 'Escolha o plano'),
        const SizedBox(height: 10),
        for (var index = 0; index < _plans.length; index++) ...[
          _PlanCard(
            plan: _plans[index],
            selected: _selectedPlan == index,
            onTap: () => setState(() => _selectedPlan = index),
          ),
          if (index != _plans.length - 1) const SizedBox(height: 10),
        ],
        const SizedBox(height: 24),
        const _StepTitle(number: '2', title: 'Dados do estabelecimento'),
        const SizedBox(height: 10),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(
                  'Nome do estabelecimento',
                  hint: 'Ex.: Café do Cais',
                  icon: Icons.storefront_rounded,
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Informe o nome do estabelecimento.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ownerController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(
                  'Nome do responsável',
                  hint: 'Quem cuida do estabelecimento',
                  icon: Icons.person_outline_rounded,
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Informe o nome do responsável.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _whatsappController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                keyboardType: TextInputType.phone,
                decoration: _inputDecoration(
                  'WhatsApp',
                  hint: '(77) 99999-9999',
                  icon: Icons.chat_bubble_outline_rounded,
                ),
                validator: (value) {
                  final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                  if (digits.length < 10) return 'Informe um WhatsApp válido.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                dropdownColor: const Color(0xFF2C1238),
                iconEnabledColor: Colors.white70,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: _inputDecoration(
                  'Categoria',
                  icon: Icons.category_outlined,
                ),
                items: [
                  for (final category in _categories)
                    DropdownMenuItem(
                      value: category,
                      child: Text(
                        category,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration(
                  'Endereço no Centro',
                  hint: 'Rua, praça ou ponto de referência',
                  icon: Icons.location_on_outlined,
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Informe o endereço do estabelecimento.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration(
                  'Serviços e diferenciais (opcional)',
                  hint:
                      'Ex.: Pix, Wi-Fi, banheiro, delivery, fotos com QR...',
                  icon: Icons.list_alt_rounded,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const _StepTitle(number: '3', title: 'Pagamento'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _PaymentOption(
                label: 'Pix',
                icon: Icons.pix_rounded,
                selected: _payment == 'Pix',
                onTap: () => setState(() => _payment = 'Pix'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PaymentOption(
                label: 'Cartão',
                icon: Icons.credit_card_rounded,
                selected: _payment == 'Cartão',
                onTap: () => setState(() => _payment = 'Cartão'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: CarnavalColors.teal.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: CarnavalColors.teal.withValues(alpha: 0.26),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: CarnavalColors.teal,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ao finalizar, seu pedido é registrado com um protocolo. A equipe Barreiras Cultura confirma os dados e envia o pagamento via ${_payment == 'Pix' ? 'Pix' : 'link de cartão seguro'}. A publicação no mapa e na editoria acontece após a confirmação.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.66),
                    fontSize: 10,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Plano ${plan.name}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    plan.price,
                    style: const TextStyle(
                      color: CarnavalColors.gold,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      plan.tagline,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const Text(
                    '05 a 10 de fevereiro',
                    style: TextStyle(
                      color: CarnavalColors.teal,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_submitting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: CircularProgressIndicator(
                    color: CarnavalColors.gold,
                    strokeWidth: 2.5,
                  ),
                )
              else
                CarnavalGradientButton(
                  label: 'Comprar por ${plan.price}',
                  icon: Icons.lock_rounded,
                  expand: true,
                  onPressed: _submit,
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Vagas limitadas por categoria para manter a editoria organizada. O pagamento só é cobrado após a confirmação dos dados pelo time Barreiras Cultura.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.38),
            fontSize: 9.5,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccess(Map<String, dynamic> order) {
    final protocol = order['protocol']?.toString() ?? '';
    final planName = order['plan']?.toString() ?? '';
    final price = order['price']?.toString() ?? '';
    final name = order['name']?.toString() ?? '';
    final payment = order['payment']?.toString() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 34),
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            gradient: CarnavalColors.carnival,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: CarnavalColors.magenta.withValues(alpha: 0.4),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 42,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Pedido registrado!',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: CarnavalColors.gold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: CarnavalColors.gold.withValues(alpha: 0.4),
            ),
          ),
          child: Text(
            protocol,
            style: const TextStyle(
              color: CarnavalColors.gold,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Recebemos o pedido do plano $planName para $name. Nossa equipe vai confirmar os dados e enviar o pagamento via $payment. Guarde o protocolo para acompanhar.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 12,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            children: [
              _SuccessRow(label: 'Plano', value: planName),
              _SuccessRow(label: 'Valor', value: price),
              _SuccessRow(label: 'Pagamento', value: payment),
              _SuccessRow(label: 'Categoria', value: order['category']?.toString() ?? ''),
              _SuccessRow(label: 'Endereço', value: order['address']?.toString() ?? ''),
              _SuccessRow(label: 'WhatsApp', value: order['whatsapp']?.toString() ?? ''),
              _SuccessRow(label: 'Protocolo', value: protocol, last: true),
            ],
          ),
        ),
        const SizedBox(height: 20),
        CarnavalGradientButton(
          label: 'Voltar',
          icon: Icons.arrow_back_rounded,
          expand: true,
          onPressed: _back,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() => _order = null),
          style: TextButton.styleFrom(foregroundColor: CarnavalColors.gold),
          child: const Text(
            'Fazer outro pedido',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(
    String label, {
    String? hint,
    IconData? icon,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null
          ? null
          : Icon(icon, size: 18, color: Colors.white60),
      labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.68)),
      floatingLabelStyle: const TextStyle(color: CarnavalColors.gold),
      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.32)),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.055),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(Colors.white.withValues(alpha: 0.14)),
      enabledBorder: border(Colors.white.withValues(alpha: 0.14)),
      focusedBorder: border(CarnavalColors.gold, 1.6),
      errorBorder: border(const Color(0xFFFF5C7A)),
      focusedErrorBorder: border(const Color(0xFFFF5C7A), 1.6),
      errorStyle: const TextStyle(color: Color(0xFFFF5C7A), fontSize: 10),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: CarnavalColors.carnival,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  final _AdPlan plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? CarnavalColors.magenta.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.055),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? CarnavalColors.gold
                  : Colors.white.withValues(alpha: 0.12),
              width: selected ? 1.6 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: CarnavalColors.magenta.withValues(alpha: 0.16),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          plan.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (plan.highlighted) ...[
                          const SizedBox(width: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              gradient: CarnavalColors.carnival,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'MAIS VENDIDO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 6.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    plan.price,
                    style: TextStyle(
                      color: selected
                          ? CarnavalColors.gold
                          : Colors.white.withValues(alpha: 0.86),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: selected ? CarnavalColors.carnival : null,
                      border: Border.all(
                        color: selected
                            ? Colors.transparent
                            : Colors.white.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 15,
                          )
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                plan.tagline,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.56),
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final benefit in plan.benefits)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: CarnavalColors.teal,
                          size: 11,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          benefit,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? CarnavalColors.teal.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.055),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? CarnavalColors.teal
                  : Colors.white.withValues(alpha: 0.14),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected ? CarnavalColors.teal : Colors.white70,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? CarnavalColors.teal : Colors.white38,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessRow extends StatelessWidget {
  const _SuccessRow({
    required this.label,
    required this.value,
    this.last = false,
  });

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.46),
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
