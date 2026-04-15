import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/job_provider.dart';
import '../../../core/models/job_model.dart';

class ServiceReportReviewScreen extends StatelessWidget {
  final String jobId;
  const ServiceReportReviewScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite, // Aydınlık zemin
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          "SERVİS RAPORU İNCELEME",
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
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryBlack));
          }

          final job =
              JobModel.fromMap(snapshot.data!.data() as Map<String, dynamic>);
          final report = job.serviceReport;

          if (report == null) {
            return const Center(
                child: Text("Rapor verileri senkronize ediliyor...",
                    style: TextStyle(
                        color: AppTheme.slateGrey,
                        fontWeight: FontWeight.bold)));
          }

          return Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white, // Beyaz gövde
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32)),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 15,
                          offset: Offset(0, -5))
                    ],
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _reportSection("YAPILAN TEKNİK İŞLEMLER",
                            report.workDone, Icons.engineering_rounded),
                        const SizedBox(height: 24),
                        _reportSection(
                            "DEĞİŞEN ENDÜSTRİYEL PARÇALAR",
                            report.replacedParts.isEmpty
                                ? "Değişen parça bildirilmedi"
                                : report.replacedParts,
                            Icons.settings_input_component_rounded),
                        const SizedBox(height: 32),

                        // --- YENİ EKLENEN TEKNİK TAVSİYELER BÖLÜMÜ --- ✅
                        _reportSection(
                            "TEKNİK TAVSİYELER VE NOTLAR",
                            report.suggestions.isEmpty
                                ? "Uzman tarafından teknik tavsiye eklenmedi."
                                : report.suggestions,
                            Icons.lightbulb_outline_rounded),
                        const SizedBox(height: 32),
                        _buildGalleryHeader("İŞLEM ÖNCESİ GÖRSELLER"),
                        const SizedBox(height: 16),
                        _buildGallery(context, report.beforeImages),
                        const SizedBox(height: 32),
                        _buildGalleryHeader("İŞLEM SONRASI GÖRSELLER"),
                        const SizedBox(height: 16),
                        _buildGallery(context, report.afterImages),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
              if (job.status != JobStatus.completed &&
                  job.status != JobStatus.disputed)
                _buildActionPanel(context, jobId),
            ],
          );
        },
      ),
    );
  }

  Widget _reportSection(String title, String content, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: AppTheme.offWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.borderGrey, width: 1.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: AppTheme.primaryBlack),
            const SizedBox(width: 10),
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                    letterSpacing: 1,
                    color: AppTheme.slateGrey))
          ]),
          const SizedBox(height: 16),
          Text(content,
              style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.primaryBlack,
                  fontWeight: FontWeight.w600,
                  height: 1.6)),
        ],
      ),
    );
  }

  Widget _buildGalleryHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(title,
          style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 10,
              letterSpacing: 1.5,
              color: AppTheme.slateGrey)),
    );
  }

  Widget _buildGallery(BuildContext context, List<String> images) {
    if (images.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.offWhite,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text("Görsel kanıt sunulmadı.",
            style: TextStyle(
                color: AppTheme.slateGrey,
                fontSize: 12,
                fontWeight: FontWeight.bold)),
      );
    }
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: images.length,
        itemBuilder: (context, index) => GestureDetector(
          onTap: () => _showFullImage(context, images[index]),
          child: Container(
            width: 140,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderGrey, width: 2),
              image: DecorationImage(
                  image: NetworkImage(images[index]), fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }

  void _showFullImage(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            InteractiveViewer(child: Center(child: Image.network(url))),
            Positioned(
                top: 40,
                right: 20,
                child: IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.white, size: 30),
                    onPressed: () => Navigator.pop(context))),
          ],
        ),
      ),
    );
  }

  Widget _buildActionPanel(BuildContext context, String jId) {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      decoration: const BoxDecoration(
        color:
            Colors.white, // Renk decoration içinde (Kırmızı ekran koruması ✅)
        border: Border(top: BorderSide(color: AppTheme.borderGrey)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlack,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16))),
              onPressed: () => _confirmApproval(context, jId),
              child: const Text("ONAYLA VE ÖDEMEYİ AKTAR",
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      color: AppTheme.neonGreen)),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => _confirmDispute(context, jId),
            child: const Text("UYUŞMAZLIK BİLDİR / İTİRAZ ET",
                style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 1)),
          )
        ],
      ),
    );
  }

  void _confirmApproval(BuildContext context, String jId) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: AppTheme.primaryBlack, width: 2)),
        title: const Text("İşlemi Onaylıyor musunuz?",
            style: TextStyle(
                color: AppTheme.primaryBlack, fontWeight: FontWeight.w900)),
        content: const Text(
            "Hizmetin tamamlandığını teyit ediyorsunuz. Güvence altındaki ödeme uzmana aktarılacaktır.",
            style: TextStyle(
                color: AppTheme.slateGrey,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text("İPTAL",
                  style: TextStyle(
                      color: AppTheme.slateGrey, fontWeight: FontWeight.bold))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlack),
            onPressed: () async {
              await context
                  .read<JobProvider>()
                  .updateStatus(jId, JobStatus.completed);
              if (context.mounted) {
                Navigator.pop(c);
                Navigator.pop(context);
              }
            },
            child: const Text("ONAYLA",
                style: TextStyle(
                    color: AppTheme.neonGreen, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmDispute(BuildContext context, String jId) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: Colors.redAccent, width: 2)),
        title: const Text("İtiraz Başlatılsın mı?",
            style: TextStyle(
                color: Colors.redAccent, fontWeight: FontWeight.w900)),
        content: const Text(
            "Hizmetin anlaşılan şartlara uygun olmadığını mı düşünüyorsunuz? ServiXa hakem heyeti sürece dahil olacaktır.",
            style: TextStyle(
                color: AppTheme.slateGrey,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text("VAZGEÇ",
                  style: TextStyle(
                      color: AppTheme.slateGrey, fontWeight: FontWeight.bold))),
          TextButton(
            onPressed: () async {
              await context
                  .read<JobProvider>()
                  .updateStatus(jId, JobStatus.disputed);
              if (context.mounted) {
                Navigator.pop(c);
                Navigator.pop(context);
              }
            },
            child: const Text("İTİRAZ ET",
                style: TextStyle(
                    color: Colors.redAccent, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}
