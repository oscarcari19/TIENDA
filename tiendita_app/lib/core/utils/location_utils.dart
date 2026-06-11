import 'package:geolocator/geolocator.dart';

const punoLat = -15.8402;
const punoLng = -70.0219;

Future<({double lat, double lng})> getPunoLocation() async {
  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return (lat: punoLat, lng: punoLng);
    }
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
    );
    return (lat: pos.latitude, lng: pos.longitude);
  } catch (_) {
    return (lat: punoLat, lng: punoLng);
  }
}
