// lib/controllers/map_controller.dart
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:flutter_map_marker_popup/flutter_map_marker_popup.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/material.dart';
import '../services/llm_service.dart';
import '../models/marker_location.dart';
import '../services/database_service.dart';

class MapController extends GetxController {
  MapController(this.llm);
  final LlmService llm;
  final DatabaseService dbService = DatabaseService();

  final fm.MapController mapCtrl = fm.MapController();
  final PopupController popupCtrl = PopupController();

  final center = const LatLng(-2.170998, -79.922359).obs;
  final zoom = 12.0.obs;

  final markers = <fm.Marker>[].obs;
  final titles = <String, String>{}.obs; // id -> título

  @override
  void onInit() {
    super.onInit();
    // Carga los marcadores guardados al iniciar la app
    loadMarkersFromDb();
    ever<LatLng>(center, (c) => mapCtrl.move(c, zoom.value));
    ever<double>(zoom, (z) => mapCtrl.move(center.value, z));
  }

  // --- NUEVA FUNCIÓN PARA GUARDAR UN MARCADOR ---
  Future<void> saveMarker(String id) async {
    final marker = markers.firstWhere(
      (m) => (m.key as ValueKey<String>).value == id,
      orElse: () =>
          fm.Marker(point: LatLng(0, 0), key: ValueKey(''), child: Container()),
    );

    if ((marker.key as ValueKey<String>).value.isEmpty) return;

    final title = titles[id] ?? 'Marcador sin título';
    final location = MarkerLocation(
      title: title,
      latitude: marker.point.latitude,
      longitude: marker.point.longitude,
    );

    await dbService.insertMarker(location);
    Get.snackbar(
      'Guardado',
      'Marcador "$title" guardado en la base de datos.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // --- NUEVA FUNCIÓN PARA CARGAR MARCADORES DE LA BD ---
  Future<void> loadMarkersFromDb() async {
    final savedMarkers = await dbService.getMarkers();

    // Limpia los marcadores actuales que no están en la BD
    markers.clear();
    titles.clear();

    for (var location in savedMarkers) {
      final id = location.id.toString();
      titles[id] = location.title;

      final mk = fm.Marker(
        key: ValueKey<String>(id),
        point: location.toLatLng(),
        width: 36,
        height: 36,
        child: const Icon(Icons.location_on, size: 32, color: Colors.blue),
      );
      markers.add(mk);
    }
    Get.snackbar(
      'Cargado',
      '${savedMarkers.length} marcadores cargados desde la base de datos.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> run(String prompt) async {
    final cmd = await llm.command(prompt);
    if (cmd == null) return;

    switch (cmd['type']) {
      case 'add_marker':
        {
          final id =
              (cmd['markerId'] as String?) ??
              DateTime.now().millisecondsSinceEpoch.toString();
          titles[id] = (cmd['title'] as String?) ?? 'Marker';

          final point = LatLng(
            // Creamos una variable para el punto
            (cmd['lat'] as num).toDouble(),
            (cmd['lng'] as num).toDouble(),
          );

          final mk = fm.Marker(
            key: ValueKey<String>(id),
            point: point,
            width: 36,
            height: 36,
            child: const Icon(Icons.location_on, size: 32),
          );

          markers.removeWhere(
            (m) =>
                m.key is ValueKey<String> &&
                (m.key as ValueKey<String>).value == id,
          );
          markers.add(mk);
          // Centramos el mapa en el nuevo marcador y hacemos un zoom más cercano para verlo bien.
          center.value = point;
          zoom.value = 15.0;
          break;
        }
      case 'remove_marker':
        {
          final id = cmd['markerId'] as String?;
          if (id == null) break;
          markers.removeWhere(
            (m) =>
                m.key is ValueKey<String> &&
                (m.key as ValueKey<String>).value == id,
          );
          titles.remove(id);
          popupCtrl.hideAllPopups();
          break;
        }
      case 'clear_markers':
        {
          markers.clear();
          titles.clear();
          popupCtrl.hideAllPopups();
          break;
        }
      case 'move_camera':
        {
          center.value = LatLng(
            (cmd['lat'] as num).toDouble(),
            (cmd['lng'] as num).toDouble(),
          );
          zoom.value = (cmd['zoom'] as num?)?.toDouble() ?? 14.0;
          break;
        }
    }
  }
}
