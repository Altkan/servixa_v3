import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'pending_offers_list_screen.dart';
import '../../chat/screens/chat_list_screen.dart';

class ProviderManagementScreen extends StatelessWidget {
  const ProviderManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "İŞ YÖNETİM MERKEZİ",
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
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
        children: [
          _buildLightFolderTile(
              context,
              "ONAY BEKLEYENLER",
              "Müşteri incelemesindeki teklifleriniz",
              Colors.orangeAccent,
              Icons.hourglass_empty_rounded,
              const PendingOffersListScreen(isRejected: false)),
          _buildLightFolderTile(
              context,
              "ONAYLANAN SÜREÇLER",
              "Mutabakat sağlanan aktif görüşmeler",
              AppTheme.neonGreen,
              Icons.check_circle_outline_rounded,
              const ChatListScreen(isClientView: false)),
          _buildLightFolderTile(
              context,
              "REDDEDİLEN TEKLİFLER",
              "Arşive kaldırılan olumsuz dönüşler",
              Colors.redAccent,
              Icons.cancel_outlined,
              const PendingOffersListScreen(isRejected: true)),
        ],
      ),
    );
  }

  Widget _buildLightFolderTile(BuildContext context, String title, String sub,
      Color color, IconData icon, Widget dest) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderGrey, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (context) => dest)),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlack,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
              letterSpacing: 0.5,
              color: AppTheme.primaryBlack),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            sub,
            style: const TextStyle(
              color: AppTheme.slateGrey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppTheme.borderGrey,
          size: 24,
        ),
      ),
    );
  }
}
