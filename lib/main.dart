import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/auth_service.dart';
import 'get_started_page.dart';
// home_page.dart is intentionally not imported here to force start at login/signup

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load local environment variables (if present) and initialize Firebase.
  // Wrap in try/catch so initialization failures surface instead of producing
  // a blank screen.
  Widget initial = const GetStartedPage();
  try {
    await dotenv.load(fileName: ".env");
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Quick verification logs to confirm Firebase initialization on startup.
    // These will appear in the debug/console output when you run the app.
    debugPrint(
      'Firebase initialized: apps=${Firebase.apps.map((a) => a.name).toList()}',
    );
    try {
      debugPrint('Default app name: ${Firebase.app().name}');
      debugPrint('Firebase API key: ${Firebase.app().options.apiKey}');
    } catch (_) {
      // Ignore if no default app is available for some reason; the
      // earlier `Firebase.apps` print will still show available apps.
    }

    final authService = AuthService();
    await authService.init();
  } catch (e, st) {
    // If initialization fails, show a simple error page with details so
    // the developer can inspect the problem instead of seeing a blank app.
    debugPrint('App initialization error: $e');
    debugPrint('$st');

    initial = Scaffold(
      appBar: AppBar(title: const Text('Initialization error')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
            const SizedBox(height: 12),
            const Text(
              'Initialization failed',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SelectableText(e.toString()),
            const SizedBox(height: 12),
            const Text(
              'Stack trace:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(st.toString()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Always start at the GetStartedPage (login/signup) when the app launches.
  // This prevents automatic navigation to HomePage even if a session exists.
  runApp(MyApp(initialPage: initial));
}

class MyApp extends StatelessWidget {
  final Widget initialPage;
  const MyApp({super.key, this.initialPage = const GetStartedPage()});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: initialPage);
  }
}
