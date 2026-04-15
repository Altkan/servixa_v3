import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/models/user_model.dart';
import '../../profile/screens/provider_profile_screen.dart';
import '../../chat/screens/chat_screen.dart';

class AdResponsesScreen extends StatelessWidget {
  const AdResponsesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return const Scaffold(
          backgroundColor: Color(0xFFF8FAFC),
          body: Center(
              child: CircularProgressIndicator(
                  color: Colors.black, backgroundColor: Color(0xFFCCFF00))));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "GELEN UZMAN BAŞVURULARI",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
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
              child: StreamBuilder<List<JobModel>>(
                stream: jobProvider.allJobsStream,
                builder: (context, jobSnapshot) {
                  if (jobSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: Colors.black,
                            backgroundColor: Color(0xFFCCFF00)));
                  }

                  final myJobs = (jobSnapshot.data ?? [])
                      .where((j) => j.customerName == currentUser.fullName)
                      .toList();

                  if (myJobs.isEmpty) return _buildEmptyState();

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                    itemCount: myJobs.length,
                    itemBuilder: (context, index) {
                      final job = myJobs[index];
                      return _buildJobApplicantSection(
                          context, jobProvider, job);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobApplicantSection(
      BuildContext context, JobProvider jobProvider, JobModel job) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('jobs')
          .doc(job.id)
          .collection('applicants')
          .where('status', isEqualTo: 'REQUESTED')
          .snapshots(),
      builder: (context, applicantSnapshot) {
        if (!applicantSnapshot.hasData ||
            applicantSnapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildJobHeader(job.title),
            ...applicantSnapshot.data!.docs.map((doc) {
              final applicantData = doc.data() as Map<String, dynamic>;
              return _buildLightExpertCard(
                  context, jobProvider, applicantData, job);
            }),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  Widget _buildJobHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(
        "AKTİF İLAN: ${title.toUpperCase()}",
        style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 2),
      ),
    );
  }

  Widget _buildLightExpertCard(BuildContext context, JobProvider jobProvider,
      Map<String, dynamic> data, JobModel job) {
    final String ustaId = data['ustaId'];
    final tempUsta = UserModel(
      id: ustaId,
      fullName: data['ustaName'] ?? "Teknik Uzman",
      email: "",
      phone: "",
      role: UserRole.provider,
      rating: 4.9,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 1. Profil İkonu
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 1.5)),
                  child: const CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(0xFFF1F5F9),
                    child: Icon(Icons.engineering_rounded,
                        color: Colors.black, size: 24),
                  ),
                ),
                const SizedBox(width: 12),

                // 2. Bilgi Bloğu (Taşmayı önlemek için Expanded) ✅
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tempUsta.fullName.toUpperCase(),
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            letterSpacing: -0.5),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.verified_user_rounded,
                              color: Color(0xFFCCFF00), size: 12),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(4)),
                              child: const Text(
                                "ONAYLI",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 3. Profil Butonu
                _buildReviewButton(context, tempUsta),
              ],
            ),
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                    child: _actionButton(
                        "REDDET",
                        const Color(0xFFF1F5F9),
                        Colors.black54,
                        () => _confirmDecline(
                            context, jobProvider, job.id, ustaId))),
                const SizedBox(width: 12),
                Expanded(
                    child: _actionButton(
                        "ONAYLA", // Yazı kısaltıldı taşmayı önlemek için ✅
                        const Color(0xFFCCFF00),
                        Colors.black,
                        () => _approveExpert(context, jobProvider, job, ustaId,
                            tempUsta.fullName))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewButton(BuildContext context, UserModel usta) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black12)),
      child: IconButton(
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (c) =>
                    ProviderProfileScreen(user: usta, isMasked: true))),
        icon: const Icon(Icons.person_search_rounded,
            color: Colors.black, size: 20),
        tooltip: "İNCELE",
      ),
    );
  }

  Widget _actionButton(String label, Color bg, Color text, VoidCallback onTap) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: text,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: bg == const Color(0xFFCCFF00)
                  ? const BorderSide(color: Colors.black, width: 1.2)
                  : BorderSide.none),
          elevation: 0,
        ),
        onPressed: onTap,
        child: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.5)),
      ),
    );
  }

  void _confirmDecline(
      BuildContext context, JobProvider provider, String jobId, String ustaId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Colors.black, width: 2)),
        title: const Text("BAŞVURUYU REDDET?",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
        content: const Text(
            "Bu uzmanın başvurusunu reddetmek istediğinize emin misiniz?",
            style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İPTAL",
                  style: TextStyle(
                      color: Color(0xFF94A3B8), fontWeight: FontWeight.bold))),
          TextButton(
            onPressed: () async {
              await provider.updateApplicantStatus(jobId, ustaId, "REDDEDİLDİ");
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("REDDET",
                style: TextStyle(
                    color: Colors.redAccent, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  void _approveExpert(BuildContext context, JobProvider provider, JobModel job,
      String ustaId, String name) async {
    await provider.updateApplicantStatus(job.id, ustaId, "ONAYLANDI");
    await provider.updateStatus(job.id, JobStatus.pending);
    if (context.mounted) {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (c) => ChatScreen(
                  jobId: job.id, userName: name, isProvider: false)));
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.hourglass_empty_rounded,
              size: 80, color: Color(0xFFE2E8F0)),
          SizedBox(height: 24),
          Text("HENÜZ BAŞVURU YOK",
              style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  fontSize: 12)),
          SizedBox(height: 8),
          Text(
            "Uzmanlar başvurunca burada görünecektir.",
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
