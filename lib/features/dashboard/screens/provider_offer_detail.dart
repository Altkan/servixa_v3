import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ProviderOfferDetailScreen extends StatelessWidget {
  final String customerName;
  final double offeredPrice;
  final String jobDescription;
  final bool isReadOnly;
  final bool isRejected;

  const ProviderOfferDetailScreen({
    super.key,
    required this.customerName,
    required this.offeredPrice,
    required this.jobDescription,
    this.isReadOnly = false,
    this.isRejected = false,
  });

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
          "İLAN DETAY RAPORU",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: AppTheme.primaryBlack),
        ),
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel("MÜŞTERİ BİLGİSİ"),
                  _buildLightDetailCard(
                    Icons.person_pin_rounded,
                    customerName.toUpperCase(),
                    "Bursa / Nilüfer - Fabrika Sahası",
                  ),
                  const SizedBox(height: 24),
                  _buildSectionLabel("HİZMET VE ARIZA DETAYI"),
                  _buildLightDetailCard(
                    Icons.precision_manufacturing_rounded,
                    "MEKANİK TEKNİK SERVİS",
                    jobDescription,
                  ),
                  const SizedBox(height: 32),
                  _buildSectionLabel("FİNANSAL TEKLİF DURUMU"),
                  _buildLightPricePanel(),

                  // --- DURUM MÜHÜRLERİ --- ✅
                  if (isReadOnly) ...[
                    const SizedBox(height: 32),
                    isRejected ? _buildRejectedBanner() : _buildPendingBanner(),
                  ]
                ],
              ),
            ),
          ),

          // --- AKSİYON ŞALTERİ --- ✅
          if (!isReadOnly)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("TEKLİFİ ONAYLA VE BAŞLAT"),
                ),
              ),
            )
        ],
      ),
    );
  }

  Widget _buildLightPricePanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlack,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 15,
              offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        children: [
          const Text(
            "TOPLAM TEKLİF TUTARI",
            style: TextStyle(
                color: Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 2),
          ),
          const SizedBox(height: 12),
          Text(
            "${offeredPrice.toStringAsFixed(2)} ₺",
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: AppTheme.neonGreen,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRejectedBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: Colors.redAccent.withValues(alpha: 0.3), width: 1.5),
      ),
      child: const Row(
        children: [
          Icon(Icons.report_gmailerrorred_rounded,
              color: Colors.redAccent, size: 24),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              "TEKLİF REDDEDİLDİ: Bu ilan arşive kaldırılmıştır.",
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orangeAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: Colors.orangeAccent.withValues(alpha: 0.3), width: 1.5),
      ),
      child: const Row(
        children: [
          Icon(Icons.hourglass_bottom_rounded,
              color: Colors.orangeAccent, size: 24),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              "ONAY BEKLİYOR: Müşteri incelemesi devam ediyor.",
              style: TextStyle(
                color: Colors.orangeAccent,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          color: AppTheme.slateGrey,
        ),
      ),
    );
  }

  Widget _buildLightDetailCard(IconData icon, String title, String sub) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderGrey, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.offWhite,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryBlack, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: AppTheme.primaryBlack),
                ),
                const SizedBox(height: 4),
                Text(
                  sub,
                  style: const TextStyle(
                      color: AppTheme.slateGrey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
