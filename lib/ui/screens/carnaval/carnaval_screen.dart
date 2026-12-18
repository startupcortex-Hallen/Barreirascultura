import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/helpers/safe_url.dart';

import '../../../core/config/carnaval_config.dart';
import '../../../core/theme/carnaval_colors.dart';
import '../../../data/carnaval_content.dart';
import '../../../models/carnaval.dart';
import '../../widgets/animated_card_entry.dart';
import '../../widgets/carnaval/carnaval_coverage_section.dart';
import '../../widgets/carnaval/carnaval_event_card.dart';
import '../../widgets/carnaval/carnaval_photo_gallery.dart';
import '../../widgets/carnaval/carnaval_ui.dart';
import '../../widgets/smart_image.dart';

class CarnavalScreen extends StatefulWidget {
  const CarnavalScreen({super.key, this.initialDay, this.initialSection});

  final int? initialDay;
  final String? initialSection;

  @override
  State<CarnavalScreen> createState() => _CarnavalScreenState();
}

class _CarnavalScreenState extends State<CarnavalScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;
  final _scroll = ScrollController();
  final _scheduleKey = GlobalKey();
  final _coverageKey = GlobalKey();
  final _blocksKey = GlobalKey();
  final _galleryKey = GlobalKey();
  final _polosKey = GlobalKey();
  late int _selectedDay;
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _selectedDay = _initialDay();
    _scroll.addListener(_handleScroll);
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = switch (widget.initialSection) {
        'programacao' => _scheduleKey,
        'blocos' => _blocksKey,
        'fotos' || 'cobertura' => _coverageKey,
        'acervo' => _galleryKey,
        'polos' => _polosKey,
        _ => null,
      };
      if (key != null) _scrollTo(key);
    });
  }

  void _handleScroll() {
    final next = _scroll.offset > 140;
    if (next != _scrolled) setState(() => _scrolled = next);
  }

  int _initialDay() {
    final requested = widget.initialDay;
    if (requested != null) {
      final index = carnavalDays.indexWhere((day) => day.day == requested);
      if (index != -1) return index;
    }
    final now = DateTime.now();
    if (now.year == 2027 && now.month == 2 && now.day >= 5 && now.day <= 10) {
      return (now.day - 5).clamp(0, carnavalDays.length - 1);
    }
    return 0;
  }

  @override
  void dispose() {
    _scroll.removeListener(_handleScroll);
    _scroll.dispose();
    _ambient.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final context = key.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  Future<void> _share() async {
    await Clipboard.setData(
      const ClipboardData(
        text:
            'Barreiras Folia 2027 • 05 a 10 de fevereiro • Centro Histórico de Barreiras'
            ' • https://startupcortex-hallen.github.io/Barreirascultura/#/carnaval',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Link do Carnaval copiado.')));
  }

  void _openExternal(String url) {
    SafeUrl.launch(url);
  }

  @override
  Widget build(BuildContext context) {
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
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          actions: [
            IconButton(
              tooltip: 'Compartilhar',
              onPressed: _share,
              icon: const Icon(Icons.ios_share_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: Stack(
          children: [
            Positioned.fill(child: _CarnavalBackground(animation: _ambient)),
            CustomScrollView(
              controller: _scroll,
              slivers: [
                SliverToBoxAdapter(
                  child: _Hero(
                    onSchedule: () => _scrollTo(_scheduleKey),
                    onMap: () => _scrollTo(_polosKey),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ContentWidth(
                    child: _QuickNav(
                      onSchedule: () => _scrollTo(_scheduleKey),
                      onCoverage: () => _scrollTo(_coverageKey),
                      onBlocks: () => _scrollTo(_blocksKey),
                      onGallery: () => _scrollTo(_galleryKey),
                      onPolos: () => _scrollTo(_polosKey),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ContentWidth(
                    child: _ProgramNote(onOpenSource: _openExternal),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ContentWidth(
                    key: _scheduleKey,
                    child: _ScheduleSection(
                      selectedDay: _selectedDay,
                      onDaySelected: (index) {
                        setState(() => _selectedDay = index);
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ContentWidth(
                    key: _coverageKey,
                    child: const CarnavalCoverageSection(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ContentWidth(
                    key: _blocksKey,
                    child: _BlocksSection(onOpenSource: _openExternal),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ContentWidth(
                    key: _galleryKey,
                    child: _GallerySection(onOpenSource: _openExternal),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ContentWidth(
                    key: _polosKey,
                    child: _PolosSection(onOpenMap: _openExternal),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ContentWidth(
                    child: _TributeSection(onOpenSource: _openExternal),
                  ),
                ),
                SliverToBoxAdapter(child: _ContentWidth(child: _BeforeYouGo())),
                SliverToBoxAdapter(
                  child: _ContentWidth(
                    child: _CarnavalFooter(onOpenSource: _openExternal),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 46)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ContentWidth extends StatelessWidget {
  const _ContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: child,
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onSchedule, required this.onMap});

  final VoidCallback onSchedule;
  final VoidCallback onMap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final titleSize = width >= 1000
        ? 82.0
        : width >= 700
        ? 66.0
        : width >= 430
        ? 54.0
        : 45.0;
    final horizontal = width >= 700 ? 42.0 : 20.0;
    return SizedBox(
      height: width >= 700 ? 700 : 650,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SmartImage(url: carnavalHeroImage, alignment: Alignment.center),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x55000000),
                  Color(0x44100718),
                  Color(0xCC100514),
                  CarnavalColors.ink,
                ],
                stops: [0, 0.28, 0.72, 1],
              ),
            ),
          ),
          Positioned.fill(child: CustomPaint(painter: _HeroParticles())),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(horizontal, 76, horizontal, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  color: CarnavalColors.gold,
                                  size: 13,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'BARREIRAS FOLIA 2027',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        'CARNAVAL CULTURAL • CENTRO HISTÓRICO',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'BARREIRAS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: titleSize,
                          fontWeight: FontWeight.w900,
                          height: 0.86,
                          letterSpacing: -3,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.34),
                              blurRadius: 18,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                      ),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            CarnavalColors.sunset.createShader(bounds),
                        child: Text(
                          'FOLIA 2027',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: titleSize,
                            fontWeight: FontWeight.w900,
                            height: 0.95,
                            letterSpacing: -3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 540),
                        child: Text(
                          'Seis dias para celebrar a cultura de Barreiras no coração da cidade. Blocos, encontros, música e memória no Barreiras Folia 2027.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: width >= 700 ? 15 : 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          CarnavalTag(
                            label: '05—10 FEV 2027',
                            icon: Icons.calendar_month_rounded,
                            color: CarnavalColors.gold,
                            filled: true,
                          ),
                          CarnavalTag(
                            label: 'CENTRO HISTÓRICO',
                            icon: Icons.location_on_rounded,
                            color: CarnavalColors.pink,
                            filled: true,
                          ),
                          CarnavalTag(
                            label: 'PROGRAMAÇÃO CULTURAL',
                            icon: Icons.auto_awesome_rounded,
                            color: CarnavalColors.teal,
                            filled: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const _CarnavalCountdown(),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          CarnavalGradientButton(
                            label: 'Ver programação',
                            icon: Icons.view_agenda_rounded,
                            onPressed: onSchedule,
                          ),
                          Material(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              onTap: onMap,
                              borderRadius: BorderRadius.circular(999),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 11,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.map_outlined,
                                      color: Colors.white,
                                      size: 17,
                                    ),
                                    SizedBox(width: 7),
                                    Text(
                                      'Onde acontece',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Imagem: $carnavalHeroCredit',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.42),
                          fontSize: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarnavalCountdown extends StatefulWidget {
  const _CarnavalCountdown();

  @override
  State<_CarnavalCountdown> createState() => _CarnavalCountdownState();
}

class _CarnavalCountdownState extends State<_CarnavalCountdown> {
  late final Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (CarnavalConfig.isLiveAt(_now)) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: CarnavalColors.lime.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: CarnavalColors.lime.withValues(alpha: 0.32),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.celebration_rounded,
              color: CarnavalColors.lime,
              size: 17,
            ),
            const SizedBox(width: 8),
            const Text(
              'É agora! O Folia está na rua.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }
    if (CarnavalConfig.hasEndedAt(_now)) {
      return Text(
        'A edição 2027 já faz parte da memória de Barreiras.',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.7),
          fontSize: 12,
        ),
      );
    }
    final remaining = CarnavalConfig.start.difference(_now);
    final days = remaining.inDays;
    final hours = remaining.inHours.remainder(24);
    final minutes = remaining.inMinutes.remainder(60);
    final seconds = remaining.inSeconds.remainder(60);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONTAGEM PARA A ABERTURA',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.46),
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            _CountdownUnit(value: days, label: 'dias', wide: true),
            const _CountdownSeparator(),
            _CountdownUnit(value: hours, label: 'horas'),
            const _CountdownSeparator(),
            _CountdownUnit(value: minutes, label: 'min'),
            const _CountdownSeparator(),
            _CountdownUnit(value: seconds, label: 'seg'),
          ],
        ),
      ],
    );
  }
}

class _CountdownUnit extends StatelessWidget {
  const _CountdownUnit({
    required this.value,
    required this.label,
    this.wide = false,
  });

  final int value;
  final String label;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: wide ? 52 : 42,
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.25),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              value.toString().padLeft(2, '0'),
              key: ValueKey('$label-$value'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.46),
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _CountdownSeparator extends StatelessWidget {
  const _CountdownSeparator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        ':',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.35),
          fontSize: 17,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );
  }
}

class _QuickNav extends StatelessWidget {
  const _QuickNav({
    required this.onSchedule,
    required this.onCoverage,
    required this.onBlocks,
    required this.onGallery,
    required this.onPolos,
  });

  final VoidCallback onSchedule;
  final VoidCallback onCoverage;
  final VoidCallback onBlocks;
  final VoidCallback onGallery;
  final VoidCallback onPolos;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            _QuickChip(
              icon: Icons.view_agenda_rounded,
              label: 'Programação',
              color: CarnavalColors.gold,
              onTap: onSchedule,
            ),
            const SizedBox(width: 8),
            _QuickChip(
              icon: Icons.qr_code_2_rounded,
              label: 'Cobertura',
              color: CarnavalColors.lime,
              onTap: onCoverage,
            ),
            const SizedBox(width: 8),
            _QuickChip(
              icon: Icons.groups_rounded,
              label: 'Blocos',
              color: CarnavalColors.pink,
              onTap: onBlocks,
            ),
            const SizedBox(width: 8),
            _QuickChip(
              icon: Icons.photo_camera_back_rounded,
              label: 'Acervo',
              color: CarnavalColors.orange,
              onTap: onGallery,
            ),
            const SizedBox(width: 8),
            _QuickChip(
              icon: Icons.map_rounded,
              label: 'Polos',
              color: CarnavalColors.teal,
              onTap: onPolos,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 15),
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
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

class _ProgramNote extends StatelessWidget {
  const _ProgramNote({required this.onOpenSource});

  final ValueChanged<String> onOpenSource;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onOpenSource(carnavalOfficialSourceUrl),
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: CarnavalColors.gold.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: CarnavalColors.gold.withValues(alpha: 0.22),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: CarnavalColors.gold,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Programação preliminar. A Prefeitura confirmou o Circuito Zé de Hermes e os dias 5 a 9 de fevereiro; horários e shows podem mudar. O dia 10 aparece como despedida cultural a confirmar.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.68),
                      fontSize: 11,
                      height: 1.48,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.open_in_new_rounded,
                  color: Colors.white.withValues(alpha: 0.35),
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScheduleSection extends StatelessWidget {
  const _ScheduleSection({
    required this.selectedDay,
    required this.onDaySelected,
  });

  final int selectedDay;
  final ValueChanged<int> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final day = carnavalDays[selectedDay];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CarnavalSectionHeader(
          eyebrow: 'Programação',
          title: 'Seis dias de folia',
          subtitle: 'Escolha o dia e monte seu roteiro pelo Centro Histórico.',
        ),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: carnavalDays.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return _DayPill(
                day: carnavalDays[index],
                selected: index == selectedDay,
                onTap: () => onDaySelected(index),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.04, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Column(
              key: ValueKey(day.day),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${day.weekday}, ${day.shortDate} de fevereiro',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (day.aConfirmar)
                      const CarnavalTag(
                        label: 'A confirmar',
                        color: CarnavalColors.pink,
                        icon: Icons.schedule_rounded,
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  day.title,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.56),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 14),
                for (var index = 0; index < day.events.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AnimatedCardEntry(
                      index: index,
                      child: CarnavalEventCard(event: day.events[index]),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  'Horários e atrações previstos. Consulte a programação oficial antes de sair de casa.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.36),
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final CarnavalDay day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 230),
        curve: Curves.easeOutCubic,
        width: 58,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? CarnavalColors.carnival : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected
                ? Colors.white.withValues(alpha: 0.25)
                : Colors.white.withValues(alpha: 0.1),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: CarnavalColors.magenta.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              day.weekday,
              style: TextStyle(
                color: selected
                    ? Colors.white.withValues(alpha: 0.78)
                    : Colors.white.withValues(alpha: 0.42),
                fontSize: 8,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              day.shortDate,
              style: TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'FEV',
              style: TextStyle(
                color: selected
                    ? Colors.white.withValues(alpha: 0.78)
                    : Colors.white.withValues(alpha: 0.4),
                fontSize: 7,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlocksSection extends StatelessWidget {
  const _BlocksSection({required this.onOpenSource});

  final ValueChanged<String> onOpenSource;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CarnavalSectionHeader(
          eyebrow: 'Blocos & artistas',
          title: 'A folia é feita por muitas mãos',
          subtitle:
              'Blocos tradicionais e culturais anunciados no encontro oficial. O line-up de shows será divulgado pela Prefeitura.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CarnavalGlassCard(
            gradient: LinearGradient(
              colors: [
                CarnavalColors.magenta.withValues(alpha: 0.2),
                CarnavalColors.orange.withValues(alpha: 0.08),
                Colors.white.withValues(alpha: 0.03),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderColor: CarnavalColors.pink.withValues(alpha: 0.24),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: CarnavalColors.carnival,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: CarnavalColors.magenta.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Line-up em construção',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'A grade oficial de shows ainda não foi divulgada. Este espaço será atualizado com as atrações confirmadas.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 11,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const CarnavalTag(
                  label: 'A confirmar',
                  color: CarnavalColors.gold,
                  icon: Icons.schedule_rounded,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var index = 0; index < carnavalBlocks.length; index++)
                _BlockChip(
                  block: carnavalBlocks[index],
                  index: index,
                  onTap: () => _showBlockSheet(
                    context,
                    carnavalBlocks[index],
                    onOpenSource,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              const Icon(
                Icons.music_note_rounded,
                color: CarnavalColors.pink,
                size: 15,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Shows de axé, samba, pagode e percussão serão anunciados pela organização.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.42),
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showBlockSheet(
    BuildContext context,
    CarnavalBlock block,
    ValueChanged<String> onOpenSource,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            gradient: CarnavalColors.nightGlow,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.paddingOf(context).bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Text(
                block.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                block.note,
                style: const TextStyle(
                  color: CarnavalColors.gold,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Bloco anunciado no encontro do Barreiras Folia 2027 com a Prefeitura de Barreiras. A ordem dos desfiles e os horários serão divulgados na programação oficial.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.66),
                  fontSize: 12,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 18),
              CarnavalGradientButton(
                label: 'Ver anúncio oficial',
                icon: Icons.open_in_new_rounded,
                expand: true,
                onPressed: () => onOpenSource(carnavalOfficialSourceUrl),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BlockChip extends StatelessWidget {
  const _BlockChip({
    required this.block,
    required this.index,
    required this.onTap,
  });

  final CarnavalBlock block;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = [
      CarnavalColors.magenta,
      CarnavalColors.orange,
      CarnavalColors.teal,
      CarnavalColors.gold,
      CarnavalColors.pink,
    ];
    final color = colors[index % colors.length];
    final initials = block.name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.35)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                block.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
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

class _GallerySection extends StatelessWidget {
  const _GallerySection({required this.onOpenSource});

  final ValueChanged<String> onOpenSource;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CarnavalSectionHeader(
          eyebrow: 'Acervo de fotos',
          title: 'Cores que contam histórias',
          subtitle:
              'O Carnaval de Barreiras e o encontro de blocos que prepara 2027.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CarnavalPhotoGallery(photos: carnavalPhotos),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Row(
            children: [
              Icon(
                Icons.photo_camera_outlined,
                color: Colors.white.withValues(alpha: 0.32),
                size: 13,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Fotos do acervo e do encontro oficial. Toque para ampliar e ver os créditos.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.36),
                    fontSize: 9,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => onOpenSource(carnavalOfficialSourceUrl),
                child: const Text('Fonte', style: TextStyle(fontSize: 10)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PolosSection extends StatelessWidget {
  const _PolosSection({required this.onOpenMap});

  final ValueChanged<String> onOpenMap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CarnavalSectionHeader(
          eyebrow: 'Polos & localização',
          title: 'O Folia acontece no Centro Histórico',
          subtitle:
              'Toque em um polo para abrir a localização e planejar seu caminho.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 3
                  : constraints.maxWidth >= 600
                  ? 2
                  : 1;
              final width =
                  (constraints.maxWidth - 10 * (columns - 1)) / columns;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final polo in carnavalPolos)
                    _PoloCard(
                      polo: polo,
                      width: width,
                      onTap: () => onOpenMap(polo.mapUrl),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PoloCard extends StatelessWidget {
  const _PoloCard({
    required this.polo,
    required this.width,
    required this.onTap,
  });

  final CarnavalPolo polo;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 252,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SmartImage(url: polo.imageUrl),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.18),
                          Colors.black.withValues(alpha: 0.5),
                          Colors.black.withValues(alpha: 0.9),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CarnavalTag(
                              label: polo.kicker,
                              color: CarnavalColors.gold,
                              filled: true,
                              icon: Icons.place_rounded,
                            ),
                            const Spacer(),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.13),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.north_east_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          polo.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            height: 1.05,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          polo.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.68),
                            fontSize: 10,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                polo.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 9,
                                ),
                              ),
                            ),
                            Text(
                              'Abrir mapa',
                              style: TextStyle(
                                color: CarnavalColors.gold.withValues(
                                  alpha: 0.9,
                                ),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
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

class _TributeSection extends StatelessWidget {
  const _TributeSection({required this.onOpenSource});

  final ValueChanged<String> onOpenSource;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 0),
      child: CarnavalGlassCard(
        gradient: LinearGradient(
          colors: [
            CarnavalColors.gold.withValues(alpha: 0.14),
            CarnavalColors.plum.withValues(alpha: 0.5),
            Colors.white.withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderColor: CarnavalColors.gold.withValues(alpha: 0.24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: CarnavalColors.gold.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: CarnavalColors.gold.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.local_florist_rounded,
                    color: CarnavalColors.gold,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 11),
                const Text(
                  'MEMÓRIA DO FOLIA',
                  style: TextStyle(
                    color: CarnavalColors.gold,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              carnavalTributeName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              carnavalTributeText,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.66),
                fontSize: 12,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () => onOpenSource(carnavalTributeSourceUrl),
              icon: const Icon(Icons.open_in_new_rounded, size: 13),
              label: const Text(
                'Ler a nota da Prefeitura',
                style: TextStyle(fontSize: 10),
              ),
              style: TextButton.styleFrom(
                foregroundColor: CarnavalColors.gold,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BeforeYouGo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const tips = [
      _Tip(
        Icons.water_drop_outlined,
        'Hidrate-se',
        'Leve água e use protetor solar.',
      ),
      _Tip(
        Icons.directions_walk_rounded,
        'Combine o ponto',
        'Escolha um lugar de encontro com seu grupo.',
      ),
      _Tip(
        Icons.favorite_outline_rounded,
        'Respeite o próximo',
        'Cuide das pessoas e do espaço público.',
      ),
      _Tip(
        Icons.phone_in_talk_outlined,
        'Emergência',
        'Acione as equipes de segurança do evento.',
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CarnavalSectionHeader(
          eyebrow: 'Antes de ir',
          title: 'Curta com cuidado',
          subtitle: 'Dicas para aproveitar o Folia com segurança e respeito.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 700 ? 4 : 2;
              final width =
                  (constraints.maxWidth - 10 * (columns - 1)) / columns;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final tip in tips)
                    SizedBox(
                      width: width,
                      child: CarnavalGlassCard(
                        padding: const EdgeInsets.all(13),
                        radius: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              tip.icon,
                              color: CarnavalColors.pink,
                              size: 20,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              tip.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tip.body,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 9,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Tip {
  const _Tip(this.icon, this.title, this.body);

  final IconData icon;
  final String title;
  final String body;
}

class _CarnavalFooter extends StatelessWidget {
  const _CarnavalFooter({required this.onOpenSource});

  final ValueChanged<String> onOpenSource;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 0),
      child: CarnavalGlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'FONTES & TRANSPARÊNCIA',
              style: TextStyle(
                color: CarnavalColors.gold,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              'Conteúdo editorial do Barreiras Cultura com base no anúncio oficial da Prefeitura de Barreiras. A grade completa de shows ainda será divulgada.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.58),
                fontSize: 10,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Atualizado em $carnavalLastUpdated • $carnavalOfficialLabel',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.38),
                fontSize: 9,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () => onOpenSource(carnavalOfficialSourceUrl),
                  icon: const Icon(Icons.open_in_new_rounded, size: 13),
                  label: const Text(
                    'Anúncio oficial',
                    style: TextStyle(fontSize: 10),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: CarnavalColors.gold,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => onOpenSource(carnavalTributeSourceUrl),
                  icon: const Icon(Icons.local_florist_outlined, size: 13),
                  label: const Text(
                    'Nota sobre Bené Setenta',
                    style: TextStyle(fontSize: 10),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: CarnavalColors.pink,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Imagens: Turismo Bahia / Ronaldo Carvalho (CC BY-SA 2.0), Wesley Melo (CC BY-SA 4.0) e Dircom/PMB.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.28),
                fontSize: 8,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarnavalBackground extends StatelessWidget {
  const _CarnavalBackground({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = animation.value;
          return Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(gradient: CarnavalColors.nightGlow),
              ),
              Positioned(
                top: -120 + (t * 18),
                right: -100,
                child: _Glow(color: CarnavalColors.magenta, size: 380),
              ),
              Positioned(
                top: 360 - (t * 22),
                left: -140,
                child: _Glow(color: CarnavalColors.orange, size: 320),
              ),
              Positioned(
                bottom: 260 + (t * 16),
                right: -100,
                child: _Glow(color: CarnavalColors.teal, size: 300),
              ),
              CustomPaint(painter: _BackdropDots(phase: t)),
            ],
          );
        },
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.04),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

class _BackdropDots extends CustomPainter {
  _BackdropDots({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final random = math.Random(7);
    for (var i = 0; i < 32; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final twinkle = (math.sin((phase * math.pi * 2) + i) + 1) / 2;
      paint.color = [
        CarnavalColors.gold,
        CarnavalColors.pink,
        CarnavalColors.teal,
      ][i % 3].withValues(alpha: 0.05 + twinkle * 0.1);
      canvas.drawCircle(Offset(x, y), 0.7 + twinkle * 1.4, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropDots oldDelegate) =>
      oldDelegate.phase != phase;
}

class _HeroParticles extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final random = math.Random(19);
    for (var i = 0; i < 26; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.8;
      final color = [
        CarnavalColors.gold,
        CarnavalColors.pink,
        CarnavalColors.teal,
      ][i % 3];
      paint.color = color.withValues(alpha: 0.2);
      canvas.drawCircle(Offset(x, y), 0.8 + random.nextDouble() * 1.8, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
