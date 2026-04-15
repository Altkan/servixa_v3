import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/models/job_model.dart';
import 'job_history_detail_screen.dart';
import '../../reports/screens/service_report_review_screen.dart';

class JobHistoryScreen extends StatelessWidget {
  final bool isProviderView;
  const JobHistoryScreen({super.key, required this.isProviderView});

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();
    final List<JobModel> completedJobs = jobProvider.allJobs
        .where((j) => j.status == JobStatus.completed)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          isProviderView ? "TAMAMLANAN SERVİSLERİM" : "GEÇMİŞ SERVİS ARŞİVİ",
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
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
              child: completedJobs.isEmpty
                  ? _buildLightEmptyState()
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 100),
                      itemCount: completedJobs.length,
                      itemBuilder: (context, index) =>
                          _buildLightHistoryCard(context, completedJobs[index]),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightHistoryCard(BuildContext context, JobModel job) {
    final bool alreadyRated = (job.toMap()['isRated'] == true);

    String formattedDate;
    try {
      formattedDate = DateFormat('dd.MM.yyyy', 'tr_TR').format(job.date);
    } catch (e) {
      formattedDate = DateFormat('dd.MM.yyyy').format(job.date);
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
            builder: (c) => JobHistoryDetailScreen(
              jobData: {"id": job.id},
              isProviderView: isProviderView,
            ),
          ),
        ),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.offWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderGrey),
                    ),
                    child: const Icon(Icons.inventory_rounded,
                        color: AppTheme.primaryBlack, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(job.title.toUpperCase(),
                            style: const TextStyle(
                                color: AppTheme.primaryBlack,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                letterSpacing: -0.5)),
                        const SizedBox(height: 4),
                        Text("TAMAMLANMA: $formattedDate",
                            style: const TextStyle(
                                fontSize: 9,
                                color: AppTheme.slateGrey,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 14, color: AppTheme.borderGrey),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(color: AppTheme.borderGrey, height: 1),
              ),
              Row(
                children: [
                  Expanded(
                    child: _actionBtn(
                      "TEKNİK RAPOR",
                      Icons.description_rounded,
                      AppTheme.offWhite,
                      AppTheme.primaryBlack,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) =>
                              ServiceReportReviewScreen(jobId: job.id),
                        ),
                      ),
                    ),
                  ),
                  if (!isProviderView) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: _actionBtn(
                        alreadyRated ? "PUANLANDI" : "DEĞERLENDİR",
                        alreadyRated
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        alreadyRated
                            ? AppTheme.offWhite
                            : AppTheme.primaryBlack,
                        alreadyRated ? AppTheme.slateGrey : AppTheme.neonGreen,
                        alreadyRated
                            ? null
                            : () => _showLightRatingSheet(context, job),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionBtn(String label, IconData icon, Color bgColor, Color textColor,
      VoidCallback? onTap) {
    return SizedBox(
      height: 48,
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: bgColor,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                  color: AppTheme.borderGrey, width: onTap == null ? 0.5 : 1)),
        ),
        icon: Icon(icon, size: 16, color: textColor),
        label: Text(label,
            style: TextStyle(
                color: textColor,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 1)),
      ),
    );
  }

  void _showLightRatingSheet(BuildContext context, JobModel job) {
    double selectedStars = 5.0;
    final TextEditingController commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      // HATA GİDERİLDİ: surfaceTintColor parametresi kaldırıldı ✅
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              32, 32, 32, MediaQuery.of(context).viewInsets.bottom + 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppTheme.borderGrey,
                    borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 24),
              const Text("HİZMET KALİTE DEĞERLENDİRMESİ",
                  style: TextStyle(
                      color: AppTheme.primaryBlack,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 1.5)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (index) => IconButton(
                    icon: Icon(
                      index < selectedStars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: index < selectedStars
                          ? Colors.amber
                          : AppTheme.borderGrey,
                      size: 44,
                    ),
                    onPressed: () =>
                        setModalState(() => selectedStars = index + 1.0),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: commentController,
                maxLines: 3,
                style: const TextStyle(
                    color: AppTheme.primaryBlack,
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: "Teknik servis tecrübenizi paylaşın...",
                  hintStyle:
                      const TextStyle(color: AppTheme.slateGrey, fontSize: 13),
                  filled: true,
                  fillColor: AppTheme.offWhite,
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.borderGrey)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                          color: AppTheme.primaryBlack, width: 2)),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () async {
                    await context.read<JobProvider>().rateProvider(
                          jobId: job.id,
                          ustaId: job.toMap()['providerId'] ?? "",
                          rating: selectedStars,
                          comment: commentController.text,
                        );
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text("MÜHÜRLE VE GÖNDER"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildLightEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined,
              size: 80, color: AppTheme.borderGrey),
          SizedBox(height: 24),
          Text("ARŞİV KAYDI BULUNMUYOR",
              style: TextStyle(
                  color: AppTheme.slateGrey,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 2)),
          SizedBox(height: 8),
          Text("Tamamlanan operasyonlar burada mühürlenir.",
              style: TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 10,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
