import 'package:get/get.dart';

import '../network/network_inspector.dart';

void registerCoreDependencies({
  required NetworkInspector networkInspector,
}) {
  if (!Get.isRegistered<NetworkInspector>()) {
    Get.put<NetworkInspector>(networkInspector, permanent: true);
  }
}
