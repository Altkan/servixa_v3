import 'package:flutter/material.dart';
// GEREKSİZ IMPORT KALDIRILDI: app_colors.dart ✅
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: TERTEMİZ FERAH ZEMİN --- ✅
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // --- MARKA LOGOSU --- ✅
              Image.asset(
                'assets/images/servixa_logo_full.png',
                width: MediaQuery.of(context).size.width * 0.8,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 24),

              // --- ANA SLOGAN (TAM SİYAH VE NET) --- ✅
              const Text(
                "ENDÜSTRİYEL SERVİS AĞI",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black, // Aydınlık zeminde tam siyah mühür
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),

              const Spacer(flex: 3),

              // --- AKSİYON ALANI (NEON VURGULU AYDINLIK TASARIM) --- ✅

              // 1. GİRİŞ YAP BUTONU (Neon Yeşil Gövde, Siyah Yazı)
              SizedBox(
                width: double.infinity,
                height: 65,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFFCCFF00), // Vurucu Nokta: Neon Yeşil
                    foregroundColor: Colors.black,
                    elevation: 10,
                    // HATA GİDERİLDİ: withOpacity -> withValues ✅
                    shadowColor: Colors.black.withValues(alpha: 0.15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                          color: Colors.black,
                          width: 1.5), // Siyah çerçeve netliği
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LoginScreen()),
                    );
                  },
                  child: const Text(
                    "SİSTEME GİRİŞ YAP",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 2. KAYDOL BUTONU (Tam Siyah Gövde, Neon Yeşil Yazı)
              SizedBox(
                width: double.infinity,
                height: 65,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black, // Siyah gövde ciddiyeti
                    foregroundColor: const Color(0xFFCCFF00), // Neon Yeşil yazı
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const RegisterScreen()),
                    );
                  },
                  child: const Text(
                    "YENİ HESAP OLUŞTUR",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 1),

              // --- ALT BİLGİ (ENDÜSTRİYEL KOYU GRİ) --- ✅
              const Text(
                "SECURED · VERIFIED · PROFESSIONAL",
                style: TextStyle(
                  color: Color(0xFF94A3B8), // Slate gri teknik yazı
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.5,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
