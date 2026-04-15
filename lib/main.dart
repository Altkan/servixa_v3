import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart'; // KRİTİK İMPORT ✅
import 'core/theme/app_theme.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/job_provider.dart';
import 'features/auth/screens/splash_screen.dart';
import 'firebase_options.dart';

void main() async {
  // 1. Flutter bağlamını başlat
  WidgetsFlutterBinding.ensureInitialized();

  // 2. --- KRİTİK: TÜRKÇE DİL PAKETİNİ BAŞLAT --- ✅
  // Bu işlem asenkron olduğu için 'await' ile bitmesini bekliyoruz.
  try {
    await initializeDateFormatting('tr_TR', null);
  } catch (e) {
    debugPrint("Locale başlatma hatası: $e");
  }

  // 3. Firebase Başlatma
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => JobProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ServiXa',
      debugShowCheckedModeBanner: false,
      // --- ENDÜSTRİYEL AYDINLIK TEMA --- ✅
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
