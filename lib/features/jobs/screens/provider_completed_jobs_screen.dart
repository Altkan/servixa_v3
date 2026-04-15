import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/job_model.dart';

class ProviderCompletedJobDetailScreen extends StatelessWidget {
  final JobModel job;

  const ProviderCompletedJobDetailScreen({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final String agreedPrice = job.activeQuote?.price ?? job.price.toString();

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "İŞ MUTABAKAT RAPORU",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLightStatusHeader(),
            const SizedBox(height: 32),
            _sectionTitle("İS ÖZET BİLGİLERİ"),
            _buildLightInfoCard([
              _summaryRow(
                  "İş Numarası", "#${job.id.substring(0, 8).toUpperCase()}"),
              _summaryRow(
                  "Başlangıç Tarihi",
                  job.activeQuote?.startDate ??
                      DateFormat('dd.MM.yyyy').format(job.date)),
              _summaryRow("Tamamlanma Tarihi",
                  job.activeQuote?.endDate ?? "TAMAMLANDI"),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: Color(0xFFF1F5F9), height: 1),
              ),
              _summaryRow("Anlaşılan Tutar", "$agreedPrice ₺"),
              _summaryRow("Net Kazancınız", "$agreedPrice ₺",
                  isHighlight: true),
            ]),
            const SizedBox(height: 32),
            _sectionTitle("ONAYLI SERVİS RAPORU"),
            _buildLightReportContent(job.description),
            const SizedBox(height: 48),
            _buildLightDownloadButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLightStatusHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFCCFF00), width: 2),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)
          ]),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.verified_rounded, color: Colors.black, size: 20),
          SizedBox(width: 12),
          Text(
            "MÜŞTERİ MUTABAKATI SAĞLANDI",
            style: TextStyle(
                fontWeight: FontWeight.w900,
                color: Colors.black,
                fontSize: 11,
                letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 12, left: 4),
        child: Text(
          title,
          style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Color(0xFF94A3B8),
              fontSize: 10,
              letterSpacing: 2),
        ),
      );

  Widget _buildLightInfoCard(List<Widget> children) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5)),
        child: Column(children: children),
      );

  Widget _summaryRow(String label, String value, {bool isHighlight = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
            if (isHighlight)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(6)),
                child: Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFCCFF00),
                        fontSize: 13)),
              )
            else
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                      fontSize: 13)),
          ],
        ),
      );

  Widget _buildLightReportContent(String description) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5)),
        child: Text(
          description.isNotEmpty
              ? description
              : "Rapor detayları mühürlenmiş ve onaylanmıştır.",
          style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              height: 1.6,
              fontWeight: FontWeight.w600),
        ),
      );

  Widget _buildLightDownloadButton() {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16))),
        onPressed: () {},
        icon: const Icon(Icons.picture_as_pdf_rounded,
            color: Color(0xFFCCFF00), size: 20),
        label: const Text(
          "RAPORU PDF OLARAK İNDİR",
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 1),
        ),
      ),
    );
  }
}
