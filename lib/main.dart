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
          duration: const Duration(milliseconds: 1200),
          switchInCurve: Curves.easeInOut,
          switchOutCurve: Curves.easeInOut,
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
      duration: const Duration(milliseconds: 2800),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 0.7, curve: Curves.easeOut),
      ),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.4, 0.8, curve: Curves.easeIn),
      ),
    );

    _mainController.forward();

    Future.delayed(const Duration(seconds: 3), () {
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
      backgroundColor: const Color(0xFF0A0E1A),
      body: Stack(
        children: [
          // Animated gradient background orbs
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              return CustomPaint(
                size: MediaQuery.of(context).size,
                painter: _GradientOrbPainter(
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
                        // Logo with glow
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF22D3EE).withValues(
                                    alpha: 0.3 * _glowAnimation.value),
                                blurRadius: 60,
                                spreadRadius: 20,
                              ),
                              BoxShadow(
                                color: const Color(0xFF818CF8).withValues(
                                    alpha: 0.15 * _glowAnimation.value),
                                blurRadius: 80,
                                spreadRadius: 30,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/pomeka-png-1757403926.png',
                            width: 160,
                            color: Colors.white,
                            colorBlendMode: BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Progress indicator
                        Opacity(
                          opacity: _glowAnimation.value,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: CircularProgressIndicator(
                              value: _mainController.value,
                              strokeWidth: 2.5,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.08),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color.lerp(
                                  const Color(0xFF22D3EE),
                                  const Color(0xFF818CF8),
                                  _mainController.value,
                                )!,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Subtitle text
                        Opacity(
                          opacity: _textOpacity.value,
                          child: Text(
                            "MÜHENDİSLİK ÇÖZÜMLERİ",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              letterSpacing: 4,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF94A3B8),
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

/// Paints premium gradient orbs as background decoration
class _GradientOrbPainter extends CustomPainter {
  final double progress;
  final double mainProgress;

  _GradientOrbPainter({
    required this.progress,
    required this.mainProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (mainProgress < 0.1) return;

    final opacity = (mainProgress * 0.6).clamp(0.0, 0.6);

    // Cyan orb — top right
    final paint1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF22D3EE).withValues(alpha: opacity * 0.25),
          const Color(0xFF22D3EE).withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(
            size.width * 0.8,
            size.height * 0.2 + sin(progress * pi * 2) * 15,
          ),
          radius: 200,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.2 + sin(progress * pi * 2) * 15),
      200,
      paint1,
    );

    // Purple orb — bottom left
    final paint2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF818CF8).withValues(alpha: opacity * 0.2),
          const Color(0xFF818CF8).withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(
            size.width * 0.2,
            size.height * 0.75 + cos(progress * pi * 2) * 15,
          ),
          radius: 180,
        ),
      );
    canvas.drawCircle(
      Offset(
          size.width * 0.2, size.height * 0.75 + cos(progress * pi * 2) * 15),
      180,
      paint2,
    );

    // Amber subtle orb — center
    final paint3 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFF59E0B).withValues(alpha: opacity * 0.08),
          const Color(0xFFF59E0B).withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.5),
          radius: 150,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      150,
      paint3,
    );
  }

  @override
  bool shouldRepaint(_GradientOrbPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.mainProgress != mainProgress;
}
