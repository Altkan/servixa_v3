import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/user_model.dart';
import '../profile/provider_edit_profile_screen.dart'; // Düzenleme ekranına referans

class ProviderPreviewScreen extends StatelessWidget {
  final UserModel provider;
  final bool isCustomerSide;

  const ProviderPreviewScreen(
      {super.key, required this.provider, this.isCustomerSide = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Usta CV Önizleme",
            style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primaryAntrasit,
      ),
      body: Stack(
        children: [
          // Edit ekranını ReadOnly modunda çağırarak tasarım tutarlılığı sağlıyoruz
          ProviderEditProfileScreen(
            user: provider,
            isReadOnly: true,
          ),

          if (isCustomerSide)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildActionBottomBar(context),
            ),
        ],
      ),
    );
  }

  Widget _buildActionBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -5),
          )
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.deepNeonGreen,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12))),
        onPressed: () {
          // Onaylama ve Chat başlatma mantığı
        },
        child: const Text("USTAYI ONAYLA VE MESAJLAŞ",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
