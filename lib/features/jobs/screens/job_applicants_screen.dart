import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/models/user_model.dart';
import '../../chat/screens/chat_screen.dart';
import '../../profile/screens/provider_profile_screen.dart';

class JobApplicantsScreen extends StatelessWidget {
  final String jobId;

  const JobApplicantsScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context);

    // İlgili işi buluyoruz
    final job = jobProvider.allJobs.firstWhere(
      (j) => j.id == jobId,
      orElse: () => jobProvider.allJobs.first,
    );

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          "${job.title} - GELEN BAŞVURULAR".toUpperCase(),
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: AppTheme.primaryBlack),
        ),
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
      ),
      body: FutureBuilder<List<UserModel>>(
        future: jobProvider.getApplicantsForJob(jobId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                  color: AppTheme.primaryBlack,
                  backgroundColor: AppTheme.neonGreen),
            );
          }

          if (snapshot.hasError) {
            return const Center(
                child: Text("SİSTEM SENKRONİZASYON HATASI ⚠️",
                    style: TextStyle(
                        color: AppTheme.slateGrey,
                        fontWeight: FontWeight.w900,
                        fontSize: 11)));
          }

          final applicants = snapshot.data ?? [];
          if (applicants.isEmpty) {
            return const Center(
                child: Text("HENÜZ BAŞVURU YAPILMAMIŞ",
                    style: TextStyle(
                        color: AppTheme.slateGrey,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                        letterSpacing: 2)));
          }

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
            itemCount: applicants.length,
            itemBuilder: (context, index) {
              final UserModel applicant = applicants[index];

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
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProviderProfileScreen(
                                user: applicant,
                                isReadOnly: true,
                              ),
                            ),
                          );
                        },
                        leading: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: AppTheme.primaryBlack, width: 1.5)),
                          child: CircleAvatar(
                            radius: 26,
                            backgroundColor: AppTheme.offWhite,
                            backgroundImage:
                                (applicant.profileImageUrl != null &&
                                        applicant.profileImageUrl!.isNotEmpty)
                                    ? NetworkImage(applicant.profileImageUrl!)
                                    : null,
                            child: (applicant.profileImageUrl == null ||
                                    applicant.profileImageUrl!.isEmpty)
                                ? const Icon(Icons.person_3_rounded,
                                    color: AppTheme.primaryBlack, size: 28)
                                : null,
                          ),
                        ),
                        title: Text(applicant.fullName.toUpperCase(),
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: AppTheme.primaryBlack,
                                fontSize: 14)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "${applicant.specialty ?? 'TEKNİK UZMAN'} • ⭐ ${applicant.rating}",
                            style: const TextStyle(
                                color: AppTheme.slateGrey,
                                fontSize: 11,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: AppTheme.offWhite,
                              borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.remove_red_eye_rounded,
                              color: AppTheme.primaryBlack, size: 20),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(color: AppTheme.borderGrey, height: 1),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: Colors.redAccent, width: 1.5),
                                foregroundColor: Colors.redAccent,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () async {
                                await jobProvider.updateApplicantStatus(
                                    jobId, applicant.id, "REJECTED");
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      backgroundColor: AppTheme.primaryBlack,
                                      content: Text(
                                          "BAŞVURU ARŞİVE KALDIRILDI ❌",
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 11)),
                                    ),
                                  );
                                }
                              },
                              child: const Text("REDDET",
                                  style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 11)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryBlack,
                                foregroundColor: AppTheme.neonGreen,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              onPressed: () async {
                                await jobProvider.updateApplicantStatus(
                                    jobId, applicant.id, "ACCEPTED");
                                await jobProvider.updateStatus(
                                    jobId, JobStatus.pending);

                                if (context.mounted) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (c) => ChatScreen(
                                        jobId: jobId,
                                        userName: applicant.fullName,
                                        isProvider: false,
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: const Text("ONAYLA VE YAZ",
                                  style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 11,
                                      letterSpacing: 1)),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
