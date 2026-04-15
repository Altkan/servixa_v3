import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/job_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class JobHistoryDetailScreen extends StatelessWidget {
  final Map<String, dynamic> jobData;
  final bool isProviderView;

  const JobHistoryDetailScreen({
    super.key,
    required this.jobData,
    required this.isProviderView,
  });

  @override
  Widget build(BuildContext context) {
    final String jobId = jobData['id']?.toString() ?? "";

    if (jobId.isEmpty) {
      return Scaffold(
        backgroundColor: AppTheme.offWhite,
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: const Center(
            child: Text("Hata: İş kimliği geçersiz.",
                style: TextStyle(
                    color: AppTheme.slateGrey, fontWeight: FontWeight.bold))),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          "İŞ VE ÖDEME RAPORU",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: AppTheme.primaryBlack),
        ),
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('jobs')
            .doc(jobId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
                    color: AppTheme.primaryBlack,
                    backgroundColor: AppTheme.neonGreen));
          }

          if (!snapshot.hasData || snapshot.data?.data() == null) {
            return const Center(
                child: Text("İş verisi bulunamadı.",
                    style: TextStyle(
                        color: AppTheme.slateGrey,
                        fontWeight: FontWeight.bold)));
          }

          try {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            final job = JobModel.fromMap(data);

            return Column(
              children: [
                _buildLightHeader(job),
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
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLightFinancialSummary(job),
                          const SizedBox(height: 32),
                          _buildLightWorkDetails(job),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          } catch (e) {
            return Center(
                child: Text("Veri İşleme Hatası: $e",
                    style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)));
          }
        },
      ),
    );
  }

  Widget _buildLightHeader(JobModel job) {
    String shortId = job.id;
    if (shortId.length > 8) shortId = shortId.substring(0, 8);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlack,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.verified_rounded,
                color: AppTheme.neonGreen, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    (job.title.isEmpty ? "BAŞLIKSIZ OPERASYON" : job.title)
                        .toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppTheme.primaryBlack,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        letterSpacing: -0.5)),
                const SizedBox(height: 2),
                Text("İŞ REFERANS NO: #${shortId.toUpperCase()}",
                    style: const TextStyle(
                        color: AppTheme.slateGrey,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightFinancialSummary(JobModel job) {
    double commission = job.price * 0.03;
    double finalResult =
        isProviderView ? (job.price - commission) : (job.price + commission);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 12),
          child: Text("MALİ DÖKÜM VE MUTABAKAT",
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  color: AppTheme.slateGrey,
                  letterSpacing: 2)),
        ),
        Container(
          padding: const EdgeInsets.all(24),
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
          child: Column(
            children: [
              _priceRow("Anlaşılan Servis Bedeli", job.price),
              const SizedBox(height: 14),
              _priceRow(
                isProviderView
                    ? "ServiXa Hizmet Payı (%3)"
                    : "ServiXa Hizmet Bedeli (+%3)",
                commission,
                isNegative: isProviderView,
                isPositive: !isProviderView,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(color: AppTheme.borderGrey, height: 1),
              ),
              _priceRow(
                isProviderView ? "NET HAKEDİŞİNİZ" : "TOPLAM TUTAR",
                finalResult,
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLightWorkDetails(JobModel job) {
    String formattedDate = "Tarih Belirtilmedi";
    try {
      formattedDate = DateFormat('dd MMMM yyyy', 'tr_TR').format(job.date);
    } catch (_) {
      try {
        formattedDate = DateFormat('dd.MM.yyyy').format(job.date);
      } catch (__) {}
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 12),
          child: Text("OPERASYONEL DETAYLAR",
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  color: AppTheme.slateGrey,
                  letterSpacing: 2)),
        ),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.borderGrey, width: 1.5),
          ),
          child: Column(
            children: [
              _detailRow(
                  Icons.person_pin_rounded,
                  isProviderView ? "MÜŞTERİ" : "UZMAN TEKNİSYEN",
                  isProviderView ? job.customerName : job.providerName),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(color: AppTheme.borderGrey, height: 1),
              ),
              _detailRow(Icons.calendar_today_rounded, "TAMAMLANMA TARİHİ",
                  formattedDate),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(color: AppTheme.borderGrey, height: 1),
              ),
              _detailRow(Icons.location_on_rounded, "SERVİS KONUMU",
                  job.location.isEmpty ? "KONUM BİLGİSİ YOK" : job.location),
            ],
          ),
        ),
      ],
    );
  }

  Widget _priceRow(String label, double value,
      {bool isTotal = false,
      bool isNegative = false,
      bool isPositive = false}) {
    String prefix = "";
    if (isNegative) prefix = "-";
    if (isPositive) prefix = "+";

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: isTotal ? 12 : 11,
                fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
                color: isTotal ? AppTheme.primaryBlack : AppTheme.slateGrey)),
        Text("$prefix${value.toStringAsFixed(2)} ₺",
            style: TextStyle(
                fontSize: isTotal ? 20 : 13,
                fontWeight: FontWeight.w900,
                color: isTotal
                    ? (isProviderView
                        ? AppTheme.neonGreen
                        : AppTheme.primaryBlack)
                    : (isNegative
                        ? Colors.redAccent
                        : (isPositive
                            ? const Color(0xFF10B981)
                            : AppTheme.primaryBlack)))),
      ],
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: AppTheme.offWhite,
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 18, color: AppTheme.primaryBlack),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 8,
                      color: AppTheme.slateGrey,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1)),
              const SizedBox(height: 2),
              Text(value.toUpperCase(),
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.primaryBlack,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2)),
            ],
          ),
        ),
      ],
    );
  }
}
