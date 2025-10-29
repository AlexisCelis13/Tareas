import 'package:flutter/widgets.dart'; // Added this import
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Added this import
import 'package:shared_preferences/shared_preferences.dart'; // Added this import
import 'package:smart_task_manager/app/app.dart';
import 'package:smart_task_manager/bootstrap.dart';
import 'package:smart_task_manager/features/tasks/presentation/providers/tasks_provider.dart'; // Added this import

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensure Flutter is initialized
  final sharedPreferences = await SharedPreferences.getInstance(); // Get SharedPreferences instance

  await bootstrap(
    () => ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const App(),
    ),
  );
}
