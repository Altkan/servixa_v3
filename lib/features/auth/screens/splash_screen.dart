import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import yolları paket ismiyle (servixa_v3) güncellendi ✅
import 'package:servixa_v3/core/providers/auth_provider.dart';
import 'package:servixa_v3/core/providers/job_provider.dart';
import 'package:servixa_v3/core/models/user_model.dart';

// Bu ekranların yolları dosya yapınıza göre doğru olduğundan emin olun:
import 'package:servixa_v3/features/dashboard/screens/client_dashboard.dart';
import 'package:servixa_v3/features/dashboard/screens/provider_dashboard.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthAndNavigate();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndNavigate() async {
    await Future.delayed(const Duration(milliseconds: 2500));

    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final jobProvider = Provider.of<JobProvider>(context, listen: false);

    try {
      await authProvider.loadCurrentUser();

      if (!mounted) return;

      if (authProvider.errorMessage != null) {
        _navigateToWelcome();
        return;
      }

      final currentUser = authProvider.currentUser;

      if (currentUser == null) {
        _navigateToWelcome();
      } else {
        jobProvider.initializeJobs(currentUser);
        _navigateToDashboard(currentUser);
      }
    } catch (e) {
      debugPrint("🚨 Splash Error: $e");
      _navigateToWelcome();
    }
  }

  void _navigateToWelcome() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, anim1, anim2) => const WelcomeScreen(),
        transitionsBuilder: (context, anim1, anim2, child) =>
            FadeTransition(opacity: anim1, child: child),
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  void _navigateToDashboard(UserModel user) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, anim1, anim2) => user.role == UserRole.client
            ? const ClientDashboard()
            : const ProviderDashboard(),
        transitionsBuilder: (context, anim1, anim2, child) =>
            FadeTransition(opacity: anim1, child: child),
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/servixa_logo_full.png',
                width: MediaQuery.of(context).size.width * 0.72,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.precision_manufacturing_rounded,
                    size: 80,
                    color: Colors.black),
              ),
              const SizedBox(height: 70),
              const SizedBox(
                width: 42,
                height: 42,
                child: CircularProgressIndicator(
                  strokeWidth: 5,
                  backgroundColor: Colors.black,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFCCFF00)),
                ),
              ),
              const SizedBox(height: 48),
              const Text(
                "SİSTEM HAZIRLANIYOR",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "ENDÜSTRİYEL SERVİS AĞI",
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 7,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
