import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Firebase Auth'un kendi AuthProvider sınıfını gizliyoruz ✅
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../dashboard/screens/client_dashboard.dart';
import '../../dashboard/screens/provider_dashboard.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: const TextStyle(
                fontWeight: FontWeight.w900, color: Colors.white)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  // PROFESYONEL GİRİŞ VALİDASYONU VE HATA YÖNETİMİ ✅
  Future<void> _handleLogin() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    // 1. Temel Boşluk Kontrolü
    if (email.isEmpty || password.isEmpty) {
      _showError("Lütfen e-posta ve şifrenizi giriniz.");
      return;
    }

    // 2. E-posta Format Kontrolü ✅
    final bool emailValid = RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email);
    if (!emailValid) {
      _showError("Geçerli bir e-posta formatı giriniz.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final jobProvider = Provider.of<JobProvider>(context, listen: false);

      // Firebase Giriş İşlemi
      await authProvider.auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Kullanıcı verilerini yükle
      await authProvider.loadCurrentUser();

      if (!mounted) return;

      final user = authProvider.currentUser;

      if (user != null) {
        // İlanları başlat
        jobProvider.initializeJobs(user);

        // Dashboard'a Yönlendir
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (context, anim, anim2) => user.role == UserRole.client
                ? const ClientDashboard()
                : const ProviderDashboard(),
            transitionsBuilder: (context, anim, anim2, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      // Firebase spesifik hataları yakalama ✅
      String errorMessage = "Giriş başarısız.";
      if (e.code == 'user-not-found') {
        errorMessage = "Bu e-posta adresiyle kayıtlı kullanıcı bulunamadı.";
      } else if (e.code == 'wrong-password') {
        errorMessage = "Hatalı şifre girdiniz.";
      } else if (e.code == 'invalid-email') {
        errorMessage = "Geçersiz e-posta formatı.";
      } else if (e.code == 'user-disabled') {
        errorMessage = "Bu kullanıcı hesabı askıya alınmıştır.";
      }
      _showError(errorMessage);
    } catch (e) {
      _showError("Sistem bağlantı hatası. Lütfen tekrar deneyiniz.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/servixa_logo_full.png',
                  width: MediaQuery.of(context).size.width * 0.60,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.precision_manufacturing_rounded,
                      size: 60,
                      color: Colors.black),
                ),
                const SizedBox(height: 12),
                const Text(
                  "SİSTEM GİRİŞ PANELİ",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 48),
                _buildLightIndustrialTextField(
                  controller: _emailController,
                  hint: "E-POSTA ADRESİ",
                  icon: Icons.alternate_email_rounded,
                  type: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                _buildLightIndustrialTextField(
                  controller: _passwordController,
                  hint: "GÜVENLİK ŞİFRESİ",
                  icon: Icons.lock_person_rounded,
                  isPassword: true,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      // Şifre sıfırlama akışı buraya eklenebilir
                    },
                    child: const Text(
                      "Şifremi Unuttum?",
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 65,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: const Color(0xFFCCFF00),
                      elevation: 10,
                      shadowColor: Colors.black.withValues(alpha: 0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.black, width: 1),
                      ),
                    ),
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 4,
                              color: Color(0xFFCCFF00),
                            ),
                          )
                        : const Text(
                            "SİSTEME BAĞLAN",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Henüz kayıtlı değil misiniz?",
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (c) => const RegisterScreen()),
                      ),
                      child: const Text(
                        "Kayıt Ol",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLightIndustrialTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType type = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: type,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(icon, color: const Color(0xFFCCFF00), size: 22),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        ),
      ),
    );
  }
}
