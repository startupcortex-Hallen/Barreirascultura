import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_config.dart';
import '../../../core/routing/route_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/cultural_event.dart';
import '../../../providers/catalog_provider.dart';
import '../../widgets/app_states.dart';

class EventRouteScreen extends StatefulWidget {
  const EventRouteScreen({super.key, required this.eventId});

  final String eventId;

  @override
  State<EventRouteScreen> createState() => _EventRouteScreenState();
}

class _EventRouteScreenState extends State<EventRouteScreen> {
  final _mapController = MapController();
  CulturalEvent? _event;
  LatLng? _userPosition;
  RoutePlan? _route;
  StreamSubscription<Position>? _positionSub;
  bool _loadingEvent = true;
  bool _locating = false;
  bool _routing = false;
  bool _started = false;
  bool _approximate = false;
  bool _mapReady = false;
  String? _error;
  DateTime? _lastReroute;
  LatLng? _lastRouteFrom;

  LatLng get _eventPoint => LatLng(
    _event?.latitude ?? AppConfig.barreirasLatitude,
    _event?.longitude ?? AppConfig.barreirasLongitude,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final catalog = context.read<CatalogProvider>();
    if (!catalog.loaded) {
      await catalog.loadIfNeeded();
    }
    if (!mounted) return;
    final event = catalog.eventById(widget.eventId);
    setState(() {
      _event = event;
      _loadingEvent = false;
      if (event == null) {
        _error = 'Evento nao encontrado.';
      } else if (!event.hasLocation) {
        _error = 'Este evento ainda nao tem localizacao cadastrada.';
      }
    });
    if (event != null && event.hasLocation) {
      await _locateAndRoute();
    }
  }

