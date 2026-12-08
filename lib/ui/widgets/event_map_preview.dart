import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../models/cultural_event.dart';

class EventMapPreview extends StatelessWidget {
  const EventMapPreview({super.key, required this.event, this.height = 190});

  final CulturalEvent event;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hasLocation = event.hasLocation;
    final point = hasLocation
        ? LatLng(event.latitude!, event.longitude!)
        : const LatLng(
            AppConfig.barreirasLatitude,
            AppConfig.barreirasLongitude,
          );
    final address = [
      if (event.location != null) event.location!,
      if (event.neighborhood != null) event.neighborhood!,
    ].join(' - ');
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: height,
            child: Stack(
              children: [
                FlutterMap(
                  key: ValueKey(event.id),
                  options: MapOptions(
                    initialCenter: point,
                    initialZoom: 15.4,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'br.com.barreirascultura.barreiras_cultura',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: point,
                          width: 52,
                          height: 52,
                          child: const _EventPin(),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      '© OpenStreetMap',
                      style: TextStyle(color: Colors.white70, fontSize: 8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            child: Row(
              children: [
                const Icon(
                  Icons.place_outlined,
                  size: 17,
                  color: AppColors.brandGreenLight,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hasLocation
                        ? (address.isEmpty ? 'Barreiras, Bahia' : address)
                        : 'Localizacao do evento nao informada',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.secondaryText,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: hasLocation
                      ? () => context.push('/evento/${event.id}/rota')
                      : null,
                  icon: const Icon(Icons.directions_rounded, size: 17),
                  label: const Text('Ir ate la'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brandBlueDeep,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    visualDensity: VisualDensity.compact,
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

class _EventPin extends StatelessWidget {
  const _EventPin();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.brandRed,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.event_rounded, color: Colors.white, size: 20),
        ),
        Positioned(
          top: 38,
          child: CustomPaint(
            size: const Size(12, 10),
            painter: _PinTailPainter(),
          ),
        ),
      ],
    );
  }
}

class _PinTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.brandRed;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
