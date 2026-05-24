import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/location_entity.dart';

class GpsTrackMap extends StatefulWidget {
  final LocationEntity? currentLocation;
  final List<LocationEntity> trackHistory;
  final List<LocationEntity> previousSessionHistory;

  const GpsTrackMap({
    super.key,
    required this.currentLocation,
    required this.trackHistory,
    this.previousSessionHistory = const [],
  });

  @override
  State<GpsTrackMap> createState() => _GpsTrackMapState();
}

class _GpsTrackMapState extends State<GpsTrackMap> {
  final MapController _mapController = MapController();

  @override
  void didUpdateWidget(GpsTrackMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recentrar el mapa cada vez que llegue una nueva posición del stream
    if (widget.currentLocation != null &&
        widget.currentLocation != oldWidget.currentLocation) {
      _mapController.move(
        LatLng(
          widget.currentLocation!.latitude,
          widget.currentLocation!.longitude,
        ),
        _mapController.camera.zoom,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = widget.currentLocation != null
        ? LatLng(
            widget.currentLocation!.latitude,
            widget.currentLocation!.longitude,
          )
        : const LatLng(-13.5319, -71.9675);

    final trackPoints = widget.trackHistory
        .map((loc) => LatLng(loc.latitude, loc.longitude))
        .toList();

    final previousPoints = widget.previousSessionHistory
        .map((loc) => LatLng(loc.latitude, loc.longitude))
        .toList();

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 16.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.artesanias_andinas',
        ),
        if (previousPoints.length > 1)
          PolylineLayer(polylines: [
            Polyline(
              points: previousPoints,
              strokeWidth: 3.0,
              color: Colors.grey.withValues(alpha: 0.6),
            ),
          ]),
        if (trackPoints.length > 1)
          PolylineLayer(polylines: [
            Polyline(
              points: trackPoints,
              strokeWidth: 4.0,
              color: Colors.blue.withValues(alpha: 0.7),
            ),
          ]),
        if (widget.currentLocation != null)
          MarkerLayer(markers: [
            Marker(
              point: center,
              width: 48,
              height: 48,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.blue, width: 3),
                ),
                child: const Icon(Icons.navigation,
                    color: Colors.blue, size: 24),
              ),
            ),
          ]),
      ],
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}
