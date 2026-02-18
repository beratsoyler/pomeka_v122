import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'pages/chat_page.dart';
import 'screens/catalog_home_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFF000000),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const PomekaApp());
}

class PomekaApp extends StatefulWidget {
  const PomekaApp({super.key});
  @override
  State<PomekaApp> createState() => _PomekaAppState();
}

class _PomekaAppState extends State<PomekaApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  bool _showSplash = true;
  final AppState _appState = AppState();

  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'POMEKA',
        routes: {
          '/chat': (_) => buildChatPage(),
        },
        themeMode: _themeMode,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: AnimatedSwitcher(
          duration: const Duration(milliseconds: 1000),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: _showSplash
              ? SplashScreen(
                  key: const ValueKey('Splash'),
                  onCompleted: () => setState(() => _showSplash = false),
                )
              : CatalogHomeScreen(
                  key: const ValueKey('CatalogHome'),
                  isDarkMode: _themeMode == ThemeMode.dark,
                  onThemeChanged: _toggleTheme,
                ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }
}

class SplashScreen extends StatefulWidget {
  final VoidCallback onCompleted;
  const SplashScreen({super.key, required this.onCompleted});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOut),
      ),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.5, 0.9, curve: Curves.easeIn),
      ),
    );

    _mainController.forward();

    Future.delayed(const Duration(milliseconds: 3000), () {
      if (mounted) widget.onCompleted();
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: Stack(
        children: [
          // Apple Intelligence Style Background Orbs
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              return CustomPaint(
                size: MediaQuery.of(context).size,
                painter: _AppleOrbPainter(
                  progress: _pulseController.value,
                  mainProgress: _mainController.value,
                ),
              );
            },
          ),
          // Main content
          Center(
            child: AnimatedBuilder(
              animation: _mainController,
              builder: (context, child) {
                return Opacity(
                  opacity: _opacityAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo with refined Apple glow
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0A84FF).withValues(
                                    alpha: 0.2 * _glowAnimation.value),
                                blurRadius: 80,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/pomeka-png-1757403926.png',
                            width: 120,
                            color: Colors.white,
                            colorBlendMode: BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(height: 60),

                        // Minimal Apple Style Loader
                        Opacity(
                          opacity: _glowAnimation.value,
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              value: _mainController.value,
                              strokeWidth: 1.5,
                              backgroundColor: Colors.white.withValues(alpha: 0.1),
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0A84FF)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Subtitle text (Apple typography)
                        Opacity(
                          opacity: _textOpacity.value,
                          child: Text(
                            "MÜHENDİSLİK ÇÖZÜMLERİ",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              letterSpacing: 5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF8E8E93),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints Apple-style background decoration
class _AppleOrbPainter extends CustomPainter {
  final double progress;
  final double mainProgress;

  _AppleOrbPainter({
    required this.progress,
    required this.mainProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (mainProgress < 0.1) return;

    final opacity = (mainProgress * 0.3).clamp(0.0, 0.3);

    // Subtle blue glow — top
    final paint1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF0A84FF).withValues(alpha: opacity * 0.15),
          const Color(0xFF0A84FF).withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(
            size.width * 0.5,
            size.height * 0.2 + sin(progress * pi) * 30,
          ),
          radius: 300,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.2 + sin(progress * pi) * 30),
      300,
      paint1,
    );

    // Subtle blue glow — bottom
    final paint2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF0A84FF).withValues(alpha: opacity * 0.1),
          const Color(0xFF0A84FF).withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(
            size.width * 0.5,
            size.height * 0.8 + cos(progress * pi) * 30,
          ),
          radius: 250,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.8 + cos(progress * pi) * 30),
      250,
      paint2,
    );
  }

  @override
  bool shouldRepaint(_AppleOrbPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.mainProgress != mainProgress;
}