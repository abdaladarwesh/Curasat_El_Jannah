import 'package:curasat_eljana/screens/welcome_info_screen.dart';
import 'package:curasat_eljana/screens/welcome_setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';
import 'providers/checklist_provider.dart';
import 'providers/achievement_provider.dart';
import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HijriCalendar.setLocal('ar');
  await NotificationService.init();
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
    return MaterialApp(
      title: 'كراسة الجنة',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const SplashScreen(),
    );
  }
}
