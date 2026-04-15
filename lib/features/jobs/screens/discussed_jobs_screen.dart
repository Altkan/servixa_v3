import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/models/user_model.dart';
import '../../chat/screens/chat_screen.dart';

class DiscussedJobsScreen extends StatelessWidget {
  const DiscussedJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return const Scaffold(
          backgroundColor: AppTheme.offWhite,
          body: Center(
              child: CircularProgressIndicator(
                  color: AppTheme.primaryBlack,
                  backgroundColor: AppTheme.neonGreen)));
    }

    final isProvider = currentUser.role == UserRole.provider;

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          "AKTİF GÖRÜŞMELER",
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
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: AppTheme.primaryBlack,
                            backgroundColor: AppTheme.neonGreen));
                  }

                  if (snapshot.hasError) {
                    return const Center(
                        child: Text("SİSTEM SENKRONİZASYON HATASI ⚠️",
                            style: TextStyle(
                                color: AppTheme.slateGrey,
                                fontSize: 10,
                                fontWeight: FontWeight.w900)));
                  }

                  final List<JobModel> allJobs = snapshot.data ?? [];
                  if (allJobs.isEmpty) return _buildEmptyState();

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 100),
                    itemCount: allJobs.length,
                    itemBuilder: (context, index) {
                      final job = allJobs[index];

                      return StreamBuilder<List<Map<String, dynamic>>>(
                        stream: jobProvider.getMessagesStream(job.id),
                        builder: (context, msgSnapshot) {
                          if (!msgSnapshot.hasData ||
                              msgSnapshot.data!.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          final lastMessageData = msgSnapshot.data!.last;
                          final lastMessage = lastMessageData['text'] ?? "";
                          final String status =
                              lastMessageData['status'] ?? 'NEW';
                          final bool lastMsgByProvider =
                              lastMessageData['senderIsProvider'] == true;
                          final bool isLastMsgMine =
                              (lastMsgByProvider == isProvider);

                          final String displayName = isProvider
                              ? job.customerName
                              : (job.providerName.isEmpty
                                  ? "UZMAN TEKNİSYEN"
                                  : job.providerName);

                          return _buildLightChatCard(context, job, displayName,
                              lastMessage, isProvider, status, isLastMsgMine);
                        },
                      );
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

  Widget _buildLightChatCard(BuildContext context, JobModel job, String name,
      String lastMsg, bool isProvider, String status, bool isLastMsgMine) {
    Color statusColor = AppTheme.slateGrey;
    String statusText = "GÖRÜŞME";
    bool hasAlert = false;

    if (!isLastMsgMine && status == 'NEW') {
      statusColor = Colors.redAccent;
      statusText = "YENİ MESAJ";
      hasAlert = true;
    } else if (status == 'READ') {
      statusColor = Colors.blueAccent;
      statusText = "OKUNDU";
    } else if (status == 'REPLIED' || (isLastMsgMine && status == 'NEW')) {
      statusColor = AppTheme.neonGreen;
      statusText = "CEVAPLANDI";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: hasAlert
                ? Colors.redAccent.withValues(alpha: 0.5)
                : AppTheme.borderGrey,
            width: hasAlert ? 2 : 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (c) => ChatScreen(
                  jobId: job.id, userName: name, isProvider: isProvider),
            ),
          );
        },
        leading: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: hasAlert ? Colors.redAccent : AppTheme.primaryBlack,
                  width: 1.5)),
          child: CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.offWhite,
            child: Icon(Icons.person_3_rounded,
                color: hasAlert ? Colors.redAccent : AppTheme.primaryBlack,
                size: 24),
          ),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(name.toUpperCase(),
                  style: const TextStyle(
                      color: AppTheme.primaryBlack,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      letterSpacing: -0.5),
                  overflow: TextOverflow.ellipsis),
            ),
            _statusBadge(statusText, statusColor),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text("${job.sector} > ${job.title}".toUpperCase(),
                style: const TextStyle(
                    fontSize: 8,
                    color: AppTheme.slateGrey,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5),
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Row(
              children: [
                if (isLastMsgMine)
                  Icon(Icons.done_all_rounded,
                      size: 14,
                      color: status == 'READ'
                          ? Colors.blueAccent
                          : AppTheme.borderGrey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    lastMsg,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: hasAlert
                            ? AppTheme.primaryBlack
                            : AppTheme.slateGrey,
                        fontSize: 12,
                        fontWeight:
                            hasAlert ? FontWeight.w900 : FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: text == "GÖRÜŞME" ? AppTheme.offWhite : AppTheme.primaryBlack,
          borderRadius: BorderRadius.circular(6)),
      child: Text(text,
          style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w900,
              color: text == "GÖRÜŞME" ? AppTheme.slateGrey : color,
              letterSpacing: 0.5)),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.forum_outlined, size: 80, color: AppTheme.borderGrey),
          SizedBox(height: 24),
          Text("AKTİF GÖRÜŞME YOK",
              style: TextStyle(
                  color: AppTheme.slateGrey,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 2)),
          SizedBox(height: 8),
          Text("Görüşme başlattığınız ilanlar burada mühürlenir.",
              style: TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 10,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
