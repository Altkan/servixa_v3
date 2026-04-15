import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/job_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/job_model.dart';

class PaymentScreen extends StatefulWidget {
  final String amount;
  final String jobId;

  const PaymentScreen({
    super.key,
    required this.amount,
    required this.jobId,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isProcessing = false;
  final _cardNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  void dispose() {
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _handlePayment(BuildContext context, double totalAmount) async {
    if (_cardNumberController.text.isEmpty || _cvvController.text.isEmpty) {
      _showWarning("Lütfen kredi kartı bilgilerini eksiksiz giriniz.");
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final jobProvider = Provider.of<JobProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Güvenli Ödeme Simülasyonu
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      await jobProvider.updateStatus(widget.jobId, JobStatus.paymentReceived);
      await authProvider.loadCurrentUser();

      setState(() => _isProcessing = false);
      _showSuccessDialog(context);
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showWarning("Ödeme işlemi başarısız: $e");
      }
    }
  }

  void _showWarning(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w900)),
      backgroundColor: Colors.redAccent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    double basePrice = double.tryParse(
            widget.amount.replaceAll('.', '').replaceAll(',', '.')) ??
        0.0;
    double commission = basePrice * 0.03;
    double totalPayable = basePrice + commission;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "GÜVENLİ ÖDEME",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          _buildLightSecurityBadge(),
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
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLightInvoiceCard(basePrice, commission, totalPayable),
                    const SizedBox(height: 40),
                    _sectionHeader("KART BİLGİLERİ"),
                    const SizedBox(height: 16),
                    _buildLightCreditCardForm(),
                    const SizedBox(height: 40),
                    _buildLightLegalNotice(),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildLightActionArea(totalPayable),
    );
  }

  Widget _buildLightSecurityBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline_rounded, size: 14, color: Colors.black),
          SizedBox(width: 8),
          Text(
            "256-BIT ŞİFRELİ · GÜVENLİ ÖDEME ALTYAPISI",
            style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildLightInvoiceCard(double price, double commission, double total) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)
        ],
      ),
      child: Column(
        children: [
          _lightInvoiceRow("Hizmet Bedeli", price),
          const SizedBox(height: 12),
          _lightInvoiceRow("Platform Hizmet Payı (%3)", commission),
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Divider(color: Color(0xFFF1F5F9), height: 1)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("TOPLAM TUTAR",
                  style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                      letterSpacing: 1)),
              Text("${total.toStringAsFixed(2)} ₺",
                  style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 28,
                      letterSpacing: -1)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lightInvoiceRow(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        Text("${value.toStringAsFixed(2)} ₺",
            style: const TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontWeight: FontWeight.w900)),
      ],
    );
  }

  Widget _buildLightCreditCardForm() {
    return Column(
      children: [
        _buildLightField(
            _cardNameController, "Kart Üzerindeki İsim", Icons.person_rounded),
        const SizedBox(height: 16),
        _buildLightField(
            _cardNumberController, "Kart Numarası", Icons.credit_card_rounded,
            isNumeric: true),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
                child: _buildLightField(
                    _expiryController, "AA/YY", Icons.calendar_today_rounded,
                    isNumeric: true)),
            const SizedBox(width: 16),
            Expanded(
                child: _buildLightField(
                    _cvvController, "CVV", Icons.security_rounded,
                    isNumeric: true)),
          ],
        ),
      ],
    );
  }

  Widget _buildLightField(
      TextEditingController controller, String hint, IconData icon,
      {bool isNumeric = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFCBD5E1)),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF94A3B8)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.black, width: 1.5)),
      ),
    );
  }

  Widget _buildLightLegalNotice() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: Color(0xFF94A3B8), size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Ödemeniz ServiXa Güvenli Havuz sisteminde bekletilecek ve hizmet onayı sonrası uzmana aktarılacaktır.",
              style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11,
                  height: 1.5,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // --- KRİTİK DÜZELTME: BURADAKİ RENK ÇAKIŞMASI GİDERİLDİ --- ✅
  Widget _buildLightActionArea(double total) {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      // color: Colors.white, // BURASI HATALIYDI, SİLDİM!
      decoration: const BoxDecoration(
        color: Colors.white, // RENK ARTIK BURADA
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 64,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFCCFF00),
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Colors.black, width: 2))),
          onPressed:
              _isProcessing ? null : () => _handlePayment(context, total),
          child: _isProcessing
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                      color: Colors.black, strokeWidth: 2))
              : const Text("ÖDEMEYİ ONAYLA VE BAŞLAT",
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      color: Colors.black)),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 10,
                color: Color(0xFF94A3B8),
                letterSpacing: 2)),
      );

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: Colors.black, width: 2)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_rounded,
                color: Color(0xFFCCFF00), size: 80),
            const SizedBox(height: 24),
            const Text("ÖDEME ONAYLANDI",
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: Colors.black,
                    letterSpacing: 1)),
            const SizedBox(height: 12),
            const Text(
                "Ödemeniz başarıyla alındı. Endüstriyel servis süreci resmi olarak başlatılmıştır.",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16))),
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text("KONTROL PANELİNE DÖN",
                    style: TextStyle(
                        color: Color(0xFFCCFF00), fontWeight: FontWeight.w900)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
