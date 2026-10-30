import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:textiles/core/theme/app_theme.dart';
import 'package:textiles/firebase_options.dart';
import 'package:textiles/repositories/store_repository.dart';
import 'package:textiles/resources/app_text.dart';
import 'package:textiles/screens/user/splash_screen.dart';
import 'package:textiles/services/seed_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with the generated options from FlutterFire CLI.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Seed Firestore with initial data if this is the first run.
  await SeedService.seedIfNeeded();

  runApp(const TextilesApp());
}

class TextilesApp extends StatelessWidget {
  const TextilesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StoreRepository(),
      child: MaterialApp(
        title: AppText.brand,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
      ),
    );
  }
}
