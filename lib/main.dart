import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/database/hive_service.dart';
import 'core/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge, transparent system bars — matches the "premium" brief
  // better than the default opaque status bar.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  // Opens (or creates on first run) the local Hive database boxes.
  await HiveService.init();

  // Initialize notifications
  await NotificationService.init();

  // Load persistent theme setting
  final savedTheme = HiveService.settingsBox.get('theme_mode');
  if (savedTheme == 'dark') {
    themeModeNotifier.value = ThemeMode.dark;
  } else if (savedTheme == 'light') {
    themeModeNotifier.value = ThemeMode.light;
  } else {
    themeModeNotifier.value = ThemeMode.system;
  }

  runApp(const LifeOSApp());
}
