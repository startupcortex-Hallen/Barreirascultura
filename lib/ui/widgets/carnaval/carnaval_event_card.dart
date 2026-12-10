import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/carnaval_colors.dart';
import '../../../models/carnaval.dart';
import '../smart_image.dart';
import 'carnaval_ui.dart';

class CarnavalEventCard extends StatelessWidget {
  const CarnavalEventCard({super.key, required this.event});

  final CarnavalEvent event;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(event.kind);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showCarnavalEventSheet(context, event),
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: event.highlight ? 0.1 : 0.065),
                Colors.white.withValues(alpha: 0.028),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: event.highlight
                  ? style.color.withValues(alpha: 0.32)
                  : Colors.white.withValues(alpha: 0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
              if (event.highlight)
                BoxShadow(
                  color: style.color.withValues(alpha: 0.1),
                  blurRadius: 26,
                  offset: const Offset(0, 8),
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 4,
                  height: 48,
                  margin: const EdgeInsets.only(top: 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        style.color,
                        style.color.withValues(alpha: 0.18),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: style.color.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: style.color.withValues(alpha: 0.24),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    style.icon,
                                    size: 12,
                                    color: style.color,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    event.time,
                                    style: TextStyle(
                                      color: style.color,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            CarnavalTag(
                              label: style.label,
                              filled: true,
                              color: style.color,
                            ),
                            if (event.highlight)
                              const CarnavalTag(
                                label: 'Destaque',
                                icon: Icons.auto_awesome_rounded,
                              ),
                            if (event.aConfirmar)
                              const CarnavalTag(
                                label: 'A confirmar',
                                icon: Icons.schedule_rounded,
                                color: CarnavalColors.pink,
                              ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            height: 1.12,
                            letterSpacing: -0.25,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          event.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 11,
                            height: 1.42,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 5,
                          children: [
                            _Meta(
                              icon: Icons.location_on_outlined,
                              text: event.location,
                            ),
                            _Meta(
                              icon: Icons.music_note_rounded,
                              text: event.attractions,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (event.hasImage)
                  SizedBox(
                    width: 82,
                    height: 118,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 10, 10, 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            SmartImage(
                              url: event.imageAsset ?? event.imageUrl,
                              fallbackIcon: style.icon,
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.35),
                                  ],
                                ),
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
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: CarnavalColors.pink),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 190),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.64),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> showCarnavalEventSheet(BuildContext context, CarnavalEvent event) {
  final style = _styleFor(event.kind);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          decoration: const BoxDecoration(
            gradient: CarnavalColors.nightGlow,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              10,
              20,
              MediaQuery.paddingOf(context).bottom + 24,
            ),
            child: Column(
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
                if (event.hasImage)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: SmartImage(
                        url: event.imageAsset ?? event.imageUrl,
                        fallbackIcon: style.icon,
                      ),
                    ),
                  ),
                if (event.hasImage) const SizedBox(height: 16),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: [
                    CarnavalTag(
                      label: '${event.time} • ${style.label}',
                      filled: true,
                      color: style.color,
                      icon: style.icon,
                    ),
                    if (event.aConfirmar)
                      const CarnavalTag(
                        label: 'Programação a confirmar',
                        color: CarnavalColors.pink,
                        icon: Icons.schedule_rounded,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  event.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    height: 1.08,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  event.description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 13,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 18),
                _SheetInfoRow(
                  icon: Icons.location_on_rounded,
                  label: 'Local',
                  value: event.location,
                ),
                const SizedBox(height: 12),
                _SheetInfoRow(
                  icon: Icons.music_note_rounded,
                  label: 'Atrações',
                  value: event.attractions,
                ),
                if (event.imageCredit != null) ...[
                  const SizedBox(height: 12),
                  _SheetInfoRow(
                    icon: Icons.photo_camera_outlined,
                    label: 'Imagem',
                    value: event.imageCredit!,
                  ),
                ],
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: CarnavalGradientButton(
                        label: 'Abrir no mapa',
                        icon: Icons.map_outlined,
                        expand: true,
                        onPressed: () => _openMap(event.location),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: () async {
                          await Clipboard.setData(
                            ClipboardData(
                              text:
                                  '${event.title} • ${event.time} • ${event.location} • Barreiras Folia 2027',
                            ),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Informações copiadas.'),
                              ),
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(
                            Icons.ios_share_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Programação preliminar do Barreiras Folia 2027. Horários e atrações podem ser alterados pela organização.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 10,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<void> _openMap(String location) async {
  final uri = Uri.parse(
    'https://www.openstreetmap.org/search?query=${Uri.encodeComponent('$location, Barreiras - BA')}',
  );
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

class _SheetInfoRow extends StatelessWidget {
  const _SheetInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: CarnavalColors.magenta.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: CarnavalColors.pink),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.42),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EventStyle {
  const _EventStyle({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

_EventStyle _styleFor(CarnavalEventKind kind) {
  switch (kind) {
    case CarnavalEventKind.abertura:
      return const _EventStyle(
        label: 'Abertura',
        icon: Icons.celebration_rounded,
        color: CarnavalColors.gold,
      );
    case CarnavalEventKind.cortejo:
      return const _EventStyle(
        label: 'Cortejo',
        icon: Icons.groups_rounded,
        color: CarnavalColors.pink,
      );
    case CarnavalEventKind.palco:
      return const _EventStyle(
        label: 'Palco',
        icon: Icons.music_note_rounded,
        color: CarnavalColors.teal,
      );
    case CarnavalEventKind.bloco:
      return const _EventStyle(
        label: 'Bloco',
        icon: Icons.flag_rounded,
        color: CarnavalColors.orange,
      );
    case CarnavalEventKind.cultural:
      return const _EventStyle(
        label: 'Cultural',
        icon: Icons.auto_awesome_rounded,
        color: CarnavalColors.lime,
      );
    case CarnavalEventKind.inclusao:
      return const _EventStyle(
        label: 'Inclusão',
        icon: Icons.accessibility_new_rounded,
        color: Color(0xFF7ED6FF),
      );
    case CarnavalEventKind.encerramento:
      return const _EventStyle(
        label: 'Despedida',
        icon: Icons.nightlight_round,
        color: CarnavalColors.magenta,
      );
  }
}
