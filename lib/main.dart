import 'package:curasat_eljana/screens/welcome_info_screen.dart';
import 'package:curasat_eljana/screens/welcome_setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:provider/provider.dart';

// 1. ADDED IMPORT HERE
import 'package:flutter_screenutil/flutter_screenutil.dart'; 

import 'providers/user_provider.dart';
import 'providers/checklist_provider.dart';
import 'providers/achievement_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/ui_state_provider.dart';
import 'theme/app_theme.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HijriCalendar.setLocal('ar');
  await NotificationService.init();
  
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
    androidNotificationChannelName: 'Audio playback',
    androidNotificationOngoing: true,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()..loadFromPrefs()),
        ChangeNotifierProvider(
          create: (_) => ChecklistProvider()..loadFromPrefs(),
        ),
        ChangeNotifierProvider(
          create: (_) => AchievementProvider()..loadFromPrefs(),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadFromPrefs()),
        ChangeNotifierProvider(create: (_) => UiStateProvider()),
      ],
      child: const CurasatApp(),
    ),
  );
}

class CurasatApp extends StatelessWidget {
  const CurasatApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    // 2. WRAPPED MATERIAL APP IN SCREEN UTIL INIT
    return ScreenUtilInit(
      designSize: const Size(360, 690), // Change this size to match your UI design draft (e.g., Figma)
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'كراسة الجنة',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          // 3. SET HOME TO CHILD
          home: child, 
        );
      },
      // 4. PASSED SPLASH SCREEN AS CHILD
      child: const SplashScreen(), 
    );
  }
}