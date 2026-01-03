import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talent_directory/features/people/domain/attribute_model.dart';
import 'package:talent_directory/features/people/presentation/screens/animated_splash_screen.dart';

import 'features/movies/domain/movie_model.dart';
import 'features/people/domain/person_model.dart';

Future<void> main() async {
  // Ensure Flutter bindings are initialized before async calls
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    // 1. Get local storage directory
    final dir = await getApplicationDocumentsDirectory();

    // 2. Open Isar with error handling
    final isar = await Isar.open([
      PersonSchema,
      MovieSchema,
      AttributeSchema,
    ], directory: dir.path);

    // FlutterNativeSplash.remove();

    runApp(MyApp(isar: isar));
  } catch (e) {
    // 3. Fallback for initialization errors
    debugPrint("Failed to initialize Isar: $e");
    FlutterNativeSplash.remove();
    runApp(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text("Database Error"))),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  final Isar isar;
  const MyApp({super.key, required this.isar});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Personal Talent Directory',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        // Optional: Material 3 look for cards/buttons
        brightness: Brightness.light,
      ),
      home: AnimatedSplashScreen(isar: isar), //
    );
  }
}
