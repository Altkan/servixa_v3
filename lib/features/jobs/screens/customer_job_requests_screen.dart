import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/user_model.dart';
import '../../profile/screens/provider_profile_screen.dart';

class CustomerJobRequestsScreen extends StatelessWidget {
  const CustomerJobRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Statik Teknik Uzman Verileri
    final List<UserModel> providers = [
      UserModel(
        id: "p_101",
        fullName: "Ahmet Usta",
        email: "ahmet@mail.com",
        phone: "0500",
        role: UserRole.provider,
        specialty: "CNC UZMANI",
        rating: 4.9,
      ),
      UserModel(
        id: "p_102",
        fullName: "Mehmet Usta",
        email: "mehmet@mail.com",
        phone: "0501",
        role: UserRole.provider,
        specialty: "HİDROLİK SİSTEMLER",
        rating: 4.7,
      ),
    ];

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "İLGİ GÖSTEREN USTALAR",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: AppTheme.primaryBlack),
        ),
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
      ),
      body: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
        itemCount: providers.length,
        itemBuilder: (context, index) {
          final usta = providers[index];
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
                context,
                MaterialPageRoute(
                  builder: (c) => ProviderProfileScreen(
                    isMasked: true,
                    user: usta,
                  ),
                ),
              ),
              leading: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: AppTheme.primaryBlack, width: 1.5)),
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: AppTheme.offWhite,
                  child: Text(
                    usta.fullName[0].toUpperCase(),
                    style: const TextStyle(
                        color: AppTheme.primaryBlack,
                        fontWeight: FontWeight.w900,
                        fontSize: 18),
                  ),
                ),
              ),
              title: Text(
                usta.fullName.toUpperCase(),
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    letterSpacing: -0.5,
                    color: AppTheme.primaryBlack),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      usta.specialty ?? "TEKNİK UZMAN",
                      style: const TextStyle(
                        color: AppTheme.slateGrey,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      "İLAN: MAKİNE SERVİS TALEBİ",
                      style: TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlack,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppTheme.neonGreen, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      usta.rating.toString(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
