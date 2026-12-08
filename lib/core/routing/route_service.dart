import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteInstruction {
  const RouteInstruction({
    required this.text,
    required this.distanceMeters,
    required this.durationSeconds,
    this.roadName,
    this.maneuverType,
    this.location,
  });

  final String text;
  final double distanceMeters;
  final double durationSeconds;
  final String? roadName;
  final String? maneuverType;
  final LatLng? location;
}

class RoutePlan {
  const RoutePlan({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.instructions,
  });

  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;
  final List<RouteInstruction> instructions;
}

class RouteService {
  RouteService._();

  static const _endpoints = [
    'https://routing.openstreetmap.de/routed-car/route/v1/driving',
    'https://router.project-osrm.org/route/v1/driving',
  ];

  static const _userAgent =
      'BarreirasCultura/1.0 (contato@barreirascultura.app)';

  static Future<RoutePlan?> fetchDrivingRoute({
    required LatLng from,
    required LatLng to,
  }) async {
    final coordinates =
        '${from.longitude.toStringAsFixed(6)},${from.latitude.toStringAsFixed(6)};'
        '${to.longitude.toStringAsFixed(6)},${to.latitude.toStringAsFixed(6)}';
    final query =
        '?overview=full&geometries=geojson&steps=true&alternatives=false';
    for (final endpoint in _endpoints) {
      try {
        final response = await http
            .get(
              Uri.parse('$endpoint/$coordinates$query'),
              headers: const {'User-Agent': _userAgent},
            )
            .timeout(const Duration(seconds: 15));
        if (response.statusCode != 200) continue;
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) continue;
        final routes = decoded['routes'];
        if (routes is! List || routes.isEmpty) continue;
        final route = routes.first;
        if (route is! Map<String, dynamic>) continue;
        final geometry = route['geometry'];
        final coordinatesRaw = geometry is Map<String, dynamic>
            ? geometry['coordinates']
            : null;
        if (coordinatesRaw is! List) continue;
        final points = <LatLng>[];
        for (final item in coordinatesRaw) {
          if (item is List && item.length >= 2) {
            final lon = (item[0] as num).toDouble();
            final lat = (item[1] as num).toDouble();
            points.add(LatLng(lat, lon));
          }
        }
        if (points.length < 2) continue;
        final legs = route['legs'];
        final instructions = <RouteInstruction>[];
        if (legs is List) {
          for (final leg in legs) {
            if (leg is! Map<String, dynamic>) continue;
            final steps = leg['steps'];
            if (steps is! List) continue;
            for (final step in steps) {
              if (step is! Map<String, dynamic>) continue;
              final maneuver = step['maneuver'];
              final type = maneuver is Map<String, dynamic>
                  ? maneuver['type']?.toString()
                  : null;
              final modifier = maneuver is Map<String, dynamic>
                  ? maneuver['modifier']?.toString()
                  : null;
              final roadName = step['name']?.toString();
              final locationRaw = maneuver is Map<String, dynamic>
                  ? maneuver['location']
                  : null;
              LatLng? location;
              if (locationRaw is List && locationRaw.length >= 2) {
                location = LatLng(
                  (locationRaw[1] as num).toDouble(),
                  (locationRaw[0] as num).toDouble(),
                );
              }
              final distance = (step['distance'] as num?)?.toDouble() ?? 0;
              final duration = (step['duration'] as num?)?.toDouble() ?? 0;
              instructions.add(
                RouteInstruction(
                  text: _instructionText(
                    type: type,
                    modifier: modifier,
                    roadName: roadName,
                    exit: maneuver is Map<String, dynamic>
                        ? (maneuver['exit'] as num?)?.toInt()
                        : null,
                  ),
                  distanceMeters: distance,
                  durationSeconds: duration,
                  roadName: roadName,
                  maneuverType: type,
                  location: location,
                ),
              );
            }
          }
        }
        return RoutePlan(
          points: points,
          distanceMeters: (route['distance'] as num?)?.toDouble() ?? 0,
          durationSeconds: (route['duration'] as num?)?.toDouble() ?? 0,
          instructions: instructions,
        );
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  static String _instructionText({
    required String? type,
    required String? modifier,
    required String? roadName,
    required int? exit,
  }) {
    final road = (roadName == null || roadName.trim().isEmpty)
        ? ''
        : ' na ${roadName.trim()}';
    final direction = switch (modifier) {
      'left' => 'a esquerda',
      'right' => 'a direita',
      'slight left' => 'levemente a esquerda',
      'slight right' => 'levemente a direita',
      'sharp left' => 'acentuadamente a esquerda',
      'sharp right' => 'acentuadamente a direita',
      'straight' => 'em frente',
      'uturn' => 'retorno',
      _ => '',
    };
    switch (type) {
      case 'depart':
        return roadName == null || roadName.trim().isEmpty
            ? 'Siga em frente'
            : 'Saia pela ${roadName.trim()}';
      case 'arrive':
        return 'Chegue ao destino';
      case 'turn':
        return direction.isEmpty ? 'Vire$road' : 'Vire $direction$road';
      case 'continue':
      case 'new name':
        return direction.isEmpty
            ? 'Continue em frente$road'
            : 'Continue $direction$road';
      case 'merge':
        return 'Entre$road';
      case 'fork':
        return direction.isEmpty
            ? 'Mantenha-se na via'
            : 'Mantenha-se $direction$road';
      case 'end of road':
        return direction.isEmpty
            ? 'No fim da via, siga em frente'
            : 'No fim da via, vire $direction$road';
      case 'roundabout':
      case 'rotary':
        return exit == null
            ? 'Na rotatoria, siga em frente'
            : 'Na rotatoria, pegue a $exitª saida$road';
      case 'uturn':
        return 'Faca o retorno$road';
      default:
        return direction.isEmpty
            ? 'Siga em frente$road'
            : 'Siga $direction$road';
    }
  }
}
