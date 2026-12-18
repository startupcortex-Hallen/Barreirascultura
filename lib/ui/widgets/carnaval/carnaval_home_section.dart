import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/config/carnaval_config.dart';
import '../../../core/helpers/photo_download.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/carnaval_colors.dart';
import '../../../data/carnaval_content.dart';
import '../../../models/carnaval.dart';
import '../../../providers/navigation_provider.dart';
import '../smart_image.dart';
import 'carnaval_ui.dart';

class CarnavalHomeSection extends StatefulWidget {
  const CarnavalHomeSection({super.key});

  @override
  State<CarnavalHomeSection> createState() => _CarnavalHomeSectionState();
}

class _CarnavalHomeSectionState extends State<CarnavalHomeSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palcoEvents = <({CarnavalDay day, CarnavalEvent event})>[
      for (final day in carnavalDays)
        for (final event in day.events)
          if (event.kind == CarnavalEventKind.palco) (day: day, event: event),
    ];
    final photos = carnavalCoveragePhotos.take(6).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CarnavalHero(animation: _ambient, now: DateTime.now()),
          const SizedBox(height: 12),
          const _CarnavalQuickStats(),
          _RailHeader(
            eyebrow: 'Cantores & atrações',
            title: 'Quem faz a folia',
            subtitle:
                'Shows, cantores e apresentações no palco principal. Line-up oficial em atualização.',
            actionLabel: 'Programação',
            onAction: () => context.push('/carnaval?secao=programacao'),
          ),
          SizedBox(
            height: 178,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 2),
              itemCount: palcoEvents.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = palcoEvents[index];
                return _AttractionCard(day: item.day, event: item.event);
              },
            ),
          ),
          _RailHeader(
            eyebrow: 'Lojas abertas',
            title: 'Comércio na folia',
            subtitle:
                'Lojas e serviços do Centro Histórico com horário especial durante o Carnaval.',
            actionLabel: 'Editoria',
            onAction: () => context.read<NavigationProvider>().goToTab(2),
          ),
          SizedBox(
            height: 142,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 2),
              itemCount: carnavalEstablishments.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) =>
                  _ShopCard(shop: carnavalEstablishments[index], index: index),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.secondaryText,
                  size: 12,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    'Horários especiais da folia; confirme com cada lojista.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 8.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _RailHeader(
            eyebrow: 'Fotos do Folia',
            title: 'Sua foto na rua com QR',
            subtitle:
                'Tire sua foto com a logo Barreiras Cultura e receba o QR code para abrir o registro e o destino do evento.',
            actionLabel: 'Abrir cobertura',
            onAction: () => context.push('/carnaval?secao=fotos'),
          ),
          SizedBox(
            height: 134,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 2),
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) =>
                  _CoverageMiniCard(photo: photos[index]),
            ),
          ),
          const _RailHeader(
            eyebrow: 'Patrocinadores & apoio',
            title: 'Quem apoia a folia',
            subtitle:
                'Realização, apoio institucional e marcas que vestem o Carnaval de Barreiras.',
          ),
          SizedBox(
            height: 78,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 2),
              itemCount: carnavalSponsors.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                if (index == carnavalSponsors.length) {
                  return const _SponsorCtaCard();
                }
                return _SponsorCard(
                  sponsor: carnavalSponsors[index],
                  index: index,
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          const _CarnavalCta(),
        ],
      ),
    );
  }
}

class _CarnavalHero extends StatelessWidget {
  const _CarnavalHero({required this.animation, required this.now});

