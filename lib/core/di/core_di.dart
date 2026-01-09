import 'package:get/get.dart';

import '../db/app_database.dart';
import '../network/network_inspector.dart';

void registerCoreDependencies({required NetworkInspector networkInspector}) {
  if (!Get.isRegistered<NetworkInspector>()) {
    Get.put<NetworkInspector>(networkInspector, permanent: true);
  }

  if (!Get.isRegistered<AppDatabase>()) {
    Get.put<AppDatabase>(AppDatabase(), permanent: true);
  }
}
