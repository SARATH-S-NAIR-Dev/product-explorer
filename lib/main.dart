import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/injection_container.dart';

/// Entry point of the application: runs before any UI is drawn.
Future<void> main() async {
  // Prepare Flutter's connection to native Android/iOS plugins before runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Register and initialize storage, HTTP client, repositories, and BLoCs.
  await initDependencies();

  // Mount the root widget on the screen.
  runApp(const ProductExplorerApp());
}
