import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../dashboard/screens/client_dashboard.dart';
import '../../dashboard/screens/provider_dashboard.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _selectedRole = 'client';
  bool _isLoading = false;
  bool _isAgreed = false;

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

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      _showError("Sayfa açılamadı: $url");
    }
  }

  // PROFESYONEL VALİDASYON MOTORU ✅
  Future<void> _handleRegister() async {
    final String name = _nameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    // 1. Boş Alan Kontrolü
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showError("Lütfen tüm alanları doldurunuz.");
      return;
    }

    // 2. Gelişmiş E-posta Format Kontrolü ✅
    final bool emailValid = RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email);
    if (!emailValid) {
      _showError("Geçerli bir kurumsal e-posta formatı giriniz.");
      return;
    }

    // 3. Şifre Karmaşıklığı Kontrolü (8 karakter, Büyük Harf, Rakam) ✅
    final bool passwordStrong =
        RegExp(r'^(?=.*[A-Z])(?=.*[0-9]).{8,}$').hasMatch(password);
    if (!passwordStrong) {
      _showError(
          "Şifreniz en az 8 karakter olmalı, en az bir büyük harf ve bir rakam içermelidir.");
      return;
    }

    // 4. KVKK Onay Kontrolü
    if (!_isAgreed) {
      _showError("Lütfen kullanım koşullarını onaylayınız.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProv = Provider.of<AuthProvider>(context, listen: false);
      final jobProv = Provider.of<JobProvider>(context, listen: false);

      UserCredential userCredential =
          await authProv.auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final newUser = UserModel(
        id: userCredential.user!.uid,
        fullName: name,
        email: email,
        phone: "",
        role: _selectedRole == 'client' ? UserRole.client : UserRole.provider,
        completedJobsCount: 0,
        rating: 0.0,
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
        ...newUser.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'isApproved': _selectedRole == 'client',
        'globalAccess': true,
        'agreedToTerms': true,
      });

      await authProv.loadCurrentUser();

      if (!mounted) return;

      final currentLoadedUser = authProv.currentUser;
      if (currentLoadedUser != null) {
        jobProv.initializeJobs(currentLoadedUser);

        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (context, anim, anim2) =>
                currentLoadedUser.role == UserRole.client
                    ? const ClientDashboard()
                    : const ProviderDashboard(),
            transitionsBuilder: (context, anim, anim2, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      String msg = "Kayıt başarısız.";
      if (e.code == 'email-already-in-use') msg = "Bu e-posta zaten kayıtlı.";
      if (e.code == 'invalid-email') msg = "E-posta adresi geçersiz.";
      _showError(msg);
    } catch (e) {
      _showError("Bağlantı hatası oluştu.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "YENİ SİSTEM KAYDI",
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "ServiXa'ya Katıl",
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                  letterSpacing: -1),
            ),
            const SizedBox(height: 8),
            const Text(
              "Endüstriyel ağın profesyonel üyesi olun.",
              style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 14,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 40),
            const Text(
              "ÜYELİK TİPİ SEÇİNİZ",
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _roleCard("MÜŞTERİ", Icons.business_center_rounded, 'client'),
                const SizedBox(width: 16),
                _roleCard("SERVİS", Icons.precision_manufacturing_rounded,
                    'provider'),
              ],
            ),
            const SizedBox(height: 40),
            _buildLightIndustrialTextField(
              controller: _nameController,
              hint: "AD SOYAD",
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 16),
            _buildLightIndustrialTextField(
              controller: _emailController,
              hint: "E-POSTA ADRESİ",
              icon: Icons.alternate_email_rounded,
              type: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            _buildLightIndustrialTextField(
              controller: _passwordController,
              hint: "GÜVENLİ ŞİFRE",
              icon: Icons.lock_person_rounded,
              isPassword: true,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                SizedBox(
                  height: 24,
                  width: 24,
                  child: Checkbox(
                    value: _isAgreed,
                    activeColor: const Color(0xFFCCFF00),
                    checkColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4)),
                    onChanged: (val) =>
                        setState(() => _isAgreed = val ?? false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                      children: [
                        TextSpan(
                          text: "Kullanım Koşulları",
                          style: const TextStyle(
                              decoration: TextDecoration.underline,
                              color: Colors.black),
                          recognizer: TapGestureRecognizer()
                            ..onTap =
                                () => _launchURL("https://servixa.com/terms"),
                        ),
                        const TextSpan(text: " ve "),
                        TextSpan(
                          text: "Gizlilik Politikası",
                          style: const TextStyle(
                              decoration: TextDecoration.underline,
                              color: Colors.black),
                          recognizer: TapGestureRecognizer()
                            ..onTap =
                                () => _launchURL("https://servixa.com/privacy"),
                        ),
                        const TextSpan(text: "'nı okudum, onaylıyorum."),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 65,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFCCFF00),
                  foregroundColor: Colors.black,
                  elevation: 10,
                  shadowColor: Colors.black.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.black, width: 1.5)),
                ),
                onPressed: _isLoading ? null : _handleRegister,
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 4, color: Colors.black))
                    : const Text(
                        "KAYDI TAMAMLA",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Zaten bir hesabınız var mı? Giriş Yapın",
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleCard(String title, IconData icon, String role) {
    bool isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            color: isSelected ? Colors.black : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: isSelected
                    ? const Color(0xFFCCFF00)
                    : const Color(0xFFE2E8F0),
                width: 2),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 15,
                    offset: const Offset(0, 8))
            ],
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: isSelected
                      ? const Color(0xFFCCFF00)
                      : const Color(0xFF94A3B8),
                  size: 32),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: isSelected ? Colors.white : const Color(0xFF94A3B8)),
              ),
            ],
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
            color: Colors.black.withValues(alpha: 0.02),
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
            color: Colors.black, fontSize: 16, fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 15,
              fontWeight: FontWeight.w600),
          prefixIcon: Icon(icon, color: const Color(0xFFCCFF00), size: 22),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        ),
      ),
    );
  }
}
