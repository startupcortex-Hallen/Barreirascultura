import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/helpers/safe_url.dart';
import '../../../core/theme/carnaval_colors.dart';
import '../../../data/carnaval_content.dart';
import '../../../models/carnaval.dart';
import '../../widgets/carnaval/carnaval_establishment_style.dart';
import '../../widgets/carnaval/carnaval_ui.dart';
import '../../widgets/smart_image.dart';

class EstablishmentDetailScreen extends StatefulWidget {
  const EstablishmentDetailScreen({super.key, required this.establishmentId});

  final String establishmentId;

  @override
  State<EstablishmentDetailScreen> createState() =>
      _EstablishmentDetailScreenState();
}

class _EstablishmentDetailScreenState extends State<EstablishmentDetailScreen> {
  final _scroll = ScrollController();
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_handleScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _handleScroll() {
    final next = _scroll.offset > 90;
    if (next != _scrolled) setState(() => _scrolled = next);
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _openPurchase(CarnavalEstablishment establishment) {
    context.push(
      '/carnaval/anuncie?nome=${Uri.encodeComponent(establishment.name)}'
      '&categoria=${Uri.encodeComponent(establishment.category)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final establishment = carnavalEstablishmentById(widget.establishmentId);
    if (establishment == null) {
      return _EstablishmentNotFound(onBack: _goBack);
    }
    final colors = CarnivalEstablishmentStyle.colorsFor(establishment.category);
    final icon = CarnivalEstablishmentStyle.iconFor(establishment.category);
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
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: _scrolled ? CarnavalColors.ink : Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            tooltip: 'Voltar',
            onPressed: _goBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(
            'Estabelecimento',
            style: TextStyle(
              color: Colors.white.withValues(alpha: _scrolled ? 0.92 : 0),
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        body: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: CarnavalColors.nightGlow),
              ),
            ),
            SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 58,
                20,
                MediaQuery.paddingOf(context).bottom + 40,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _EstablishmentHero(
                        establishment: establishment,
                        gradientColors: colors,
                        icon: icon,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: colors,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(icon, color: Colors.white, size: 12),
                                const SizedBox(width: 5),
                                Text(
                                  establishment.category,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (establishment.featured)
                            const CarnavalTag(
                              label: 'Destaque da editoria',
                              color: CarnavalColors.gold,
                              filled: true,
                              icon: Icons.auto_awesome_rounded,
                            ),
                          CarnavalTag(
                            label: '${establishment.tag} no Carnaval',
                            color: CarnavalColors.teal,
                            filled: true,
                            icon: Icons.check_circle_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        establishment.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          height: 1.06,
                          letterSpacing: -0.7,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        establishment.description,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _InfoRow(
                        icon: Icons.schedule_rounded,
                        title: 'Horário no Carnaval',
                        value: establishment.hours,
                        note:
                            'Horário especial da folia; confirme com o estabelecimento.',
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(
                        icon: Icons.location_on_rounded,
                        title: 'Endereço',
                        value: establishment.address,
                        note: establishment.location,
                      ),
                      const SizedBox(height: 24),
                      const _SectionTitle(
                        eyebrow: 'Serviços & estrutura',
                        title: 'O que você encontra aqui',
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final service in establishment.services)
                            _ServicePill(label: service),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const _SectionTitle(
                        eyebrow: 'Editoria do Carnaval',
                        title: 'Sobre este estabelecimento',
                      ),
                      CarnavalGlassCard(
                        radius: 20,
                        padding: const EdgeInsets.all(16),
                        borderColor: CarnavalColors.gold.withValues(alpha: 0.22),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            CarnavalColors.gold.withValues(alpha: 0.1),
                            Colors.white.withValues(alpha: 0.03),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.menu_book_rounded,
                              color: CarnavalColors.gold,
                              size: 20,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                establishment.editorial,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 12,
                                  height: 1.55,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      CarnavalGlassCard(
                        radius: 20,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.map_rounded,
                                  color: CarnavalColors.teal,
                                  size: 19,
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Como chegar',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${establishment.address} • ${establishment.neighborhood}',
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.55,
                                          ),
                                          fontSize: 10,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            CarnavalGradientButton(
                              label: 'Abrir no mapa',
                              icon: Icons.near_me_rounded,
                              gradient: CarnavalColors.tealGlow,
                              expand: true,
                              onPressed: () => SafeUrl.launch(
                                'https://www.openstreetmap.org/?mlat=${establishment.lat}&mlon=${establishment.lng}#map=17/${establishment.lat}/${establishment.lng}',
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (establishment.hasPhotoService) ...[
                        const SizedBox(height: 18),
                        _PhotoServiceCta(
                          onOpen: () =>
                              context.push('/carnaval?secao=fotos'),
                        ),
                      ],
                      const SizedBox(height: 18),
                      _OwnerCta(
                        onBuy: () => _openPurchase(establishment),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Conteúdo editorial do comércio de Barreiras para o Barreiras Folia 2027. Serviços, horários e atrações podem mudar; confirme com o estabelecimento.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.36),
                          fontSize: 9.5,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EstablishmentHero extends StatelessWidget {
  const _EstablishmentHero({
    required this.establishment,
    required this.gradientColors,
    required this.icon,
  });

  final CarnavalEstablishment establishment;
  final List<Color> gradientColors;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SmartImage(
              url: establishment.image,
              fallbackIcon: icon,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x22000000),
                    Color(0x00000000),
                    Color(0xC7100514),
                  ],
                  stops: [0, 0.5, 1],
                ),
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: CarnavalColors.ink.withValues(alpha: 0.68),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: CarnavalColors.teal.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: CarnavalColors.lime,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      establishment.tag,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 14,
              child: Row(
                children: [
                  if (establishment.featured) ...[
                    const CarnavalBrandStamp(height: 18),
                    const SizedBox(width: 9),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: CarnavalColors.ink.withValues(alpha: 0.62),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          establishment.neighborhood,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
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
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.note,
  });

  final IconData icon;
  final String title;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return CarnavalGlassCard(
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: CarnavalColors.magenta.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: CarnavalColors.pink, size: 18),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    color: CarnavalColors.gold,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  note,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 9.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.eyebrow, required this.title});

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 16,
                height: 3,
                decoration: BoxDecoration(
                  gradient: CarnavalColors.carnival,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                eyebrow.toUpperCase(),
                style: const TextStyle(
                  color: CarnavalColors.gold,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.7,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServicePill extends StatelessWidget {
  const _ServicePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CarnivalEstablishmentStyle.serviceIcon(label),
            color: CarnavalColors.teal,
            size: 13,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoServiceCta extends StatelessWidget {
  const _PhotoServiceCta({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return CarnavalGlassCard(
      radius: 20,
      padding: const EdgeInsets.all(16),
      borderColor: CarnavalColors.gold.withValues(alpha: 0.32),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          CarnavalColors.gold.withValues(alpha: 0.16),
          CarnavalColors.magenta.withValues(alpha: 0.08),
          Colors.white.withValues(alpha: 0.02),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.qr_code_2_rounded,
                color: CarnavalColors.gold,
                size: 22,
              ),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Fotos na rua com QR code',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Cada registro tem QR code para abrir a foto em alta resolução, baixar e chegar ao destino do evento.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.62),
              fontSize: 10.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          CarnavalGradientButton(
            label: 'Abrir cobertura de fotos',
            icon: Icons.photo_library_rounded,
            expand: true,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

class _OwnerCta extends StatelessWidget {
  const _OwnerCta({required this.onBuy});

  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return CarnavalGlassCard(
      radius: 20,
      padding: const EdgeInsets.all(16),
      borderColor: CarnavalColors.pink.withValues(alpha: 0.28),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          CarnavalColors.plum.withValues(alpha: 0.85),
          CarnavalColors.wine.withValues(alpha: 0.55),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'É seu estabelecimento?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Compre um plano para aparecer na editoria, no mapa e na Home durante o Barreiras Folia 2027.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: 10.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          CarnavalGradientButton(
            label: 'Comprar destaque',
            icon: Icons.add_business_rounded,
            expand: true,
            onPressed: onBuy,
          ),
        ],
      ),
    );
  }
}

class _EstablishmentNotFound extends StatelessWidget {
  const _EstablishmentNotFound({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CarnavalColors.ink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Voltar',
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: CarnavalColors.nightGlow),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  color: CarnavalColors.gold,
                  size: 48,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Estabelecimento não encontrado',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'O link pode estar incorreto ou o anúncio ainda não foi publicado.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.62),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                CarnavalGradientButton(
                  label: 'Voltar',
                  icon: Icons.arrow_back_rounded,
                  onPressed: onBack,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
