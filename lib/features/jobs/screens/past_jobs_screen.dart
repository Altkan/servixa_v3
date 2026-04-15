import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/job_provider.dart';
import '../../../core/models/job_model.dart';

class PastJobsScreen extends StatelessWidget {
  const PastJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Hafızadaki tamamlanmış işleri çekiyoruz
    final completedJobs = Provider.of<JobProvider>(context)
        .allJobs
        .where((j) => j.status == JobStatus.completed)
        .toList();

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "GEÇMİŞ SERVİS İŞLERİM",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: completedJobs.isEmpty
          ? _buildLightEmptyState()
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
              itemCount: completedJobs.length,
              itemBuilder: (context, index) {
                final job = completedJobs[index];
                return _buildLightPastJobCard(job);
              },
            ),
    );
  }

  Widget _buildLightEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off_rounded,
              size: 80, color: Color(0xFFE2E8F0)),
          SizedBox(height: 24),
          Text(
            "HENÜZ KAYIT BULUNMUYOR",
            style: TextStyle(
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 2),
          ),
          SizedBox(height: 8),
          Text(
            "Tamamlanan işleriniz burada arşivlenir.",
            style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 11,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildLightPastJobCard(JobModel job) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 15,
              offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 1.5)),
                  child: const CircleAvatar(
                    radius: 22,
                    backgroundColor: Color(0xFFF1F5F9),
                    child: Icon(Icons.check_rounded,
                        color: Colors.black, size: 20),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title.toUpperCase(),
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            letterSpacing: -0.5,
                            color: Colors.black),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${DateFormat('dd.MM.yyyy').format(job.date)} | ${job.sector.toUpperCase()}",
                        style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 10,
                            fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    "${job.price} ₺",
                    style: const TextStyle(
                        color: Color(0xFFCCFF00),
                        fontWeight: FontWeight.w900,
                        fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.verified_rounded,
                        color: Color(0xFFCCFF00), size: 14),
                    SizedBox(width: 6),
                    Text(
                      "İŞLEM MÜHÜRLENDİ",
                      style: TextStyle(
                          color: Color(0xFF10B981),
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0))),
                  child: const Row(
                    children: [
                      Text("DETAY",
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: Colors.black)),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 8, color: Colors.black),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
