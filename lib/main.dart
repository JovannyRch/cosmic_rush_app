import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:cosmic_rush/l10n/generated/app_localizations.dart';

import 'package:cosmic_rush/game/widgets/game_widget.dart';
import 'package:cosmic_rush/services/auth_service.dart';
import 'package:cosmic_rush/services/rewarded_ad_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await AuthService.instance.signInAnonymously();
  } catch (e) {
    debugPrint('Firebase init failed: $e');
  }

  // Inicializar AdMob (no bloquea si falla)
  RewardedAdService.instance.initialize();

  // Forzar portrait y ocultar barras del sistema para inmersión total
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  runApp(const CosmicRushApp());
}

class CosmicRushApp extends StatelessWidget {
  const CosmicRushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cosmic Rush',
      debugShowCheckedModeBanner: false,
      // ── i18n ──
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.supportedLocales,
      theme: ThemeData.dark(
        useMaterial3: true,
      ).copyWith(scaffoldBackgroundColor: Colors.black),
      home: const GameWidget(),
    );
  }
}
