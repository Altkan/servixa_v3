import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ChatAgreementDialog extends StatelessWidget {
  final bool isRevision; // Yeni teklif mi yoksa revize mi?
  const ChatAgreementDialog({super.key, this.isRevision = false});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // --- ENDÜSTRİYEL AYDINLIK: MODERN DİYALOG --- ✅
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlack,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isRevision
                  ? Icons.edit_document
                  : Icons.assignment_turned_in_rounded,
              color: AppTheme.neonGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              isRevision ? "TEKLİFİ REVİZE ET" : "İŞ ANLAŞMASI OLUŞTUR",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
                color: AppTheme.primaryBlack,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLightField(Icons.payments_rounded, "ÜCRET (₺)", "Örn: 2.750"),
            _buildLightField(
                Icons.calendar_today_rounded, "İŞ TARİHİ", "Örn: 10.04.2026"),
            _buildLightField(Icons.timer_rounded, "TAHMİNİ SÜRE", "Örn: 2 Gün"),
            _buildLightField(
              Icons.note_add_rounded,
              "NOTLAR",
              "Parça değişimi dahil edildi...",
              maxLines: 3,
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      actions: [
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "İPTAL",
                  style: TextStyle(
                    color: AppTheme.slateGrey,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlack,
                  foregroundColor: AppTheme.neonGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppTheme.primaryBlack,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      content: Text(
                        isRevision
                            ? "TEKLİF REVİZE EDİLEREK GÖNDERİLDİ ✅"
                            : "TEKLİF BAŞARIYLA GÖNDERİLDİ ✅",
                        style: const TextStyle(
                          color: AppTheme.neonGreen,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                },
                child: Text(
                  isRevision ? "REVİZE ET" : "GÖNDER",
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, letterSpacing: 1),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLightField(IconData icon, String label, String hint,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        maxLines: maxLines,
        style: const TextStyle(
            color: AppTheme.primaryBlack,
            fontWeight: FontWeight.w700,
            fontSize: 14),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 18, color: AppTheme.slateGrey),
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: AppTheme.offWhite,
          labelStyle: const TextStyle(
              color: AppTheme.slateGrey,
              fontWeight: FontWeight.w900,
              fontSize: 10),
          hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
          contentPadding: const EdgeInsets.all(16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppTheme.borderGrey, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppTheme.primaryBlack, width: 2),
          ),
        ),
      ),
    );
  }
}
