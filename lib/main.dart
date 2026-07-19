import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

void main() async {
  // 1. Add this line first! It ensures Flutter is ready to connect to native code.
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Paste the Firebase initialization block here!
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. Keep your runApp line exactly as it was.
  runApp(const ProviderScope(child: AgroGuardianApp()));
}

class AgroGuardianApp extends StatelessWidget {
  const AgroGuardianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Agro Guardian',
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
