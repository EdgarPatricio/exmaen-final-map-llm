// lib/bindings/app_binding.dart
import 'package:get/get.dart';
import '../services/llm_service.dart';
import '../controllers/map_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<LlmService>(LlmService(), permanent: true);
    Get.put<MapController>(
      MapController(Get.find<LlmService>()),
      permanent: true,
    );
  }
}