  Future<void> _locateAndRoute() async {
    if (_event == null || !_event!.hasLocation) return;
    setState(() {
      _locating = true;
      _error = null;
    });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _error =
              'Ative a localizacao do aparelho para calcular a rota ate o evento.';
        });
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _error =
              'Permissao de localizacao negada. Autorize para tracar a rota.';
        });
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final user = LatLng(position.latitude, position.longitude);
      if (!mounted) return;
      setState(() => _userPosition = user);
      await _loadRoute(user);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error =
            'Nao foi possivel obter sua localizacao agora. Tente novamente.';
      });
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _loadRoute(LatLng from, {bool fit = true}) async {
    final event = _event;
    if (event == null) return;
    setState(() {
      _routing = true;
      _error = null;
    });
    _lastRouteFrom = from;
    final route = await RouteService.fetchDrivingRoute(
      from: from,
      to: _eventPoint,
    );
    if (!mounted) return;
    if (route == null) {
      final distance = const Distance().as(LengthUnit.Meter, from, _eventPoint);
      setState(() {
        _route = RoutePlan(
          points: [from, _eventPoint],
          distanceMeters: distance,
          durationSeconds: distance / 8.3,
          instructions: [
            RouteInstruction(
              text:
                  'Siga em direcao ao evento. A rota detalhada nao esta disponivel agora.',
              distanceMeters: distance,
              durationSeconds: distance / 8.3,
            ),
          ],
        );
        _approximate = true;
        _routing = false;
      });
    } else {
      setState(() {
        _route = route;
        _approximate = false;
        _routing = false;
      });
    }
    if (fit) _fitRoute();
  }

  void _fitRoute() {
    if (!_mapReady || _route == null) return;
    final points = <LatLng>[?_userPosition, _eventPoint, ..._route!.points];
    try {
      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.fromLTRB(48, 110, 48, 330),
          maxZoom: 17,
        ),
      );
    } catch (_) {}
  }

  Future<void> _startNavigation() async {
    if (_route == null) return;
    setState(() => _started = true);
    _positionSub?.cancel();
    if (!await Geolocator.isLocationServiceEnabled()) return;
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        _error = 'Autorize a localizacao para acompanhar a rota em tempo real.';
        _started = false;
      });
      return;
    }
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 8,
      ),
    ).listen(_onPosition);
  }

  void _onPosition(Position position) {
    if (!mounted) return;
    final user = LatLng(position.latitude, position.longitude);
    final old = _userPosition;
    setState(() => _userPosition = user);
    if (_started) {
      if (_mapReady) {
        _mapController.move(user, math.max(16.5, _mapController.camera.zoom));
      }
      final route = _route;
      final last = _lastRouteFrom;
      if (route != null && last != null) {
        final distanceFromLast = Geolocator.distanceBetween(
          last.latitude,
          last.longitude,
          user.latitude,
          user.longitude,
        );
        final now = DateTime.now();
        final cooldown =
            _lastReroute == null ||
            now.difference(_lastReroute!) > const Duration(seconds: 20);
        if (distanceFromLast > 140 && cooldown) {
          _lastReroute = now;
          unawaited(_loadRoute(user, fit: false));
        }
      }
      if (old == null) _fitRoute();
    }
  }

  RouteInstruction? get _nextInstruction {
    final route = _route;
    if (route == null || route.instructions.isEmpty) return null;
    final user = _userPosition;
    if (user == null) return route.instructions.first;
    var bestIndex = 0;
    var bestDistance = double.infinity;
    for (var i = 0; i < route.instructions.length; i++) {
      final location = route.instructions[i].location;
      if (location == null) continue;
      final distance = Geolocator.distanceBetween(
        user.latitude,
        user.longitude,
        location.latitude,
        location.longitude,
      );
      if (distance < bestDistance) {
        bestDistance = distance;
        bestIndex = i;
      }
    }
    return route.instructions[bestIndex];
  }

  Future<void> _openGoogleMaps() async {
    final event = _event;
    if (event == null || !event.hasLocation) return;
    final origin = _userPosition == null
        ? ''
        : '&origin=${_userPosition!.latitude},${_userPosition!.longitude}';
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1$origin'
      '&destination=${event.latitude},${event.longitude}&travelmode=driving',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _showSteps() async {
    final route = _route;
    if (route == null) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (context, controller) => ListView.separated(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          itemCount: route.instructions.length,
          separatorBuilder: (_, _) => const Divider(height: 18),
          itemBuilder: (context, index) {
            final step = route.instructions[index];
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.brandBlueDeep.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _iconFor(step),
                    size: 18,
                    color: AppColors.brandBlueDeep,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.text,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_distanceLabel(step.distanceMeters)} • '
                        '${_durationLabel(step.durationSeconds)}',
                        style: Theme.of(
                          context,
                        ).textTheme.labelSmall?.copyWith(color: AppColors.hint),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  IconData _iconFor(RouteInstruction step) {
    switch (step.maneuverType) {
      case 'arrive':
        return Icons.flag_rounded;
      case 'depart':
        return Icons.navigation_rounded;
      case 'roundabout':
      case 'rotary':
        return Icons.roundabout_left_rounded;
      case 'uturn':
        return Icons.u_turn_left_rounded;
      default:
        final text = step.text.toLowerCase();
        if (text.contains('esquerda')) return Icons.turn_left_rounded;
        if (text.contains('direita')) return Icons.turn_right_rounded;
        return Icons.straight_rounded;
    }
  }

  String _distanceLabel(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
    return '${meters.round()} m';
  }

  String _durationLabel(double seconds) {
    final minutes = (seconds / 60).ceil();
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final rest = minutes % 60;
      return rest == 0 ? '$hours h' : '$hours h $rest min';
    }
    return '${math.max(1, minutes)} min';
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingEvent) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final event = _event;
    if (event == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Rota do evento')),
        body: const AppEmptyState(
          icon: Icons.event_busy_outlined,
          title: 'Evento nao encontrado',
          message: 'Volte para a tela anterior e tente novamente.',
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _eventPoint,
              initialZoom: 15.2,
              onMapReady: () {
                _mapReady = true;
                _fitRoute();
              },
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                    'br.com.barreirascultura.barreiras_cultura',
              ),
              if (_route != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _route!.points,
                      strokeWidth: 9,
                      color: AppColors.brandBlueDeep.withValues(alpha: 0.22),
                    ),
                    Polyline(
                      points: _route!.points,
                      strokeWidth: 5,
                      color: AppColors.brandBlue,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _eventPoint,
                    width: 56,
                    height: 56,
                    child: const _RouteEventMarker(),
                  ),
                  if (_userPosition != null)
                    Marker(
                      point: _userPosition!,
                      width: 40,
                      height: 40,
                      child: const _UserMarker(),
                    ),
                ],
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  _RoundMapButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => context.pop(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Text(
                        'Rota para ${event.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _RoundMapButton(
                    icon: Icons.my_location_rounded,
                    onTap: () {
                      if (_userPosition != null && _mapReady) {
                        _mapController.move(_userPosition!, 16.5);
                      } else {
                        _locateAndRoute();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          if (_started && _nextInstruction != null)
            Positioned(
              left: 12,
              right: 12,
              top: MediaQuery.viewPaddingOf(context).top + 66,
              child: _NextInstructionCard(
                instruction: _nextInstruction!,
                icon: _iconFor(_nextInstruction!),
                isApproximate: _approximate,
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _RouteBottomCard(
              event: event,
              route: _route,
              locating: _locating,
              routing: _routing,
              started: _started,
              approximate: _approximate,
              error: _error,
              onRetry: _locateAndRoute,
              onStart: _started ? _stopNavigation : _startNavigation,
              onGoogleMaps: _openGoogleMaps,
              onSteps: _showSteps,
              onSettings: () => Geolocator.openAppSettings(),
              onLocationSettings: () => Geolocator.openLocationSettings(),
              distanceLabel: _route == null
                  ? ''
                  : _distanceLabel(_route!.distanceMeters),
              durationLabel: _route == null
                  ? ''
                  : _durationLabel(_route!.durationSeconds),
            ),
          ),
        ],
      ),
    );
  }

  void _stopNavigation() {
    _positionSub?.cancel();
    _positionSub = null;
    setState(() => _started = false);
  }
}

class _RoundMapButton extends StatelessWidget {
  const _RoundMapButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: AppColors.brandBlueDeep, size: 21),
        ),
      ),
    );
  }
}

