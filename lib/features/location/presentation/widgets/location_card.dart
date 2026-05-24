import 'package:flutter/material.dart';

import '../../domain/entities/location_entity.dart';

class LocationCard extends StatelessWidget {
  final LocationEntity? location;
  final String? errorMessage;

  const LocationCard({super.key, this.location, this.errorMessage});

  factory LocationCard.error({required String message}) =>
      LocationCard(errorMessage: message);

  @override
  Widget build(BuildContext context) {
    if (errorMessage != null) {
      return Card(
        color: Colors.red.shade50,
        margin: const EdgeInsets.all(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(errorMessage!,
                  style: const TextStyle(color: Colors.red)),
            ),
          ]),
        ),
      );
    }

    if (location == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.gps_fixed,
                  color: location!.isAccurate ? Colors.green : Colors.orange),
              const SizedBox(width: 8),
              Text(
                'GPS ${location!.isAccurate ? "Preciso" : "Aproximado"}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (!location!.isFresh)
                const Chip(
                    label: Text('Desactualizado'),
                    backgroundColor: Colors.orange),
            ]),
            const Divider(),
            _dataRow('Latitud', '${location!.latitude.toStringAsFixed(6)}°'),
            _dataRow('Longitud', '${location!.longitude.toStringAsFixed(6)}°'),
            if (location!.accuracy != null)
              _dataRow('Precisión',
                  '${location!.accuracy!.toStringAsFixed(1)} m'),
            if (location!.altitude != null)
              _dataRow('Altitud',
                  '${location!.altitude!.toStringAsFixed(0)} m.s.n.m.'),
            if (location!.speed != null)
              _dataRow('Velocidad',
                  '${(location!.speed! * 3.6).toStringAsFixed(1)} km/h'),
          ],
        ),
      ),
    );
  }

  Widget _dataRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          SizedBox(
              width: 90,
              child: Text(label,
                  style: const TextStyle(color: Colors.grey))),
          Text(value,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      );
}
