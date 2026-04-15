import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/job_provider.dart';
import '../../../core/models/job_model.dart';
import '../../jobs/screens/customer_job_tracking_screen.dart';

class CustomerConfirmedJobsScreen extends StatelessWidget {
  const CustomerConfirmedJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();

    // FİLTRE: Aktif operasyonel süreçteki işler
    final activeJobs = jobProvider.allJobs
        .where((j) =>
            j.status == JobStatus.paymentReceived ||
            j.status == JobStatus.ongoing ||
            j.status == JobStatus.reportSent)
        .toList();

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "AKTİF OPERASYONLAR",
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
          const SizedBox(height: 16),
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
              child: activeJobs.isEmpty
                  ? _buildLightEmptyState()
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 100),
                      itemCount: activeJobs.length,
                      itemBuilder: (context, index) =>
                          _buildLightJobMonitorCard(context, activeJobs[index]),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightJobMonitorCard(BuildContext context, JobModel job) {
    // Statü Mantığı
    String statusLabel;
    Color statusColor;
    IconData statusIcon;

    if (job.status == JobStatus.paymentReceived) {
      statusLabel = "GÜVENLİ ÖDEME ONAYLANDI";
      statusColor = Colors.orangeAccent;
      statusIcon = Icons.lock_clock_rounded;
    } else if (job.status == JobStatus.reportSent) {
      statusLabel = "İŞLEM TAMAM: RAPORU İNCELEYİN";
      statusColor = Colors.blueAccent;
      statusIcon = Icons.assignment_late_rounded;
    } else {
      statusLabel = "TEKNİK SERVİS DEVAM EDİYOR";
      statusColor = AppTheme.neonGreen;
      statusIcon = Icons.precision_manufacturing_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderGrey, width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: InkWell(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (c) => CustomerJobTrackingScreen(jobId: job.id))),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                        color: AppTheme.primaryBlack, shape: BoxShape.circle),
                    child: Icon(statusIcon, color: statusColor, size: 18),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(statusLabel,
                            style: TextStyle(
                                color: statusColor == AppTheme.neonGreen
                                    ? const Color(0xFF10B981)
                                    : statusColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5)),
                        const SizedBox(height: 4),
                        Text(job.title.toUpperCase(),
                            style: const TextStyle(
                                color: AppTheme.primaryBlack,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                letterSpacing: -0.2)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      color: AppTheme.borderGrey, size: 14),
                ],
              ),
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(color: AppTheme.borderGrey, height: 1)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _infoBit("KONUM", job.location.toUpperCase()),
                  _infoBit("SÜREÇ SORUMLUSU", "ONAYLI UZMAN"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBit(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppTheme.slateGrey,
                fontSize: 8,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: AppTheme.primaryBlack,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _buildLightEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 80, color: AppTheme.borderGrey),
          SizedBox(height: 24),
          Text(
            "AKTİF OPERASYON YOK",
            style: TextStyle(
                color: AppTheme.slateGrey,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 2),
          ),
          SizedBox(height: 8),
          Text(
            "Onaylanan işlerin süreci burada mühürlenir.",
            style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 11,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
