import 'package:flutter/material.dart';

class AppColors {
  // --- ENDÜSTRİYEL AYDINLIK ZEMİN --- ✅
  // Eski Nardo Gri (0xFFD1D5DB) söküldü, yerine ferah Off-White döşendi.
  static const Color background = Color(0xFFF8FAFC);
  static const Color cardWhite = Colors.white;

  // --- ANA RENK (TAM SİYAH) --- ✅
  // Aydınlık modda en sert kontrastı sağlayan saf siyah mühür.
  static const Color primaryAntrasit = Colors.black;

  // --- NEON YEŞİL --- ✅
  // "Sistem Aktif" ve "Vurgu" noktaları için vazgeçilmez tonumuz.
  static const Color neonGreen = Color(0xFFCCFF00);
  static const Color deepNeonGreen = Color(0xFFA3CC00);

  // --- TEKNİK GRİ KATMANLARI (YENİ) --- ✅
  // Çerçeveler, pasif ikonlar ve teknik döküman ciddiyeti için.
  static const Color borderGray = Color(0xFFE2E8F0); // İnce Safir Çerçeve
  static const Color steelGray = Color(0xFF94A3B8); // Pasif İkon/Etiket
  static const Color slateGray = Color(0xFF64748B); // Detay Yazı Grisi

  // --- METİN RENKLERİ --- ✅
  static const Color textPrimary =
      Colors.black; // Ana başlıklar mermi gibi siyah
  static const Color textSecondary =
      Color(0xFF475569); // Okunaklı Slate ikincil yazı

  // --- DURUM RENKLERİ --- ✅
  static const Color error = Color(0xFFEF4444); // Arıza / Hata Sinyali
  static const Color success = Color(0xFF10B981); // Operasyon Tamamlandı
}
