import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:drift/drift.dart' show Value;
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/location_history_dao.dart';
import '../models/location_model.dart';

abstract class LocationDataSource {
  Future<LocationModel> getCurrentLocation();
  Stream<LocationModel> watchLocation();
  Future<bool> checkPermission();
  Future<bool> requestPermission();
}

class LocationDataSourceImpl implements LocationDataSource {
  final LocationHistoryDao historyDao;
  final FirebaseAuth auth;

  LocationDataSourceImpl({required this.historyDao, required this.auth});
  @override
  Future<bool> checkPermission() async {
    final status = await Permission.locationWhenInUse.status;
    return status.isGranted;
  }

  @override
  Future<bool> requestPermission() async {
    final current = await Permission.locationWhenInUse.status;
    if (current.isGranted) return true;

    // Si fue denegado permanentemente → dirigir a Configuración
    if (current.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }

    // Solicitar al usuario mediante diálogo nativo del SO
    final result = await Permission.locationWhenInUse.request();
    return result.isGranted;
  }

  @override
  Future<LocationModel> getCurrentLocation() async {
    // geolocator internamente usa MethodChannel para llamar al SO
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LocationModel.fromPosition(position);
  }

  @override
  Stream<LocationModel> watchLocation() {
    // geolocator usa EventChannel para streaming continuo
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // actualizar cada 10 metros de movimiento
      ),
    ).asyncMap((pos) async {
      // Persistir en Drift con el userId de Firebase (Extensión Lab 17)
      final userId = auth.currentUser?.uid ?? 'anonymous';
      await historyDao.insertPosition(
        LocationHistoryCompanion(
          userId: Value(userId),
          latitude: Value(pos.latitude),
          longitude: Value(pos.longitude),
          accuracy: Value(pos.accuracy),
          altitude: Value(pos.altitude),
          timestamp: Value(pos.timestamp.millisecondsSinceEpoch),
        ),
      );
      return LocationModel.fromPosition(pos);
    });
  }
}
