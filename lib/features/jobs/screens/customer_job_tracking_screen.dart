import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/providers/job_provider.dart';
import '../../../core/models/job_model.dart';
import '../../reports/screens/service_report_review_screen.dart';

class CustomerJobTrackingScreen extends StatelessWidget {
  final String jobId;
  const CustomerJobTrackingScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();

    return StreamBuilder<DocumentSnapshot>(
      stream:
          FirebaseFirestore.instance.collection('jobs').doc(jobId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            backgroundColor: Color(0xFFF8FAFC),
            body: Center(
                child: CircularProgressIndicator(
                    color: Colors.black, backgroundColor: Color(0xFFCCFF00))),
          );
        }

        final job =
            JobModel.fromMap(snapshot.data!.data() as Map<String, dynamic>);

        bool isPaymentDone = job.status == JobStatus.paymentReceived ||
            job.status == JobStatus.ongoing ||
            job.status == JobStatus.reportSent ||
            job.status == JobStatus.completed;

        bool isOngoing = job.status == JobStatus.ongoing ||
            job.status == JobStatus.reportSent ||
            job.status == JobStatus.completed;

        bool isReportReady = job.status == JobStatus.reportSent;
        bool isDisputed = job.status == JobStatus.disputed;
        bool isCompleted = job.status == JobStatus.completed;

        return Scaffold(
          // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            centerTitle: true,
            title: const Text("CANLI OPERASYON TAKİBİ",
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    color: Colors.black)),
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          body: Column(
            children: [
              const SizedBox(height: 16),
              _buildLightUstaHeader(job),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 16),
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
                    padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("İŞLEM ADIMLARI",
                            style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                                color: Color(0xFF94A3B8),
                                letterSpacing: 2)),
                        const SizedBox(height: 32),
                        _buildLightStep(
                            "Güvenli ödeme onaylandı, hazırlık başladı",
                            isPaymentDone),
                        _buildLightStep(
                            "Uzman sahada teknik servis veriyor", isOngoing),
                        _buildLightStep(
                            "Servis tamamlandı, teknik rapor sunuldu",
                            isReportReady || isCompleted || isDisputed),
                        if (isDisputed)
                          _buildLightStep(
                              "Rapora itiraz edildi, inceleme sürüyor", true,
                              isError: true),
                        _buildLightStep("İşlem başarıyla mühürlendi ve kapandı",
                            isCompleted),
                        const SizedBox(height: 48),
                        if (isReportReady)
                          _buildLightReportActionButton(context, job.id)
                        else if (isDisputed)
                          _buildLightStatusContainer(
                              Icons.gavel_rounded,
                              Colors.redAccent,
                              "Raporu reddettiniz. ServiXa hakem heyeti süreci inceliyor.")
                        else if (isCompleted)
                          _buildLightStatusContainer(
                              Icons.verified_user_rounded,
                              const Color(0xFF10B981),
                              "İşlem başarıyla tamamlanmıştır. Raporunuzu geçmiş işlerimden görebilirsiniz.")
                        else if (job.status == JobStatus.paymentReceived)
                          _buildLightPreparationStatus(jobProvider, job.id)
                        else
                          _buildLightStatusContainer(
                              Icons.sync_rounded,
                              const Color(0xFF64748B),
                              "Süreç planlandığı gibi ilerliyor. Gelişmeler anlık olarak buraya yansıyacaktır."),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLightUstaHeader(JobModel job) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black, width: 1.5)),
              child: const CircleAvatar(
                  radius: 26,
                  backgroundColor: Color(0xFFF1F5F9),
                  child: Icon(Icons.engineering_rounded,
                      color: Colors.black, size: 24)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      job.providerName.isEmpty
                          ? "ATANMIŞ UZMAN"
                          : job.providerName.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          letterSpacing: -0.5)),
                  const Text("ServiXa Onaylı Saha Personeli",
                      style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const Icon(Icons.verified_rounded,
                color: Color(0xFFCCFF00), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLightStep(String title, bool isDone, {bool isError = false}) {
    // HATALI DEĞİŞKEN KALDIRILDI ✅
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Icon(
              isDone
                  ? (isError
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_rounded)
                  : Icons.radio_button_off_rounded,
              color: isDone
                  ? (isError ? Colors.redAccent : Colors.black)
                  : const Color(0xFFE2E8F0),
              size: 26),
          const SizedBox(width: 16),
          Expanded(
            child: Text(title,
                style: TextStyle(
                    fontWeight: isDone ? FontWeight.w800 : FontWeight.w600,
                    color: isDone ? Colors.black : const Color(0xFFCBD5E1),
                    fontSize: 13,
                    letterSpacing: -0.2)),
          ),
          if (isDone && !isError)
            const Icon(Icons.bolt_rounded, color: Color(0xFFCCFF00), size: 14),
        ],
      ),
    );
  }

  Widget _buildLightPreparationStatus(JobProvider provider, String id) {
    return FutureBuilder<String>(
      future: provider.getJobInteractionStatus(id),
      builder: (context, snapshot) {
        bool isViewed =
            snapshot.data == "BAŞVURULDU" || snapshot.data == "İNCELENDİ";
        return _buildLightStatusContainer(
          isViewed ? Icons.timer_outlined : Icons.visibility_off_outlined,
          isViewed ? const Color(0xFFCCFF00) : Colors.orangeAccent,
          isViewed
              ? "Ödemeniz onaylandı! Usta şu an teknik hazırlıklarını yapıyor. Servis başladığında bildirim alacaksınız."
              : "Ödeme onaylandı! Ustanın iş emrini dijital olarak teyit etmesi bekleniyor...",
        );
      },
    );
  }

  Widget _buildLightStatusContainer(IconData icon, Color color, String text) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)
          ]),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Colors.black, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    height: 1.4)),
          ),
        ],
      ),
    );
  }

  Widget _buildLightReportActionButton(BuildContext context, String id) {
    return Column(
      children: [
        _buildLightStatusContainer(
            Icons.assignment_turned_in_rounded,
            const Color(0xFFCCFF00),
            "Usta işlemi tamamladı ve raporu sundu. Lütfen detayları inceleyip onay veriniz."),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 64,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFCCFF00),
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Colors.black, width: 2))),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (c) => ServiceReportReviewScreen(jobId: id))),
            child: const Text("SERVİS RAPORUNU İNCELE",
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    fontSize: 13)),
          ),
        ),
      ],
    );
  }
}
