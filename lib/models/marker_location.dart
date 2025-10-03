import 'package:latlong2/latlong.dart';

class MarkerLocation {
  final int? id;
  final String title;
  final double latitude;
  final double longitude;

  MarkerLocation({
    this.id,
    required this.title,
    required this.latitude,
    required this.longitude,
  });

  // Convierte un objeto MarkerLocation a un Map para la BD
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // Convierte un Map de la BD a un objeto MarkerLocation
  factory MarkerLocation.fromMap(Map<String, dynamic> map) {
    return MarkerLocation(
      id: map['id'],
      title: map['title'],
      latitude: map['latitude'],
      longitude: map['longitude'],
    );
  }

  // Método de conveniencia para convertir a LatLng
  LatLng toLatLng() {
    return LatLng(latitude, longitude);
  }
}
