import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_MX');
  await setupDependencies();
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (_) => const App(),
    ),
  );
}
