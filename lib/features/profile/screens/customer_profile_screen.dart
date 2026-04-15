import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../auth/screens/login_screen.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final jobProvider = Provider.of<JobProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(
          backgroundColor: Color(0xFFF8FAFC),
          body: Center(
              child: CircularProgressIndicator(
                  color: Colors.black, backgroundColor: Color(0xFFCCFF00))));
    }

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "MÜŞTERİ PANELİ",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          _buildLightProfileHeader(user),
          const SizedBox(height: 32),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                      offset: Offset(0, -5))
                ],
              ),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
                children: [
                  _sectionTitle("ÜYELİK BİLGİLERİ"),
                  _buildLightInfoTile(
                      "Ad Soyad", user.fullName, Icons.person_outline_rounded),
                  _buildLightInfoTile(
                      "İletişim", user.phone, Icons.phone_android_rounded),
                  _buildLightInfoTile("Konum", user.location ?? "Belirtilmedi",
                      Icons.location_on_outlined),
                  const SizedBox(height: 32),
                  _sectionTitle("DESTEK VE YASAL"),
                  _buildLightActionTile(
                      context,
                      "Yardım Merkezi",
                      "Teknik destek ve SSS",
                      Icons.help_outline_rounded,
                      () {}),
                  _buildLightActionTile(
                      context,
                      "Yasal Belgeler",
                      "Kullanım koşulları ve gizlilik",
                      Icons.gavel_rounded,
                      () {}),
                  const SizedBox(height: 48),
                  _buildLogoutButton(context, authProvider, jobProvider),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightProfileHeader(UserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 2)),
            child: CircleAvatar(
              radius: 38,
              backgroundColor: const Color(0xFFF1F5F9),
              backgroundImage: user.profileImageUrl != null
                  ? NetworkImage(user.profileImageUrl!)
                  : null,
              child: user.profileImageUrl == null
                  ? const Icon(Icons.business_rounded,
                      color: Colors.black, size: 32)
                  : null,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        letterSpacing: -0.5)),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(6)),
                  child: const Text("ONAYLI HESAP",
                      style: TextStyle(
                          color: Color(0xFFCCFF00),
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(title,
          style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 10,
              color: Color(0xFF94A3B8),
              letterSpacing: 2)),
    );
  }

  Widget _buildLightInfoTile(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5)),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF64748B), size: 22),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 9,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLightActionTile(BuildContext context, String title, String sub,
      IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5)),
        tileColor: Colors.white,
        leading: Icon(icon, color: Colors.black, size: 24),
        title: Text(title,
            style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: 14)),
        subtitle: Text(sub,
            style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 11,
                fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            color: Color(0xFFCBD5E1), size: 14),
      ),
    );
  }

  Widget _buildLogoutButton(
      BuildContext context, AuthProvider auth, JobProvider job) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _showLogoutDialog(context, auth, job),
        icon: const Icon(Icons.power_settings_new_rounded, size: 18),
        label: const Text("SİSTEM OTURUMUNU KAPAT",
            style: TextStyle(
                fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.redAccent,
          side: const BorderSide(color: Colors.redAccent, width: 2),
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  void _showLogoutDialog(
      BuildContext context, AuthProvider auth, JobProvider job) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Colors.black, width: 2)),
        title: const Text("Sistem Çıkışı",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
        content: const Text(
            "Güvenli çıkış yapmak ve oturumu sonlandırmak istediğinize emin misiniz?",
            style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İPTAL",
                  style: TextStyle(
                      color: Color(0xFF94A3B8), fontWeight: FontWeight.bold))),
          TextButton(
            onPressed: () async {
              job.clearData();
              await auth.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (c) => const LoginScreen()),
                    (route) => false);
              }
            },
            child: const Text("GÜVENLİ ÇIKIŞ",
                style: TextStyle(
                    color: Colors.redAccent, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}
