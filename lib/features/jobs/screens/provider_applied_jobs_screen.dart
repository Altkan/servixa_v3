import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../chat/screens/chat_screen.dart';

class ProviderAppliedJobsScreen extends StatelessWidget {
  const ProviderAppliedJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppTheme.offWhite,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          title: const Text(
            "BAŞVURU TAKİP MERKEZİ",
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
                color: AppTheme.primaryBlack),
          ),
          iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
          bottom: const TabBar(
            indicatorColor: AppTheme.primaryBlack,
            indicatorWeight: 3,
            labelColor: AppTheme.primaryBlack,
            unselectedLabelColor: AppTheme.slateGrey,
            dividerColor: AppTheme.borderGrey,
            labelStyle: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
            tabs: [
              Tab(text: "BEKLEYEN"),
              Tab(text: "REDDEDİLEN"),
              Tab(text: "ONAYLANAN"),
            ],
          ),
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
                child: const TabBarView(
                  physics: BouncingScrollPhysics(),
                  children: [
                    _AppliedJobsList(status: "BEKLEMEDE"),
                    _AppliedJobsList(status: "REDDEDILDI"),
                    _AppliedJobsList(status: "ONAYLANDI"),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppliedJobsList extends StatelessWidget {
  final String status;
  const _AppliedJobsList({required this.status});

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();
    final authProvider = context.watch<AuthProvider>();
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return const Center(
          child: CircularProgressIndicator(
              color: AppTheme.primaryBlack,
              backgroundColor: AppTheme.neonGreen));
    }

    List<JobModel> jobs;
    switch (status) {
      case "BEKLEMEDE":
        jobs = jobProvider.pendingJobs;
        break;
      case "REDDEDILDI":
        jobs = jobProvider.rejectedJobs;
        break;
      case "ONAYLANDI":
        jobs = jobProvider.approvedJobs;
        break;
      default:
        jobs = [];
    }

    if (jobs.isEmpty) {
      // --- HATA GİDERİLDİ: 'const' MÜHÜRLERİ DOĞRU YERE ÇAKILDI --- ✅
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 80, color: AppTheme.offWhite),
            SizedBox(height: 24),
            Text(
              "KAYIT BULUNMUYOR",
              style: TextStyle(
                  color: AppTheme.slateGrey,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2),
            ),
            SizedBox(height: 8),
            Text(
              "Bu kategoride henüz bir operasyonunuz yok.",
              style: TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 10,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 100),
      itemCount: jobs.length,
      itemBuilder: (context, index) {
        final job = jobs[index];
        // Container'ın başındaki hatalı 'const' kaldırıldı çünkü içindeki veriler dinamik ✅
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
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        job.title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppTheme.primaryBlack,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            letterSpacing: -0.5),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildStatusBadge(status),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        size: 14, color: AppTheme.slateGrey),
                    const SizedBox(width: 6),
                    Text(job.location.toUpperCase(),
                        style: const TextStyle(
                            fontSize: 9,
                            color: AppTheme.slateGrey,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5)),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(color: AppTheme.borderGrey, height: 1),
                ),
                Text(
                  _getStatusNote(status),
                  style: TextStyle(
                    color: _getStatusColor(status) == AppTheme.neonGreen
                        ? const Color(0xFF10B981)
                        : _getStatusColor(status),
                    fontWeight: FontWeight.w900,
                    fontSize: 9,
                    letterSpacing: 1,
                  ),
                ),
                if (status == "ONAYLANDI") ...[
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlack,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatScreen(
                              jobId: job.id,
                              userName: job.customerName,
                              isProvider: true,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.forum_rounded,
                          color: AppTheme.neonGreen, size: 18),
                      label: const Text("GÖRÜŞMEYİ BAŞLAT",
                          style: TextStyle(
                              color: AppTheme.neonGreen,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                              letterSpacing: 1)),
                    ),
                  )
                ]
              ],
            ),
          ),
        );
      },
    );
  }

  String _getStatusNote(String applicantStatus) {
    switch (applicantStatus) {
      case "BEKLEMEDE":
        return "🛠️ BAŞVURUNUZ TEKNİK İNCELEMEDE";
      case "REDDEDILDI":
        return "🚫 BAŞVURU ARŞİVE KALDIRILDI";
      case "ONAYLANDI":
        return "✅ MÜŞTERİ SİZİNLE ÇALIŞMAK İSTİYOR";
      default:
        return "GÜNCELLENİYOR...";
    }
  }

  Color _getStatusColor(String applicantStatus) {
    switch (applicantStatus) {
      case "BEKLEMEDE":
        return Colors.orangeAccent;
      case "REDDEDILDI":
        return Colors.redAccent;
      case "ONAYLANDI":
        return AppTheme.neonGreen;
      default:
        return AppTheme.slateGrey;
    }
  }

  Widget _buildStatusBadge(String applicantStatus) {
    IconData icon;
    Color color;
    switch (applicantStatus) {
      case "BEKLEMEDE":
        icon = Icons.hourglass_top_rounded;
        color = Colors.orangeAccent;
        break;
      case "REDDEDILDI":
        icon = Icons.cancel_rounded;
        color = Colors.redAccent;
        break;
      case "ONAYLANDI":
        icon = Icons.check_circle_rounded;
        color = AppTheme.neonGreen;
        break;
      default:
        icon = Icons.help_rounded;
        color = AppTheme.borderGrey;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
          color: AppTheme.primaryBlack, shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 16),
    );
  }
}
