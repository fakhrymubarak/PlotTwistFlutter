import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/network/network_inspector.dart';
import 'home_shell.dart';

class PlotTwistApp extends StatelessWidget {
  const PlotTwistApp({super.key});

  @override
  Widget build(BuildContext context) {
    final networkInspector = Get.find<NetworkInspector>();
    return MaterialApp(
      title: 'PlotTwist',
      navigatorKey: networkInspector.navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B3A57),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2F2F2),
      ),
      home: const HomeShell(),
    );
  }
}
