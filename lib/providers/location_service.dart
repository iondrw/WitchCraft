import 'package:geolocator/geolocator.dart';

Future<Position> obtenerUbicacion() async {
  bool servicioHabilitado;
  LocationPermission permiso;

  servicioHabilitado = await Geolocator.isLocationServiceEnabled();
  if (!servicioHabilitado) {
    return Future.error('Servicio de ubicación deshabilitado');
  }

  permiso = await Geolocator.checkPermission();
  if (permiso == LocationPermission.denied) {
    permiso = await Geolocator.requestPermission();
    if (permiso == LocationPermission.denied) {
      return Future.error('Permiso de ubicación denegado');
    }
  }

  if (permiso == LocationPermission.deniedForever) {
    return Future.error(
      'Permisos denegados permanentemente, habilítalos en la configuración',
    );
  }

  return await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );
}
