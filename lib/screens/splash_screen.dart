import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import 'home_shell.dart';
import 'welcome_info_screen.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  double _fontProgress = 0.0;
  bool _isExtractingFonts = true;

  @override
  void initState() {
    super.initState();
    Provider.of<UserProvider>(context, listen: false).loadFromPrefs();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    _controller.forward();

    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    await QcfFontLoader.setupFontsAtStartup(onProgress: (double progress) {
      if (mounted) {
        setState(() {
          _fontProgress = progress;
        });
      }
    });
    
    if (mounted) {
      setState(() {
        _isExtractingFonts = false;
      });
    }

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (userProvider.isSetupComplete) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomeInfoScreen()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF003829),
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.mosque, size: 100, color: Colors.white),
              const SizedBox(height: 24),
              Text(
                'كراسة الجنة',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'رفيقك في رحلة الطاعة',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 18,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 30),
              if (_isExtractingFonts)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50.0),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: _fontProgress > 0 ? _fontProgress : null,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'جاري تهيئة المصحف... ${(_fontProgress * 100).toInt()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: "UthmanicHafs13",
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
