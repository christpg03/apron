import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/shared/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedSettings.initialize();

  // ProviderScope: el contenedor donde viven todos los providers de Riverpod.
  runApp(const ProviderScope(child: App()));
}
