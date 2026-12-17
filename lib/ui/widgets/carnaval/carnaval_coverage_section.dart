import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/carnaval_colors.dart';
import '../../../data/carnaval_content.dart';
import '../../../models/carnaval.dart';
import '../smart_image.dart';
import 'carnaval_ui.dart';

class CarnavalCoverageSection extends StatefulWidget {
  const CarnavalCoverageSection({super.key});

  @override
  State<CarnavalCoverageSection> createState() =>
      _CarnavalCoverageSectionState();
}

class _CarnavalCoverageSectionState extends State<CarnavalCoverageSection> {
  int? _selectedDay;

  List<int> get _days {
    final days =
        carnavalCoveragePhotos.map((photo) => photo.day).toSet().toList()
          ..sort();
    return days;
  }

  @override
  Widget build(BuildContext context) {
    final photos = carnavalCoverageForDay(_selectedDay);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CarnavalSectionHeader(
          eyebrow: 'Cobertura do Folia',
          title: 'Sua foto na rua, por data',
          subtitle:
              'Registros feitos durante a folia com a marca Barreiras Cultura. Toque em uma foto para abrir o QR code e o destino do evento.',
        ),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              _CoverageDayChip(
                label: 'Todos',
                selected: _selectedDay == null,
                onTap: () => setState(() => _selectedDay = null),
              ),
              for (final day in _days) ...[
                const SizedBox(width: 8),
                _CoverageDayChip(
                  label:
                      '${carnavalDayByNumber(day)?.weekday ?? ''} ${day.toString().padLeft(2, '0')}',
                  selected: _selectedDay == day,
                  onTap: () => setState(() => _selectedDay = day),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 860 ? 3 : 2;
              const gap = 10.0;
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                child: Wrap(
                  key: ValueKey(_selectedDay),
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final photo in photos)
                      SizedBox(
                        width: width,
                        child: _CoveragePhotoCard(photo: photo),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Row(
            children: [
              const Icon(
                Icons.qr_code_2_rounded,
                color: CarnavalColors.gold,
                size: 14,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Cada foto tem um QR code com o registro e o caminho até o evento.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 9,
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
}

class _CoverageDayChip extends StatelessWidget {
  const _CoverageDayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            gradient: selected ? CarnavalColors.carnival : null,
            color: selected ? null : Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? Colors.white.withValues(alpha: 0.25)
                  : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.62),
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

class _CoveragePhotoCard extends StatelessWidget {
  const _CoveragePhotoCard({required this.photo});

  final CarnavalCoveragePhoto photo;

  @override
  Widget build(BuildContext context) {
    final day = carnavalDayByNumber(photo.day);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/carnaval/foto/${photo.id}'),
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          height: 218,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 20,
                offset: const Offset(0, 10),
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
                      stops: [0, 0.4, 1],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: CarnavalBrandStamp(height: 12),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: CarnavalColors.ink.withValues(alpha: 0.62),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Text(
                      '${day?.weekday ?? ''} ${photo.day.toString().padLeft(2, '0')} FEV',
                      style: const TextStyle(
                        color: CarnavalColors.gold,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 11,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        photo.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          height: 1.12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.qr_code_2_rounded,
                            color: CarnavalColors.gold,
                            size: 13,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Ver foto e QR',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white.withValues(alpha: 0.7),
                            size: 13,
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
    );
  }
}
