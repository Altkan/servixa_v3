import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'provider_offer_detail.dart';

class PendingOffersListScreen extends StatelessWidget {
  final bool isRejected;
  const PendingOffersListScreen({super.key, this.isRejected = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          isRejected ? "REDDEDİLEN İŞLER" : "ONAY BEKLEYEN TEKLİFLER",
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              color: AppTheme.primaryBlack),
        ),
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
      ),
      body: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
        itemCount: isRejected ? 2 : 3,
        itemBuilder: (context, index) {
          final int jobNumber = 1024 + index;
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
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProviderOfferDetailScreen(
                      customerName: "Altan Bey",
                      offeredPrice: 2100.0,
                      jobDescription: "CNC Makine Arıza Onarımı",
                      isReadOnly: true,
                      isRejected: isRejected,
                    ),
                  ),
                );
              },
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlack,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isRejected
                      ? Icons.block_flipped
                      : Icons.history_toggle_off_rounded,
                  color: isRejected ? Colors.redAccent : Colors.orangeAccent,
                  size: 20,
                ),
              ),
              title: Text(
                "İŞ EMRİ #$jobNumber",
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    letterSpacing: -0.5,
                    color: AppTheme.primaryBlack),
              ),
              subtitle: const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  "Bursa / Nilüfer - Revizyon Süreci",
                  style: TextStyle(
                    color: AppTheme.slateGrey,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppTheme.borderGrey,
              ),
            ),
          );
        },
      ),
    );
  }
}