class _NextInstructionCard extends StatelessWidget {
  const _NextInstructionCard({
    required this.instruction,
    required this.icon,
    required this.isApproximate,
  });

  final RouteInstruction instruction;
  final IconData icon;
  final bool isApproximate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.brandBlueDeep,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isApproximate ? 'Rota aproximada' : 'Proxima instrucao',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.brandGreenSoft,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  instruction.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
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

class _RouteBottomCard extends StatelessWidget {
  const _RouteBottomCard({
    required this.event,
    required this.route,
    required this.locating,
    required this.routing,
    required this.started,
    required this.approximate,
    required this.error,
    required this.onRetry,
    required this.onStart,
    required this.onGoogleMaps,
    required this.onSteps,
    required this.onSettings,
    required this.onLocationSettings,
    required this.distanceLabel,
    required this.durationLabel,
  });

  final CulturalEvent event;
  final RoutePlan? route;
  final bool locating;
  final bool routing;
  final bool started;
  final bool approximate;
  final String? error;
  final VoidCallback onRetry;
  final VoidCallback onStart;
  final VoidCallback onGoogleMaps;
  final VoidCallback onSteps;
  final VoidCallback onSettings;
  final VoidCallback onLocationSettings;
  final String distanceLabel;
  final String durationLabel;

  @override
  Widget build(BuildContext context) {
    final address = [
      if (event.location != null) event.location!,
      if (event.neighborhood != null) event.neighborhood!,
    ].join(' - ');
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        16 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.event_rounded,
                  color: AppColors.brandBlueDeep,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      address.isEmpty ? 'Barreiras, Bahia' : address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.labelSmall?.copyWith(color: AppColors.hint),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (locating || routing) ...[
            const SizedBox(height: 14),
            const LinearProgressIndicator(minHeight: 3),
            const SizedBox(height: 6),
            Text(
              locating
                  ? 'Obtendo sua localizacao...'
                  : 'Calculando a melhor rota...',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.secondaryText),
            ),
          ] else if (error != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                error!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.secondaryText,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.my_location_rounded, size: 17),
                    label: const Text('Tentar de novo'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onLocationSettings,
                    icon: const Icon(Icons.settings_outlined, size: 17),
                    label: const Text('Localizacao'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            TextButton(
              onPressed: onSettings,
              child: const Text('Abrir configuracoes do app'),
            ),
          ] else if (route != null) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  durationLabel,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.brandGreen,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• $distanceLabel',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                if (approximate)
                  Text(
                    'aprox.',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              started
                  ? 'Rota ativa. Siga a linha azul ate o evento.'
                  : 'Rota mais rapida de carro ate o evento.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onStart,
                    icon: Icon(
                      started
                          ? Icons.stop_circle_outlined
                          : Icons.navigation_rounded,
                      size: 19,
                    ),
                    label: Text(started ? 'Encerrar rota' : 'Iniciar rota'),
                    style: FilledButton.styleFrom(
                      backgroundColor: started
                          ? AppColors.brandRed
                          : AppColors.brandBlueDeep,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: onSteps,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                  child: const Icon(Icons.list_alt_rounded, size: 20),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: onGoogleMaps,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                  child: const Icon(Icons.open_in_new_rounded, size: 20),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 14),
            Text(
              'Toque em iniciar para calcular a rota a partir da sua localizacao.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
            ),
          ],
        ],
      ),
    );
  }
}

class _RouteEventMarker extends StatelessWidget {
  const _RouteEventMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.brandRed,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Icon(Icons.event_rounded, color: Colors.white, size: 22),
    );
  }
}

class _UserMarker extends StatelessWidget {
  const _UserMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.brandBlue.withValues(alpha: 0.18),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: AppColors.brandBlue,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandBlue.withValues(alpha: 0.45),
              blurRadius: 10,
            ),
          ],
        ),
      ),
    );
  }
}
