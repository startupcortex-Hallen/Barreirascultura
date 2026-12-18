import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/helpers/photo_download.dart';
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
    final day = _selectedDay;
    final dayPhotos = carnavalCoverageForDay(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CarnavalSectionHeader(
          eyebrow: 'Cobertura do Folia',
          title: 'Fotos na horizontal, por dia',
          subtitle:
              'Milhares de registros da folia organizados por dia. Baixe a sua foto ou abra o QR code para chegar ao destino do evento.',
        ),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              _CoverageDayChip(
                label: 'Todos',
                count: carnavalCoveragePhotos.length,
                selected: day == null,
                onTap: () => setState(() => _selectedDay = null),
              ),
              for (final dayNumber in _days) ...[
                const SizedBox(width: 8),
                _CoverageDayChip(
                  label:
                      '${carnavalDayByNumber(dayNumber)?.weekday ?? ''} ${dayNumber.toString().padLeft(2, '0')}',
                  count: carnavalCoveragePhotos
                      .where((photo) => photo.day == dayNumber)
                      .length,
                  selected: day == dayNumber,
                  onTap: () => setState(() => _selectedDay = dayNumber),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          child: day == null
              ? Column(
                  key: const ValueKey('todos'),
                  children: [
                    for (final dayNumber in _days)
                      _DayGroup(
                        dayNumber: dayNumber,
                        photos: carnavalCoverageForDay(dayNumber),
                      ),
                  ],
                )
              : _DayGrid(key: ValueKey(day), dayNumber: day, photos: dayPhotos),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.qr_code_2_rounded,
                color: CarnavalColors.gold,
                size: 14,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Fotos em alta resolução com download e QR code para abrir o registro e o destino do evento.',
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
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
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
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '$count',
                style: TextStyle(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.85)
                      : CarnavalColors.gold.withValues(alpha: 0.85),
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayGroup extends StatelessWidget {
  const _DayGroup({required this.dayNumber, required this.photos});

  final int dayNumber;
  final List<CarnavalCoveragePhoto> photos;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DayHeader(dayNumber: dayNumber, count: photos.length),
        SizedBox(
          height: 136,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: photos.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) => SizedBox(
              width: 206,
              child: _LandscapePhotoCard(photo: photos[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _DayGrid extends StatelessWidget {
  const _DayGrid({super.key, required this.dayNumber, required this.photos});

  final int dayNumber;
  final List<CarnavalCoveragePhoto> photos;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Text(
          'Nenhuma foto publicada neste dia ainda.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 11,
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DayHeader(dayNumber: dayNumber, count: photos.length),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 860 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: photos.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (context, index) =>
                    _LandscapePhotoCard(photo: photos[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.dayNumber, required this.count});

  final int dayNumber;
  final int count;

  @override
  Widget build(BuildContext context) {
    final day = carnavalDayByNumber(dayNumber);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: CarnavalColors.carnival,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              dayNumber.toString().padLeft(2, '0'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${day?.weekday ?? ''}, ${dayNumber.toString().padLeft(2, '0')} de fevereiro',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  day?.title ?? 'Carnaval Cultural de Barreiras',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Text(
              '$count foto${count == 1 ? '' : 's'}',
              style: const TextStyle(
                color: CarnavalColors.gold,
                fontSize: 8.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LandscapePhotoCard extends StatelessWidget {
  const _LandscapePhotoCard({required this.photo});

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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/carnaval/foto/${photo.id}'),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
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
                  child: CarnavalBrandStamp(height: 10),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: CarnavalColors.ink.withValues(alpha: 0.65),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _download(context),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.download_rounded,
                          color: Colors.white,
                          size: 15,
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
                        photo.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          height: 1.12,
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
                          Expanded(
                            child: Text(
                              'Ver foto e QR',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white.withValues(alpha: 0.7),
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
    );
  }
}
