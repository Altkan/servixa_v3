import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../payments/screens/payment_screen.dart';
import '../../quotes/screens/create_quote_screen.dart';

class ChatDetailScreen extends StatelessWidget {
  final String jobId;
  final String userName;
  final bool isProvider;

  const ChatDetailScreen({
    super.key,
    required this.jobId,
    required this.userName,
    required this.isProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          userName.toUpperCase(),
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              color: AppTheme.primaryBlack),
        ),
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
      ),
      body: Column(
        children: [
          _buildLightActionHeader(context),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              children: [
                // HATA GİDERİLDİ: Artık context gönderiyoruz ✅
                _buildLightMessageBubble(
                    context,
                    "Merhaba, ilanınızla yakından ilgileniyorum. Teknik kapasitemiz bu iş için uygundur.",
                    false),
                _buildLightMessageBubble(context,
                    "Detayları ve fiyatı mutabakata bağlayabilir miyiz?", true),
              ],
            ),
          ),
          _buildLightMessageInput(),
        ],
      ),
    );
  }

  Widget _buildLightActionHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border:
            Border(bottom: BorderSide(color: AppTheme.borderGrey, width: 1.5)),
      ),
      child: Row(
        children: [
          _actionBtn(context, "TEKLİF YÖNETİMİ", Icons.edit_document, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (c) => CreateQuoteScreen(
                  isProvider: isProvider,
                  jobId: jobId,
                ),
              ),
            );
          }),
          const SizedBox(width: 12),
          _actionBtn(context, "ÖDEME ADIMI", Icons.payments_rounded, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (c) => PaymentScreen(
                  amount: "12500",
                  jobId: jobId,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _actionBtn(
      BuildContext context, String label, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.offWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderGrey),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: AppTheme.primaryBlack),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    color: AppTheme.primaryBlack),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLightMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.borderGrey, width: 1.5)),
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppTheme.offWhite,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
                icon: const Icon(Icons.add_a_photo_rounded,
                    color: AppTheme.slateGrey, size: 20),
                onPressed: () {}),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlack),
              decoration: InputDecoration(
                hintText: "Teknik detay yazın...",
                hintStyle:
                    const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
                filled: true,
                fillColor: AppTheme.offWhite,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: const BorderSide(color: AppTheme.borderGrey)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: const BorderSide(
                        color: AppTheme.primaryBlack, width: 1.5)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.primaryBlack,
            child:
                Icon(Icons.send_rounded, color: AppTheme.neonGreen, size: 20),
          ),
        ],
      ),
    );
  }

  // --- KRİTİK DÜZELTME: 'context' parametre olarak eklendi --- ✅
  Widget _buildLightMessageBubble(
      BuildContext context, String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? AppTheme.primaryBlack : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isMe ? 20 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 20),
          ),
          border: isMe ? null : Border.all(color: AppTheme.borderGrey),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isMe ? AppTheme.neonGreen : AppTheme.primaryBlack,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}
