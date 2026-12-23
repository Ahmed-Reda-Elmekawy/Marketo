import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/data/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStore.instance.init();
  runApp(const MarketoApp());
}
