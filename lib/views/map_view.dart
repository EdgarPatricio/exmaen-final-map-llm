// lib/views/map_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:flutter_map_marker_popup/flutter_map_marker_popup.dart';
import '../controllers/map_controller.dart';

class MapView extends GetView<MapController> {
  const MapView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('OSM + GetX + LLM'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            tooltip: 'Recargar marcadores desde BD',
            onPressed: () => controller.loadMarkersFromDb(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: t,
                    decoration: const InputDecoration(
                      hintText:
                          'añade -2.171, -79.922 título Malecón | limpia | mover -2.171, -79.922 zoom 14',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _send(t),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _send(t),
                  child: const Text('Enviar'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(
              () => fm.FlutterMap(
                mapController: controller.mapCtrl,
                options: fm.MapOptions(
                  initialCenter: controller.center.value,
                  initialZoom: controller.zoom.value,
                ),
                children: [
                  fm.TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'cedia.llm_map',
                  ),
                  PopupMarkerLayerWidget(
                    options: PopupMarkerLayerOptions(
                      markers: controller.markers,
                      popupController: controller.popupCtrl,
                      popupDisplayOptions: PopupDisplayOptions(
                        builder: (ctx, mk) {
                          final id = (mk.key as ValueKey).value as String;
                          final title = controller.titles[id] ?? 'Sin título';
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  // --- AÑADIMOS EL BOTÓN DE GUARDAR ---
                                  ElevatedButton.icon(
                                    icon: Icon(Icons.save),
                                    label: Text('Guardar'),
                                    onPressed: () {
                                      controller.saveMarker(id);
                                      controller.popupCtrl.hideAllPopups();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _send(TextEditingController t) {
    final v = t.text.trim();
    if (v.isEmpty) return;
    controller.run(v);
    t.clear();
  }
}
