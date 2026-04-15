import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/models/job_model.dart';
import '../../chat/screens/chat_screen.dart';

// Müşteri görünümü için usta profil detay dosyası
import '../../profile/screens/provider_profile_screen.dart' as profile_view;

class ProviderProfileScreen extends StatefulWidget {
  final bool isMasked;
  final UserModel? providerData;
  final String? jobId;

  const ProviderProfileScreen(
      {super.key, this.isMasked = false, this.providerData, this.jobId});

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  String _applicationStatus = "";

  @override
  void initState() {
    super.initState();
    _checkApplicationStatus();
  }

  Future<void> _checkApplicationStatus() async {
    if (widget.jobId == null || widget.providerData == null) {
      if (mounted) setState(() => _applicationStatus = "NONE");
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('jobs')
          .doc(widget.jobId)
          .collection('applicants')
          .doc(widget.providerData!.id)
          .get();

      if (mounted) {
        setState(() {
          _applicationStatus =
              doc.exists ? (doc.data()?['status'] ?? "REQUESTED") : "NONE";
        });
      }
    } catch (e) {
      if (mounted) setState(() => _applicationStatus = "ERROR");
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final jobProvider = Provider.of<JobProvider>(context, listen: false);

    final UserModel user = widget.providerData ?? authProvider.currentUser!;

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          widget.isMasked ? "USTA PROFESYONEL CV" : "PROFİL ÖNİZLEME",
          style: const TextStyle(
              color: AppTheme.primaryBlack,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4),
        ),
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
      ),
      body: Stack(
        children: [
          // Profil içeriği (Gömülü görünüm)
          Positioned.fill(
            child: profile_view.ProviderProfileScreen(
              user: user,
              isReadOnly: true,
              isMasked: widget.isMasked,
            ),
          ),

          // --- ALT AKSİYON ŞALTERLERİ --- ✅
          if (widget.isMasked && _applicationStatus == "REQUESTED")
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildLightActionArea(user, jobProvider),
            ),
        ],
      ),
    );
  }

  Widget _buildLightActionArea(UserModel usta, JobProvider jobProvider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 30,
              offset: const Offset(0, -10))
        ],
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: SizedBox(
                height: 60,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent, width: 2),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => _handleCustomerRejection(usta, jobProvider),
                  child: const Text("REDDET",
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlack,
                    foregroundColor: AppTheme.neonGreen,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => _handleCustomerApproval(usta, jobProvider),
                  child: const Text("ONAYLA VE YAZ",
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          letterSpacing: 1)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCustomerRejection(
      UserModel usta, JobProvider jobProvider) async {
    if (widget.jobId == null) return;
    await jobProvider.updateApplicantStatus(
        widget.jobId!, usta.id, "REDDEDİLDİ");
    if (mounted) Navigator.pop(context);
  }

  void _handleCustomerApproval(UserModel usta, JobProvider jobProvider) {
    if (widget.jobId == null) return;
    jobProvider.updateApplicantStatus(widget.jobId!, usta.id, "ACCEPTED");
    jobProvider.updateStatus(widget.jobId!, JobStatus.pending);
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (c) => ChatScreen(
                jobId: widget.jobId!,
                userName: usta.fullName,
                isProvider: false)));
  }
}
