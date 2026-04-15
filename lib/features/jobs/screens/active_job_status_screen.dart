import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../reports/screens/service_report_screen.dart';

class ActiveJobStatusScreen extends StatefulWidget {
  final String? jobId;
  const ActiveJobStatusScreen({super.key, this.jobId});

  @override
  State<ActiveJobStatusScreen> createState() => _ActiveJobStatusScreenState();
}

class _ActiveJobStatusScreenState extends State<ActiveJobStatusScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.jobId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        if (authProvider.currentUser != null) {
          context.read<JobProvider>().markJobAsViewed(
                widget.jobId!,
                authProvider.currentUser!,
              );
        }
      });
    }
  }

  int _getStepFromStatus(JobStatus status) {
    switch (status) {
      case JobStatus.paymentReceived:
        return 1;
      case JobStatus.ongoing:
        return 2;
      case JobStatus.reportSent:
        return 3;
      case JobStatus.completed:
        return 4;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);

    return StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('jobs')
            .doc(widget.jobId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Scaffold(
                backgroundColor: Color(0xFFF8FAFC),
                body: Center(
                    child: CircularProgressIndicator(
                        color: Colors.black,
                        backgroundColor: Color(0xFFCCFF00))));
          }

          final currentJob =
              JobModel.fromMap(snapshot.data!.data() as Map<String, dynamic>);
          final int currentStep = _getStepFromStatus(currentJob.status);

          return Scaffold(
            // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
            backgroundColor: const Color(0xFFF8FAFC),
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
              title: const Text(
                "İŞ AKIŞ YÖNETİMİ",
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
                _buildLightJobBriefCard(currentJob),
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
                    child: _buildLightTimeline(currentStep),
                  ),
                ),
                _buildLightActionButton(currentJob, jobProvider),
              ],
            ),
          );
        });
  }

  Widget _buildLightJobBriefCard(JobModel job) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.title.toUpperCase(),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        letterSpacing: -0.5,
                        color: Colors.black)),
                const SizedBox(height: 4),
                Text(job.customerName,
                    style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
                color: Colors.black, borderRadius: BorderRadius.circular(10)),
            child: Text("${job.price.toStringAsFixed(0)} ₺",
                style: const TextStyle(
                    color: Color(0xFFCCFF00),
                    fontWeight: FontWeight.w900,
                    fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildLightTimeline(int currentStep) {
    final List<Map<String, dynamic>> stepsData = [
      {"title": "İŞ EMRİ ONAYLANDI", "sub": "Ödeme ServiXa güvenli havuzunda."},
      {"title": "HAZIRLIK BAŞLADI", "sub": "Servis öncesi teknik kontroller."},
      {"title": "SERVİS DEVAM EDİYOR", "sub": "Aktif saha müdahale aşaması."},
      {"title": "RAPOR İLETİLDİ", "sub": "İş sonu müşteri onayı bekleniyor."},
    ];

    return ListView.builder(
      itemCount: stepsData.length,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 20),
      itemBuilder: (context, index) {
        bool isDone = index < currentStep;
        bool isActive = index == currentStep;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isDone
                        ? const Color(0xFFCCFF00)
                        : (isActive ? Colors.black : const Color(0xFFF1F5F9)),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: isDone
                            ? Colors.black
                            : (isActive
                                ? Colors.black
                                : const Color(0xFFE2E8F0)),
                        width: 2),
                  ),
                  child: Icon(
                    isDone
                        ? Icons.check_rounded
                        : (isActive ? Icons.engineering_rounded : Icons.circle),
                    size: 16,
                    color: isDone
                        ? Colors.black
                        : (isActive
                            ? const Color(0xFFCCFF00)
                            : const Color(0xFFCBD5E1)),
                  ),
                ),
                if (index != stepsData.length - 1)
                  Container(
                      width: 2.5,
                      height: 50,
                      color: isDone
                          ? const Color(0xFFCCFF00)
                          : const Color(0xFFF1F5F9)),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stepsData[index]["title"],
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          letterSpacing: 0.5,
                          color: index <= currentStep
                              ? Colors.black
                              : const Color(0xFFCBD5E1))),
                  const SizedBox(height: 4),
                  Text(stepsData[index]["sub"],
                      style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openReportScreen(String jobId) async {
    final bool? reportSent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (c) => ServiceReportScreen(jobId: jobId)),
    );

    if (reportSent == true && mounted) {
      context.read<JobProvider>().updateStatus(jobId, JobStatus.reportSent);
    }
  }

  Widget _buildLightActionButton(JobModel currentJob, JobProvider jobProvider) {
    String text = "";
    Color btnColor = const Color(0xFFCCFF00);
    Color textColor = Colors.black;
    VoidCallback? action;

    if (currentJob.status == JobStatus.paymentReceived) {
      text = "SERVİSE BAŞLA";
      action = () => jobProvider.updateStatus(currentJob.id, JobStatus.ongoing);
    } else if (currentJob.status == JobStatus.ongoing) {
      text = "İŞİ TAMAMLA VE RAPORLA";
      action = () => _showCompletionDialog(currentJob.id);
    } else if (currentJob.status == JobStatus.reportSent) {
      text = "MÜŞTERİ ONAYI BEKLENİYOR...";
      btnColor = const Color(0xFFF1F5F9);
      textColor = const Color(0xFF94A3B8);
    } else if (currentJob.status == JobStatus.completed) {
      text = "İŞ TAMAMLANDI - GERİ DÖN";
      btnColor = Colors.black;
      textColor = const Color(0xFFCCFF00);
      action = () => Navigator.pop(context);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      color: Colors.white,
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
                      : BorderSide.none)),
          onPressed: action,
          child: Text(text,
              style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  fontSize: 13)),
        ),
      ),
    );
  }

  void _showCompletionDialog(String jobId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Colors.black, width: 2)),
        title: const Text("SERVİS TAMAMLANDI MI?",
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: 16)),
        content: const Text(
            "Teknik raporlama ve görsel kanıt aşamasına geçilecektir. Devam edilsin mi?",
            style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("HAYIR",
                  style: TextStyle(
                      color: Color(0xFF94A3B8), fontWeight: FontWeight.bold))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              Navigator.pop(context);
              _openReportScreen(jobId);
            },
            child: const Text("EVET, RAPORLA",
                style: TextStyle(
                    color: Color(0xFFCCFF00), fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}
