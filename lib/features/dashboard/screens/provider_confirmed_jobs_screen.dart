import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/job_provider.dart';
import '../../../core/models/job_model.dart';
import '../../jobs/screens/job_tracking_detail_screen.dart';

class ProviderConfirmedJobsScreen extends StatelessWidget {
  const ProviderConfirmedJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();

    final List<JobModel> activeWorkOrders = jobProvider.allJobs.where((job) {
      return job.status == JobStatus.paymentReceived ||
          job.status == JobStatus.ongoing ||
          job.status == JobStatus.reportSent ||
          job.status == JobStatus.disputed;
    }).toList();

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "AKTİF İŞ EMİRLERİ",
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
              child: activeWorkOrders.isEmpty
                  ? _buildLightEmptyState()
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 100),
                      itemCount: activeWorkOrders.length,
                      itemBuilder: (context, index) => _buildLightWorkOrderCard(
                          context, activeWorkOrders[index]),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightWorkOrderCard(BuildContext context, JobModel job) {
    String statusLabel;
    Color statusColor;
    IconData statusIcon;

    // Durum Mantığı
    switch (job.status) {
      case JobStatus.paymentReceived:
        statusLabel = "ÖDEME ALINDI: BAŞLAYABİLİRSİNİZ";
        statusColor = Colors.orangeAccent;
        statusIcon = Icons.lock_clock_rounded;
        break;
      case JobStatus.reportSent:
        statusLabel = "RAPOR GÖNDERİLDİ: ONAY BEKLİYOR";
        statusColor = Colors.blueAccent;
        statusIcon = Icons.document_scanner_rounded;
        break;
      case JobStatus.disputed:
        statusLabel = "İTİRAZ: İNCELEME ALTINDA";
        statusColor = Colors.redAccent;
        statusIcon = Icons.gavel_rounded;
        break;
      default:
        statusLabel = "SAHA OPERASYONU DEVAM EDİYOR";
        statusColor = const Color(0xFF10B981); // Güvenli Yeşil
        statusIcon = Icons.engineering_rounded;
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
                builder: (c) => JobTrackingDetailScreen(job: job))),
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
                                color: statusColor,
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
                  _infoBit("MÜŞTERİ", job.customerName.toUpperCase()),
                  _infoBit("HAKEDİŞ", "${job.price.toStringAsFixed(0)} ₺",
                      isHighlight: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBit(String label, String value, {bool isHighlight = false}) {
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
        if (isHighlight)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: AppTheme.primaryBlack,
                borderRadius: BorderRadius.circular(8)),
            child: Text(value,
                style: const TextStyle(
                    color: AppTheme.neonGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w900)),
          )
        else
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
          Icon(Icons.assignment_turned_in_outlined,
              size: 80, color: AppTheme.borderGrey),
          SizedBox(height: 24),
          Text(
            "AKTİF İŞ EMRİ YOK",
            style: TextStyle(
                color: AppTheme.slateGrey,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 2),
          ),
          SizedBox(height: 8),
          Text(
            "Onaylanan ve hakedişi güvencede olan işler burada mühürlenir.",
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
