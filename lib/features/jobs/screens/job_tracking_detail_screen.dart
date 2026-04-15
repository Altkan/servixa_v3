import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/models/user_model.dart';
import '../../reports/screens/create_service_report_screen.dart';

class JobTrackingDetailScreen extends StatefulWidget {
  final JobModel job;
  const JobTrackingDetailScreen({super.key, required this.job});

  @override
  State<JobTrackingDetailScreen> createState() =>
      _JobTrackingDetailScreenState();
}

class _JobTrackingDetailScreenState extends State<JobTrackingDetailScreen> {
  // Durum Metinleri
  final Map<JobStatus, String> _statusTexts = {
    JobStatus.paymentReceived: "ÖDEME ONAYLANDI VE HAZIRLIK",
    JobStatus.ongoing: "TEKNİK SERVİS DEVAM EDİYOR",
    JobStatus.reportSent: "SERVİS RAPORU ONAY BEKLENİYOR",
    JobStatus.disputed: "UYUŞMAZLIK: İNCELEME ALTINDA",
    JobStatus.completed: "İŞLEM BAŞARIYLA TAMAMLANDI",
  };

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return const Scaffold(
          backgroundColor: Color(0xFFF8FAFC),
          body: Center(
              child: CircularProgressIndicator(
                  color: Colors.black, backgroundColor: Color(0xFFCCFF00))));
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('jobs')
          .doc(widget.job.id)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data?.data() == null) {
          return const Scaffold(
              backgroundColor: Color(0xFFF8FAFC),
              body: Center(
                  child: CircularProgressIndicator(
                      color: Colors.black,
                      backgroundColor: Color(0xFFCCFF00))));
        }

        final currentJob =
            JobModel.fromMap(snapshot.data!.data() as Map<String, dynamic>);
        bool isDisputed = currentJob.status == JobStatus.disputed;

        return Scaffold(
          // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            title: const Text(
              "OPERASYON KONTROL",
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
              const SizedBox(height: 16),
              _buildLightHeader(currentJob),
              if (isDisputed) _buildLightDisputeBanner(),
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
                        const Text(
                          "İŞLEYİŞ SÜRECİ",
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 2),
                        ),
                        const SizedBox(height: 32),
                        _buildLightStatusItem(
                            JobStatus.paymentReceived, currentJob.status),
                        _buildLightStatusLine(currentJob.status,
                            JobStatus.paymentReceived, false),
                        _buildLightStatusItem(
                            JobStatus.ongoing, currentJob.status),
                        _buildLightStatusLine(
                            currentJob.status, JobStatus.ongoing, false),
                        _buildLightStatusItem(
                            JobStatus.reportSent, currentJob.status),
                        if (isDisputed) ...[
                          _buildLightStatusLine(
                              currentJob.status, JobStatus.reportSent, true),
                          _buildLightStatusItem(
                              JobStatus.disputed, currentJob.status),
                        ],
                        _buildLightStatusLine(
                            currentJob.status,
                            isDisputed
                                ? JobStatus.disputed
                                : JobStatus.reportSent,
                            false),
                        _buildLightStatusItem(
                            JobStatus.completed, currentJob.status),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
              if (currentUser.role == UserRole.provider)
                _buildLightMainActionArea(currentJob, jobProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLightStatusItem(JobStatus itemStatus, JobStatus currentStatus) {
    bool isPast = currentStatus.index > itemStatus.index;
    bool isCurrent = currentStatus == itemStatus;
    Color color =
        (isPast || isCurrent) ? Colors.black : const Color(0xFFE2E8F0);
    if (itemStatus == JobStatus.disputed) color = Colors.redAccent;

    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isCurrent ? color : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: isPast
              ? Icon(Icons.check_rounded,
                  size: 16,
                  color: color == Colors.redAccent
                      ? Colors.redAccent
                      : const Color(0xFFCCFF00))
              : (isCurrent
                  ? Icon(Icons.bolt_rounded,
                      size: 16,
                      color: color == Colors.redAccent
                          ? Colors.white
                          : const Color(0xFFCCFF00))
                  : null),
        ),
        const SizedBox(width: 16),
        Text(
          _statusTexts[itemStatus] ?? "",
          style: TextStyle(
              fontSize: 12,
              fontWeight:
                  (isCurrent || isPast) ? FontWeight.w900 : FontWeight.w700,
              color: (isCurrent || isPast)
                  ? Colors.black
                  : const Color(0xFFCBD5E1),
              letterSpacing: 0.5),
        ),
      ],
    );
  }

  Widget _buildLightStatusLine(
      JobStatus currentStatus, JobStatus lineAfterStatus, bool isRed) {
    bool isHighlighted = currentStatus.index > lineAfterStatus.index;
    return Container(
      margin: const EdgeInsets.only(left: 13),
      height: 32,
      width: 2.5,
      color: isHighlighted
          ? (isRed ? Colors.redAccent : Colors.black)
          : const Color(0xFFF1F5F9),
    );
  }

  Widget _buildLightMainActionArea(JobModel job, JobProvider provider) {
    String label = "İŞLEM BEKLENİYOR";
    VoidCallback? onPressed;
    Color btnColor = const Color(0xFFF1F5F9);
    Color textColor = const Color(0xFF94A3B8);

    if (job.status == JobStatus.paymentReceived) {
      label = "İŞE BAŞLA";
      btnColor = const Color(0xFFCCFF00);
      textColor = Colors.black;
      onPressed = () => provider.updateStatus(job.id, JobStatus.ongoing);
    } else if (job.status == JobStatus.ongoing) {
      label = "SERVİS RAPORU GÖNDER";
      btnColor = Colors.black;
      textColor = const Color(0xFFCCFF00);
      onPressed = () => _showReportPrompt(job.id);
    } else if (job.status == JobStatus.reportSent) {
      label = "MÜŞTERİ ONAYI BEKLENİYOR";
    } else if (job.status == JobStatus.completed) {
      label = "İŞLEM TAMAMLANDI";
      btnColor = const Color(0xFFF8FAFC);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 64,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: btnColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: btnColor == const Color(0xFFCCFF00)
                    ? const BorderSide(color: Colors.black, width: 2)
                    : BorderSide.none),
          ),
          onPressed: onPressed,
          child: Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  fontSize: 13,
                  color: textColor)),
        ),
      ),
    );
  }

  Widget _buildLightDisputeBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: Colors.redAccent.withValues(alpha: 0.3), width: 1.5),
      ),
      child: const Row(
        children: [
          Icon(Icons.gavel_rounded, color: Colors.redAccent, size: 22),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              "Müşteri servis raporuna itiraz etti. ServiXa hakem heyeti süreci inceliyor.",
              style: TextStyle(
                  fontSize: 11,
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w800,
                  height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportPrompt(String jobId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Colors.black, width: 2)),
        title: const Text("İŞLEM TAMAMLANDI MI?",
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: 16)),
        content: const Text(
            "Teknik rapor oluşturma ve görsel kanıt aşamasına yönlendirileceksiniz.",
            style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İPTAL",
                  style: TextStyle(
                      color: Color(0xFF94A3B8), fontWeight: FontWeight.bold))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (c) => CreateServiceReportScreen(jobId: jobId)));
            },
            child: const Text("RAPORU HAZIRLA",
                style: TextStyle(
                    color: Color(0xFFCCFF00), fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  Widget _buildLightHeader(JobModel job) {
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
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.precision_manufacturing_rounded,
                  color: Colors.black, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.title.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          letterSpacing: -0.5)),
                  const SizedBox(height: 4),
                  Text("MÜŞTERİ: ${job.customerName.toUpperCase()}",
                      style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
