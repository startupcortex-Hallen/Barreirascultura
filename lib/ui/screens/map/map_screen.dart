import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/routing/route_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/catalog_entry.dart';
import '../../../models/enums.dart';
import '../../../providers/catalog_provider.dart';
import '../../widgets/app_brand_bar.dart';
import '../../widgets/app_states.dart';
import '../../widgets/smart_image.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  String _filter = 'all';
  _MapPoint? _selected;
  RoutePlan? _route;
  LatLng? _routeOrigin;
  bool _routing = false;
  bool _routeApproximate = false;
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CatalogProvider>().loadIfNeeded();
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _clearRoute() {
    _route = null;
    _routeOrigin = null;
    _routeApproximate = false;
  }

  List<_MapPoint> _points(CatalogProvider catalog) {
    final points = <_MapPoint>[];
    if (_filter == 'all' || _filter == 'spaces') {
      for (final space in catalog.spaces) {
        if (space.hasLocation) {
          points.add(
            _MapPoint(
              entry: CatalogEntry.fromSpace(space),
              point: LatLng(space.latitude!, space.longitude!),
              kind: 'space',
              location: space.locationLabel,
            ),
          );
        }
      }
    }
    if (_filter == 'all' || _filter == 'entities') {
      for (final entity in catalog.entities) {
        if (entity.hasLocation) {
          points.add(
            _MapPoint(
              entry: CatalogEntry.fromEntity(entity),
              point: LatLng(entity.latitude!, entity.longitude!),
              kind: 'entity',
              location: entity.locationLabel,
            ),
          );
        }
      }
    }
    if (_filter == 'all' || _filter == 'events') {
      for (final event in catalog.events) {
        if (event.hasLocation) {
          points.add(
            _MapPoint(
              entry: CatalogEntry.fromEvent(event),
              point: LatLng(event.latitude!, event.longitude!),
              kind: 'event',
              location: [event.location, event.neighborhood]
                  .where((item) => item != null && item.trim().isNotEmpty)
                  .cast<String>()
                  .join(' - '),
            ),
          );
        }
      }
    }
    if (_filter == 'all' || _filter == 'projects') {
      for (final project in catalog.projects) {
        if (project.hasLocation) {
          points.add(
            _MapPoint(
              entry: CatalogEntry.fromProject(project),
              point: LatLng(project.latitude!, project.longitude!),
              kind: 'project',
              location: project.location ?? 'Barreiras, Bahia',
            ),
          );
        }
      }
    }
    return points;
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final points = _points(catalog);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          const AppBrandBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Mapa cultural',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: points.isEmpty
                      ? null
                      : () => _showList(context, points),
                  icon: const Icon(Icons.list_rounded),
                  tooltip: 'Ver lista',
                ),
              ],
            ),
          ),
          _filterChips(),
          Expanded(
            child: points.isEmpty
                ? AppEmptyState(
                    icon: Icons.map_outlined,
                    title: 'Nenhum lugar cadastrado',
                    message:
                        'Espaços, entidades e projetos com localização aparecem aqui.',
                    actionLabel: 'Atualizar',
                    onAction: catalog.refresh,
                  )
                : Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: const LatLng(
                            AppConfig.barreirasLatitude,
                            AppConfig.barreirasLongitude,
                          ),
                          initialZoom: 13.2,
                          onMapReady: () => _mapReady = true,
                          onTap: (_, _) => setState(() {
                            _selected = null;
                            _clearRoute();
                          }),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName:
                                'br.com.barreirascultura.barreiras_cultura',
                          ),
                          if (_route != null)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: _route!.points,
                                  strokeWidth: 9,
                                  color: AppColors.brandBlueDeep.withValues(
                                    alpha: 0.22,
                                  ),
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
                              ...points.map((item) {
                                final selected = _selected == item;
                                return Marker(
                                  point: item.point,
                                  width: 48,
                                  height: 48,
                                  child: GestureDetector(
                                    onTap: () => setState(() {
                                      _selected = item;
                                      _clearRoute();
                                    }),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: item.kind == 'space'
                                            ? AppColors.brandGradient
                                            : null,
                                        color: item.kind == 'space'
                                            ? null
                                            : item.kind == 'entity'
                                            ? AppColors.brandGreen
                                            : AppColors.brandRed,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: selected
                                              ? Colors.white
                                              : Colors.white.withValues(
                                                  alpha: 0.55,
                                                ),
                                          width: selected ? 3 : 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.35,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        item.kind == 'space'
                                            ? Icons.location_city_rounded
                                            : item.kind == 'entity'
                                            ? Icons.groups_rounded
                                            : Icons.event_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              if (_routeOrigin != null)
                                Marker(
                                  point: _routeOrigin!,
                                  width: 38,
                                  height: 38,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.brandBlueDeep,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.3,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.my_location_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      Positioned(
                        left: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            '© OpenStreetMap',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 8,
                            ),
                          ),
                        ),
                      ),
                      if (_selected != null)
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom:
                              116 + MediaQuery.viewPaddingOf(context).bottom,
                          child: _SelectedCard(
                            item: _selected!,
                            onOpen: () => _openSelected(context),
                            onRoute: () => _handleRoute(_selected!),
                            onClose: () => setState(() {
                              _selected = null;
                              _clearRoute();
                            }),
                            routing: _routing,
                            route: _route,
                            approximate: _routeApproximate,
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChips() {
    const filters = [
      ('all', 'Todos'),
      ('spaces', 'Espacos'),
      ('entities', 'Entidades'),
      ('projects', 'Projetos'),
      ('events', 'Eventos'),
    ];
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final filter in filters) ...[
            ChoiceChip(
              label: Text(filter.$2),
              selected: _filter == filter.$1,
              onSelected: (_) => setState(() => _filter = filter.$1),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  void _openSelected(BuildContext context) {
    final selected = _selected;
    if (selected == null) return;
    switch (selected.entry.type) {
      case ContentType.media:
        context.push('/midia/${selected.entry.id}');
        break;
      case ContentType.entity:
        context.push('/entidade/${selected.entry.id}');
        break;
      case ContentType.project:
        context.push('/projeto/${selected.entry.id}');
        break;
      case ContentType.artist:
        context.push('/artista/${selected.entry.id}');
        break;
      case ContentType.space:
        context.push('/espaco/${selected.entry.id}');
        break;
      case ContentType.event:
        context.push('/evento/${selected.entry.id}');
        break;
    }
  }

  void _handleRoute(_MapPoint item) {
    _createRoute(item);
  }

  Future<void> _createRoute(_MapPoint item) async {
    setState(() => _routing = true);
    LatLng? origin;
    var approximateOrigin = false;

    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (enabled) {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 20),
            ),
          );
          origin = LatLng(position.latitude, position.longitude);
        }
      }
    } catch (_) {}

    if (origin == null) {
      origin = const LatLng(
        AppConfig.barreirasLatitude,
        AppConfig.barreirasLongitude,
      );
      approximateOrigin = true;
    }

    final route = await RouteService.fetchDrivingRoute(
      from: origin,
      to: item.point,
    );
    if (!mounted) return;

    if (route == null) {
      final distance = const Distance().as(
        LengthUnit.Meter,
        origin,
        item.point,
      );
      if (!mounted) return;
      setState(() {
        _route = RoutePlan(
          points: [origin!, item.point],
          distanceMeters: distance,
          durationSeconds: distance / 8.3,
          instructions: const [],
        );
        _routeOrigin = origin;
        _routeApproximate = true;
        _routing = false;
      });
      _mostrarAviso(
        'Rota detalhada indisponível agora. Mostrando o trajeto em linha reta.',
      );
    } else {
      setState(() {
        _route = route;
        _routeOrigin = origin;
        _routeApproximate = false;
        _routing = false;
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _fitRoute());

    if (approximateOrigin && mounted) {
      _mostrarAviso(
        'Localização indisponível. A rota partiu do centro de Barreiras.',
      );
    }
  }

  void _fitRoute() {
    final route = _route;
    if (route == null || !_mapReady) return;
    try {
      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: route.points,
          padding: const EdgeInsets.fromLTRB(40, 60, 40, 270),
          maxZoom: 16.5,
        ),
      );
    } catch (_) {}
  }

  void _mostrarAviso(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensagem)));
  }

  void _showList(BuildContext context, List<_MapPoint> points) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return FractionallySizedBox(
          heightFactor: 0.72,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: points.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final item = points[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 54,
                    height: 54,
                    child: SmartImage(url: item.entry.imageUrl),
                  ),
                ),
                title: Text(
                  item.entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  item.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.pop(sheetContext);
                  setState(() => _selected = item);
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _MapPoint {
  const _MapPoint({
    required this.entry,
    required this.point,
    required this.kind,
    required this.location,
  });

  final CatalogEntry entry;
  final LatLng point;
  final String kind;
  final String location;
}

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({
    required this.item,
    required this.onOpen,
    required this.onRoute,
    required this.onClose,
    required this.routing,
    required this.route,
    required this.approximate,
  });

  final _MapPoint item;
  final VoidCallback onOpen;
  final VoidCallback onRoute;
  final VoidCallback onClose;
  final bool routing;
  final RoutePlan? route;
  final bool approximate;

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
    return '${minutes < 1 ? 1 : minutes} min';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 76,
                    height: 76,
                    child: SmartImage(url: item.entry.imageUrl),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.entry.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                      if (item.entry.badge != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          item.entry.badge!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.brandGreenLight,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: routing ? null : onRoute,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: AppColors.brandGreenLight,
                    ),
                    child: routing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.directions_rounded, size: 17),
                              SizedBox(width: 6),
                              Text('Criar rota'),
                            ],
                          ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('Detalhes'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ),
            if (routing) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(minHeight: 3),
              const SizedBox(height: 4),
              Text(
                'Calculando rota...',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
            ] else if (route != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.route_rounded,
                    size: 16,
                    color: AppColors.brandGreenLight,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      '${_durationLabel(route!.durationSeconds)}  -  '
                      '${_distanceLabel(route!.distanceMeters)}'
                      '${approximate ? ' (aproximada)' : ''}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
