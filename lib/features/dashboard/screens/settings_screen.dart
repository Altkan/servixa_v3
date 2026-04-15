import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../auth/screens/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool pushNotifications = true;
  bool emailNotifications = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          "AYARLAR VE YAPILANDIRMA",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: AppTheme.primaryBlack),
        ),
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          _sectionHeader("BİLDİRİM TERCİHLERİ"),
          _buildLightSwitchTile(
            "Anlık Bildirimler",
            "Yeni ilan ve tekliflerde anlık uyarı al",
            pushNotifications,
            (val) => setState(() => pushNotifications = val),
          ),
          _buildLightSwitchTile(
            "E-Posta Bildirimleri",
            "Servis raporlarını ve özetleri e-posta ile al",
            emailNotifications,
            (val) => setState(() => emailNotifications = val),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Divider(color: AppTheme.borderGrey, height: 1),
          ),
          _sectionHeader("HESAP GÜVENLİĞİ"),
          _settingsTile(
              Icons.lock_reset_rounded,
              "Şifremi Sıfırla (E-posta ile)",
              () => _handlePasswordReset(authProvider)),
          _settingsTile(Icons.admin_panel_settings_rounded,
              "Kullanım Verileri ve Gizlilik", () {}),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Divider(color: AppTheme.borderGrey, height: 1),
          ),
          _sectionHeader("DESTEK VE HUKUK"),
          _settingsTile(
              Icons.support_agent_rounded, "Yardım ve Destek Merkezi", () {}),
          _settingsTile(Icons.assignment_rounded, "Kullanım Koşulları", () {}),
          _settingsTile(Icons.security_rounded, "Gizlilik Politikası", () {}),
          const SizedBox(height: 64),
          _buildDeleteAccountButton(authProvider),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.slateGrey,
          fontWeight: FontWeight.w900,
          fontSize: 10,
          letterSpacing: 2.5,
        ),
      ),
    );
  }

  Widget _buildLightSwitchTile(
      String title, String sub, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SwitchListTile(
        activeTrackColor: AppTheme.primaryBlack,
        activeThumbColor: AppTheme.neonGreen,
        inactiveTrackColor: const Color(0xFFE2E8F0),
        inactiveThumbColor: Colors.white,
        title: Text(title,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryBlack)),
        subtitle: Text(sub,
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.slateGrey)),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _settingsTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.offWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderGrey),
        ),
        child: Icon(icon, color: AppTheme.primaryBlack, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryBlack)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded,
          size: 14, color: AppTheme.borderGrey),
      onTap: onTap,
    );
  }

  Widget _buildDeleteAccountButton(AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const Text(
            "Hesabınızı sildiğinizde tüm operasyonel verileriniz ve hakediş geçmişiniz kalıcı olarak kaldırılır.",
            textAlign: TextAlign.center,
            style: TextStyle(
                color: AppTheme.slateGrey,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.4),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.redAccent, width: 2),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () => _showDeleteConfirmation(auth),
              child: const Text(
                "HESABI KALICI OLARAK SİL",
                style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handlePasswordReset(AuthProvider auth) async {
    final userEmail = auth.currentUser?.email;
    if (userEmail == null) return;

    try {
      await auth.auth.sendPasswordResetEmail(email: userEmail);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.primaryBlack,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: const Text("ŞİFRE SIFIRLAMA BAĞLANTISI GÖNDERİLDİ ✅",
                style: TextStyle(
                    color: AppTheme.neonGreen,
                    fontWeight: FontWeight.w900,
                    fontSize: 11)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              backgroundColor: Colors.redAccent,
              content: Text(
                  "HATA: E-posta gönderilemedi. Lütfen tekrar deneyin.",
                  style: TextStyle(fontWeight: FontWeight.bold))),
        );
      }
    }
  }

  void _showDeleteConfirmation(AuthProvider auth) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: AppTheme.primaryBlack, width: 2)),
        title: const Text("HESAP SİLME ONAYI",
            style: TextStyle(
                color: AppTheme.primaryBlack,
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 1)),
        content: const Text(
            "Bu işlem geri alınamaz. Tüm teknik geçmişiniz, ilanlarınız ve profil verileriniz sistemden kalıcı olarak temizlenecektir.",
            style: TextStyle(
                color: AppTheme.slateGrey,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İPTAL",
                style: TextStyle(
                    color: AppTheme.slateGrey, fontWeight: FontWeight.w900)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              Navigator.pop(context);
              await _performDeleteAccount(auth);
            },
            child: const Text("HESABI SİL",
                style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  Future<void> _performDeleteAccount(AuthProvider auth) async {
    try {
      await auth.auth.currentUser?.delete();
      await auth.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (c) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppTheme.primaryBlack,
            content: Text(
                "GÜVENLİK PROTOKOLÜ: Hesabı silmek için son 5 dakika içinde giriş yapmış olmanız gerekir.",
                style: TextStyle(
                    color: AppTheme.neonGreen, fontWeight: FontWeight.bold)),
          ),
        );
      }
    }
  }
}
