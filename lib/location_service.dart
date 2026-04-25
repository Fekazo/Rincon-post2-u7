import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  /// Solicita permisos y retorna la posición actual.
  /// Lanza [LocationServiceDisabledException] si el GPS está apagado.
  static Future<Position> getCurrentPosition() async {
    // 1. Verificar si el servicio GPS está habilitado
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceDisabledException();
    }

    // 2. Solicitar permiso con permission_handler
    var status = await Permission.locationWhenInUse.status;
    if (status.isDenied) {
      status = await Permission.locationWhenInUse.request();
    }

    if (status.isPermanentlyDenied) {
      await openAppSettings();
      throw Exception("Permiso de ubicación denegado permanentemente");
    }

    if (!status.isGranted) {
      throw Exception("Permiso de ubicación no concedido");
    }

    // 3. Obtener posición con precisión alta
    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Stream de actualizaciones de posición para tracking en tiempo real.
  static Stream<Position> getPositionStream() {
    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // metros — evita actualizaciones por ruido del sensor
    );
    return Geolocator.getPositionStream(locationSettings: settings);
  }
}