  final Animation<double> animation;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final pulse = 0.55 + (animation.value * 0.45);
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            boxShadow: [
              BoxShadow(
                color: CarnavalColors.magenta.withValues(
                  alpha: 0.2 + (pulse * 0.12),
                ),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
              BoxShadow(
                color: CarnavalColors.orange.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: SmartImage(
                  url: carnavalSecondaryImage,
                  alignment: Alignment.centerRight,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        CarnavalColors.ink.withValues(alpha: 0.98),
                        CarnavalColors.plum.withValues(alpha: 0.92),
                        CarnavalColors.wine.withValues(alpha: 0.55),
                        Colors.transparent,
                      ],
                      stops: const [0, 0.44, 0.74, 1],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _SparklePainter(
                    phase: animation.value,
                    color: CarnavalColors.gold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 330;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: CarnavalColors.lime,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: CarnavalColors.lime.withValues(
                                            alpha: pulse,
                                          ),
                                          blurRadius: 8,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'BARREIRAS FOLIA 2027',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.7,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'O Carnaval volta ao\nCentro Histórico',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: compact ? 20 : 23,
                                  fontWeight: FontWeight.w900,
                                  height: 1.06,
                                  letterSpacing: -0.4,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Blocos, cantores, lojas abertas, patrocinadores e fotos com QR no coração da cidade.',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  fontSize: 10.5,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 7,
                                runSpacing: 7,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.16,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      '05—10 FEV 2027',
                                      style: TextStyle(
                                        color: CarnavalColors.gold,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    CarnavalConfig.countdownLabel(now),
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _HeroAction(
                                    label: 'Abrir Carnaval',
                                    icon: Icons.arrow_forward_rounded,
                                    primary: true,
                                    onTap: () => context.push('/carnaval'),
                                  ),
                                  _HeroAction(
                                    label: 'Fotos & QR',
                                    icon: Icons.qr_code_2_rounded,
                                    onTap: () =>
                                        context.push('/carnaval?secao=fotos'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (!compact) ...[
                          const SizedBox(width: 10),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _DateMedallion(pulse: pulse),
                              const SizedBox(height: 10),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.22),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.celebration_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            gradient: primary ? CarnavalColors.carnival : null,
            color: primary ? null : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: primary
                  ? Colors.white.withValues(alpha: 0.22)
                  : Colors.white.withValues(alpha: 0.22),
            ),
            boxShadow: primary
                ? [
                    BoxShadow(
                      color: CarnavalColors.magenta.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                icon,
                color: primary ? Colors.white : CarnavalColors.gold,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateMedallion extends StatelessWidget {
  const _DateMedallion({required this.pulse});

  final double pulse;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 76,
      decoration: BoxDecoration(
        gradient: CarnavalColors.carnival,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: CarnavalColors.magenta.withValues(
              alpha: 0.35 + pulse * 0.15,
            ),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '05—10',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              height: 1,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'FEV',
            style: TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _CarnavalQuickStats extends StatelessWidget {
  const _CarnavalQuickStats();

  @override
  Widget build(BuildContext context) {
    final items =
        <
          ({
            IconData icon,
            String value,
            String label,
            String route,
            Color color,
          })
        >[
          (
            icon: Icons.view_agenda_rounded,
            value: '6',
            label: 'dias',
            route: '/carnaval?secao=programacao',
            color: CarnavalColors.gold,
          ),
          (
            icon: Icons.groups_rounded,
            value: '${carnavalBlocks.length}',
            label: 'blocos',
            route: '/carnaval?secao=blocos',
            color: CarnavalColors.pink,
          ),
          (
            icon: Icons.qr_code_2_rounded,
            value: '${carnavalCoveragePhotos.length}',
            label: 'fotos + QR',
            route: '/carnaval?secao=fotos',
            color: CarnavalColors.orange,
          ),
          (
            icon: Icons.map_rounded,
            value: '${carnavalPolos.length}',
            label: 'polos',
            route: '/carnaval?secao=polos',
            color: CarnavalColors.teal,
          ),
        ];
    return Row(
      children: [
        for (var index = 0; index < items.length; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: _QuickStatTile(
              icon: items[index].icon,
              value: items[index].value,
              label: items[index].label,
              color: items[index].color,
              onTap: () => context.push(items[index].route),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuickStatTile extends StatelessWidget {
  const _QuickStatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withValues(alpha: 0.32)),
                ),
                child: Icon(icon, color: color, size: 15),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailHeader extends StatelessWidget {
  const _RailHeader({
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 16,
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      eyebrow.toUpperCase(),
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryText,
                    letterSpacing: -0.2,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 2),
              child: TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionLabel!,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 10),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GlassTag extends StatelessWidget {
  const _GlassTag({required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: CarnavalColors.ink.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 10),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 7.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttractionCard extends StatelessWidget {
  const _AttractionCard({required this.day, required this.event});

  final CarnavalDay day;
  final CarnavalEvent event;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 166,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () =>
              context.push('/carnaval?dia=${day.day}&secao=programacao'),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SmartImage(
                    url: event.imageAsset ?? event.imageUrl,
                    fallbackIcon: Icons.music_note_rounded,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x33000000),
                          Color(0x00000000),
                          Color(0xE6100514),
                        ],
                        stops: [0, 0.42, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 9,
                    left: 9,
                    right: 9,
                    child: Row(
                      children: [
                        Flexible(
                          child: _GlassTag(
                            label:
                                '${day.weekday} ${day.shortDate} • ${event.time}',
                            color: CarnavalColors.gold,
                          ),
                        ),
                        const Spacer(),
                        const _GlassTag(
                          label: 'Palco',
                          color: CarnavalColors.teal,
                          icon: Icons.music_note_rounded,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 11,
                    right: 11,
                    bottom: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            height: 1.14,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          event.attractions,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 8.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Row(
                          children: [
                            Text(
                              'Ver no dia',
                              style: TextStyle(
                                color: CarnavalColors.gold,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: CarnavalColors.gold,
                              size: 11,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.shop, required this.index});

  final CarnavalEstablishment shop;
  final int index;

  static const _icons = [
    Icons.storefront_rounded,
    Icons.palette_rounded,
    Icons.restaurant_rounded,
    Icons.local_pharmacy_rounded,
    Icons.qr_code_2_rounded,
  ];

  static const _gradients = [
    [CarnavalColors.magenta, CarnavalColors.orange],
    [CarnavalColors.gold, CarnavalColors.orange],
    [CarnavalColors.orange, CarnavalColors.magenta],
    [CarnavalColors.teal, Color(0xFF2FB7FF)],
    [CarnavalColors.gold, CarnavalColors.teal],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _gradients[index % _gradients.length];
    final icon = _icons[index % _icons.length];
    final accent = shop.featured ? CarnavalColors.gold : CarnavalColors.teal;
    return SizedBox(
      width: 168,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.push('/carnaval/estabelecimento/${shop.id}'),
          child: Ink(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: shop.featured ? null : AppColors.surface,
              gradient: shop.featured
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        CarnavalColors.magenta.withValues(alpha: 0.22),
                        CarnavalColors.orange.withValues(alpha: 0.1),
                        AppColors.surface,
                      ],
                    )
                  : null,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: shop.featured
                    ? CarnavalColors.gold.withValues(alpha: 0.45)
                    : AppColors.outline,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: colors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: Colors.white, size: 17),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            shop.tag,
                            style: TextStyle(
                              color: accent,
                              fontSize: 7.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  shop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${shop.category} • ${shop.location}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  shop.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 8.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CoverageMiniCard extends StatelessWidget {
  const _CoverageMiniCard({required this.photo});

  final CarnavalCoveragePhoto photo;

  Future<void> _download(BuildContext context) async {
    final result = await PhotoDownload.download(
      url: photo.image,
      fileName: '${photo.id}.jpg',
    );
    if (!context.mounted) return;
    final message = switch (result) {
      'downloaded' => 'Foto baixada.',
      'opened' => 'Imagem aberta para salvar.',
      _ => 'Não foi possível baixar a foto agora.',
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final day = carnavalDayByNumber(photo.day);
    return SizedBox(
      width: 212,
      height: 132,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.push('/carnaval/foto/${photo.id}'),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SmartImage(
                    url: photo.image,
                    fallbackIcon: Icons.photo_camera_back_outlined,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x22000000),
                          Color(0x00000000),
                          Color(0xE6100514),
                        ],
                        stops: [0, 0.42, 1],
                      ),
                    ),
                  ),
                  const Positioned(
                    top: 8,
                    left: 8,
                    child: CarnavalBrandStamp(height: 9),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: CarnavalColors.ink.withValues(alpha: 0.62),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _download(context),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(
                            Icons.download_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 9,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${day?.weekday ?? ''} ${photo.day.toString().padLeft(2, '0')} FEV • ${photo.poloName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: CarnavalColors.gold,
                            fontSize: 7,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          photo.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Icons.qr_code_2_rounded,
                              color: CarnavalColors.gold,
                              size: 11,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Ver foto e QR',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 7.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white.withValues(alpha: 0.7),
                              size: 10,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SponsorCard extends StatelessWidget {
  const _SponsorCard({required this.sponsor, required this.index});

  final CarnavalSponsor sponsor;
  final int index;

  static const _gradients = [
    [CarnavalColors.magenta, CarnavalColors.orange, CarnavalColors.gold],
    [CarnavalColors.teal, Color(0xFF2FB7FF)],
    [CarnavalColors.gold, CarnavalColors.orange],
  ];

  String get _initials {
    final parts = sponsor.name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return parts;
  }

  @override
  Widget build(BuildContext context) {
    final colors = _gradients[index % _gradients.length];
    return SizedBox(
      width: 196,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                _initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    sponsor.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sponsor.role,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 8,
                      height: 1.3,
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

class _SponsorCtaCard extends StatelessWidget {
  const _SponsorCtaCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 196,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/carnaval/anuncie'),
          child: Ink(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: CarnavalColors.gold.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: CarnavalColors.gold.withValues(alpha: 0.42),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: CarnavalColors.gold.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: CarnavalColors.gold.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Icon(
                    Icons.add_business_rounded,
                    color: CarnavalColors.gold,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sua marca aqui',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Compre destaque',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 8,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: CarnavalColors.gold,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CarnavalCta extends StatelessWidget {
  const _CarnavalCta();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2B0C3A),
            const Color(0xFF4A0F32),
            CarnavalColors.magenta.withValues(alpha: 0.45),
          ],
        ),
        border: Border.all(color: CarnavalColors.gold.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: CarnavalColors.magenta.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: CarnavalColors.carnival,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.celebration_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Viva o Barreiras Folia 2027',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Programação completa, cobertura de fotos com QR e o caminho até cada evento.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 9.5,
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
            label: 'Abrir o Carnaval',
            icon: Icons.arrow_forward_rounded,
            expand: true,
            onPressed: () => context.push('/carnaval'),
          ),
        ],
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter({required this.phase, required this.color});

  final double phase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    const spots = [
      Offset(0.76, 0.18),
      Offset(0.9, 0.42),
      Offset(0.68, 0.8),
      Offset(0.52, 0.14),
      Offset(0.86, 0.74),
      Offset(0.6, 0.55),
    ];
    for (var i = 0; i < spots.length; i++) {
      final pulse = (math.sin((phase * math.pi * 2) + i) + 1) / 2;
      final spot = Offset(spots[i].dx * size.width, spots[i].dy * size.height);
      final radius = 1.4 + pulse * 2.2;
      paint.color = (i.isEven ? color : Colors.white).withValues(
        alpha: 0.24 + pulse * 0.38,
      );
      canvas.drawCircle(spot, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.color != color;
}
