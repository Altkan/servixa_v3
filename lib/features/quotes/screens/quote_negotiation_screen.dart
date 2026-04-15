import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../payments/screens/payment_screen.dart';
import 'create_quote_screen.dart';

class QuoteNegotiationScreen extends StatelessWidget {
  final String jobId;
  final bool isProvider;

  const QuoteNegotiationScreen({
    super.key,
    required this.jobId,
    required this.isProvider,
  });

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();
    final authProvider = context.watch<AuthProvider>();

    return StreamBuilder<DocumentSnapshot>(
      stream:
          FirebaseFirestore.instance.collection('jobs').doc(jobId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
              backgroundColor: Color(0xFFF8FAFC),
              body: Center(
                  child: CircularProgressIndicator(
                      color: Colors.black,
                      backgroundColor: Color(0xFFCCFF00))));
        }

        final jobData = snapshot.data!.data() as Map<String, dynamic>;
        final currentJob = JobModel.fromMap(jobData);
        final QuoteModel? quote = currentJob.activeQuote;

        return Scaffold(
          // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              "TEKLİF VE MUTABAKAT",
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  color: Colors.black),
            ),
            centerTitle: true,
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          body: quote == null
              ? const Center(
                  child: Text("Teklif verisi bulunamadı.",
                      style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.bold)))
              : Column(
                  children: [
                    _buildGlobalStatusBanner(quote, currentJob.status),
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
                              _buildLightQuoteSummaryCard(
                                  quote, currentJob.title),
                              const SizedBox(height: 32),
                              _buildLightLegalNotice(),
                              const SizedBox(height: 100), // BottomSheet alanı
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
          bottomSheet: quote != null
              ? _buildDynamicActionArea(
                  context, quote, jobProvider, authProvider, currentJob.status)
              : null,
        );
      },
    );
  }

  Widget _buildGlobalStatusBanner(QuoteModel quote, JobStatus jobStatus) {
    Color color;
    String text;
    bool isLive = false;

    if (jobStatus != JobStatus.pending &&
        jobStatus != JobStatus.paymentReceived) {
      color = const Color(0xFFCCFF00);
      text = "GÜVENLİ ÖDEME AKTİF";
      isLive = true;
    } else if (quote.status == "ONAYLANDI") {
      color = const Color(0xFFCCFF00);
      text = "TEKLİF ONAYLANDI";
    } else if (quote.status == "REDDEDİLDİ") {
      color = Colors.redAccent;
      text = "TEKLİF REDDEDİLDİ";
    } else {
      String myRole = isProvider ? "USTA" : "MUSTERI";
      bool sentByMe = (quote.senderRole == myRole);
      color = sentByMe ? Colors.blueAccent : Colors.orangeAccent;
      text = sentByMe ? "YANIT BEKLENİYOR" : "ONAYINIZ BEKLENİYOR";
    }

    return Container(
      width: double.infinity,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLive)
            const Icon(Icons.shield_rounded, color: Color(0xFFCCFF00), size: 16)
          else
            Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Text(text,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  letterSpacing: 2)),
        ],
      ),
    );
  }

  Widget _buildLightQuoteSummaryCard(QuoteModel quote, String title) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("TOPLAM BEDEL",
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 14)),
              Text("${quote.price} ₺",
                  style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 32,
                      letterSpacing: -1)),
            ],
          ),
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Divider(color: Color(0xFFF1F5F9), height: 1)),
          _dataPoint(Icons.calendar_today_rounded, "BAŞLANGIÇ TARİHİ",
              quote.startDate),
          _dataPoint(Icons.timer_rounded, "TAHMİNİ TESLİMAT", quote.endDate),
          _dataPoint(
              Icons.description_rounded, "İŞİN KAPSAMI", quote.description),
          if (quote.note?.isNotEmpty ?? false)
            _dataPoint(Icons.sticky_note_2_rounded, "UZMAN NOTU", quote.note!),
        ],
      ),
    );
  }

  Widget _dataPoint(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF64748B)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightLegalNotice() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0))),
      child: const Row(
        children: [
          Icon(Icons.gpp_good_rounded, color: Colors.black26, size: 24),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              "Ödemeler, işin tamamlandığı her iki tarafça onaylanana kadar güvenli havuz hesabında bekletilir.",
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

  Widget _buildDynamicActionArea(BuildContext context, QuoteModel quote,
      JobProvider provider, AuthProvider auth, JobStatus status) {
    if (status != JobStatus.pending && status != JobStatus.paymentReceived) {
      return _bottomSheetWrapper(const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, color: Color(0xFFCCFF00), size: 40),
          SizedBox(height: 12),
          Text("GÜVENLİ ÖDEME DOĞRULANDI",
              style: TextStyle(
                  color: Color(0xFFCCFF00),
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 1.5)),
        ],
      ));
    }

    if (quote.status == "ONAYLANDI") {
      return _bottomSheetWrapper(isProvider
          ? const Text("MÜŞTERİ ÖDEMESİ BEKLENİYOR",
              style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  fontSize: 12))
          : SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFCCFF00),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.black, width: 2))),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (c) =>
                            PaymentScreen(amount: quote.price, jobId: jobId))),
                child: const Text("GÜVENLİ ÖDEME ADIMINA GEÇ",
                    style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ));
    }

    String myActualRole = isProvider ? "USTA" : "MUSTERI";
    bool isMyTurn = (quote.senderRole != myActualRole);

    if (isMyTurn) {
      return _bottomSheetWrapper(Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                  child: SizedBox(
                height: 55,
                child: OutlinedButton(
                  onPressed: () {
                    provider.updateQuoteStatus(
                        jobId, "REDDEDİLDİ", auth.currentUser!.role);
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent, width: 2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: const Text("REDDET",
                      style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w900)),
                ),
              )),
              const SizedBox(width: 12),
              Expanded(
                  child: SizedBox(
                height: 55,
                child: OutlinedButton(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (c) => CreateQuoteScreen(
                              isProvider: isProvider, jobId: jobId))),
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white, width: 2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: const Text("REVİZE ET",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w900)),
                ),
              )),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFCCFF00),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.black, width: 2))),
              onPressed: () => provider.updateQuoteStatus(
                  jobId, "ONAYLANDI", auth.currentUser!.role),
              child: const Text("TEKLİFİ ONAYLA",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            ),
          ),
        ],
      ));
    }

    return _bottomSheetWrapper(const Text("KARŞI TARAFIN YANITI BEKLENİYOR",
        style: TextStyle(
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            fontSize: 11)));
  }

  Widget _bottomSheetWrapper(Widget child) {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24), topRight: Radius.circular(24)),
      ),
      child: child,
    );
  }
}
