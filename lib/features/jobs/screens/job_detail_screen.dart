import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/models/user_model.dart';

class JobDetailScreen extends StatelessWidget {
  final String jobId;

  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;

    return StreamBuilder<DocumentSnapshot>(
      stream:
          FirebaseFirestore.instance.collection('jobs').doc(jobId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            backgroundColor: AppTheme.offWhite,
            body: Center(
                child: CircularProgressIndicator(
                    color: AppTheme.primaryBlack,
                    backgroundColor: AppTheme.neonGreen)),
          );
        }

        final jobData = snapshot.data!.data() as Map<String, dynamic>;
        final job = JobModel.fromMap(jobData);
        final List<dynamic> mediaUrls = jobData['mediaUrls'] ?? [];

        if (currentUser != null && currentUser.role == UserRole.provider) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            jobProvider.markJobAsViewed(jobId, currentUser);
          });
        }

        bool isSecret = job.status == JobStatus.pending;
        String displayName = isSecret ? "KİMLİK GİZLENDİ" : job.customerName;

        return Scaffold(
          backgroundColor: AppTheme.offWhite,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            title: const Text(
              "İŞ EMRİ DETAYI",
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
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      _buildLightHeader(job),
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionLabel("TEKNİK VERİ TABLOSU"),
                            _buildDataGrid(job, displayName, isSecret),
                            const SizedBox(height: 32),
                            _sectionLabel("ARIZA VE İŞ AÇIKLAMASI"),
                            _buildDescriptionBox(job.description),
                            if (mediaUrls.isNotEmpty) ...[
                              const SizedBox(height: 32),
                              _sectionLabel("GÖRSEL İNCELEME DOSYALARI"),
                              _buildMediaGallery(context, mediaUrls),
                            ],
                            const SizedBox(height: 120),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomSheet: (job.status == JobStatus.pending &&
                  currentUser != null &&
                  currentUser.role == UserRole.provider)
              ? _buildLightApplyAction(
                  context, jobProvider, job.id, currentUser)
              : null,
        );
      },
    );
  }

  // --- KRİTİK DÜZELTME: CONTAINER HATASI GİDERİLDİ --- ✅
  Widget _buildLightHeader(JobModel job) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      decoration: const BoxDecoration(
        color: Colors.white, // Renk artık decoration içinde!
        borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 20, offset: Offset(0, 10))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlack,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              job.sector.toUpperCase(),
              style: const TextStyle(
                  color: AppTheme.neonGreen,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            job.title.toUpperCase(),
            style: const TextStyle(
                color: AppTheme.primaryBlack,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildDataGrid(JobModel job, String name, bool isLocked) {
    return Container(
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
          _dataRow(Icons.precision_manufacturing_rounded, "EKİPMAN GRUBU",
              job.subCategory),
          _divider(),
          _dataRow(Icons.build_circle_rounded, "SERVİS TÜRÜ", job.serviceType),
          _divider(),
          _dataRow(Icons.location_on_rounded, "SERVİS KONUMU", job.location),
          _divider(),
          _dataRow(isLocked ? Icons.lock_clock_rounded : Icons.person_rounded,
              "MÜŞTERİ BİLGİSİ", name,
              isHighlight: isLocked),
        ],
      ),
    );
  }

  Widget _dataRow(IconData icon, String label, String value,
      {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: AppTheme.offWhite,
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon,
                size: 20,
                color:
                    isHighlight ? Colors.orangeAccent : AppTheme.primaryBlack),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: AppTheme.slateGrey,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1)),
                const SizedBox(height: 2),
                Text(
                  value.toUpperCase(),
                  style: TextStyle(
                      color: isHighlight
                          ? Colors.orangeAccent
                          : AppTheme.primaryBlack,
                      fontSize: 13,
                      fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderGrey, width: 1.5),
      ),
      child: Text(
        text.isEmpty
            ? "Bu iş emri için detaylı teknik açıklama eklenmemiştir."
            : text,
        style: const TextStyle(
            height: 1.6,
            color: AppTheme.primaryBlack,
            fontSize: 14,
            fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildMediaGallery(BuildContext context, List<dynamic> urls) {
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: urls.length,
        itemBuilder: (context, index) {
          return Container(
            width: 140,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderGrey, width: 2),
              image: DecorationImage(
                  image: NetworkImage(urls[index] as String),
                  fit: BoxFit.cover),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLightApplyAction(
      BuildContext context, JobProvider provider, String id, UserModel user) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, -5))
        ],
        border: const Border(top: BorderSide(color: AppTheme.borderGrey)),
      ),
      child: FutureBuilder<bool>(
        future: provider.hasUserApplied(id),
        builder: (context, snapshot) {
          final alreadyApplied = snapshot.data ?? false;
          return SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    alreadyApplied ? AppTheme.offWhite : AppTheme.primaryBlack,
                foregroundColor:
                    alreadyApplied ? AppTheme.slateGrey : AppTheme.neonGreen,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                        color: alreadyApplied
                            ? AppTheme.borderGrey
                            : Colors.black)),
              ),
              onPressed: alreadyApplied
                  ? null
                  : () async {
                      await provider.applyToJob(id, user);
                      if (context.mounted) Navigator.pop(context);
                    },
              child: Text(
                alreadyApplied ? "BAŞVURU MÜHÜRLENDİ" : "BU İŞ EMRİNE TALİP OL",
                style: const TextStyle(
                    fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionLabel(String label) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 12),
        child: Text(
          label,
          style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 10,
              color: AppTheme.slateGrey,
              letterSpacing: 2),
        ),
      );

  Widget _divider() => const Divider(
      height: 1, indent: 20, endIndent: 20, color: AppTheme.borderGrey);
}
