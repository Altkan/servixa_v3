import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/job_model.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  final bool isClientView;
  const ChatListScreen({super.key, required this.isClientView});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  Widget build(BuildContext context) {
    // Provider'ları dinliyoruz
    final jobProvider = Provider.of<JobProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    final currentUser = authProvider.currentUser;

    // --- KRİTİK KİLİT: Kullanıcı verisi henüz yoksa hiçbir şey çizme ---
    if (currentUser == null || authProvider.isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.offWhite,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryBlack),
        ),
      );
    }

    final String currentUserName = currentUser.fullName;
    final String currentUserId = currentUser.id;

    // GÜVENLİK FİLTRESİ: Sadece mesajı olan ve kullanıcının TARAF olduğu işler
    final List<JobModel> chatJobs = jobProvider.allJobs.where((j) {
      final bool hasMessage =
          j.lastMessage != null && j.lastMessage!.isNotEmpty;
      final bool isParticipant = j.customerName == currentUserName ||
          j.providerName == currentUserName;
      return hasMessage && isParticipant;
    }).toList();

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
            "MESAJLAŞMA MERKEZİ",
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
              Tab(text: "YENİ MESAJLAR"),
              Tab(text: "OKUNANLAR"),
              Tab(text: "GİDENLER"),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              color: AppTheme.primaryBlack,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shield_rounded,
                      size: 14, color: AppTheme.neonGreen),
                  const SizedBox(width: 10),
                  Text(
                    "GÜVENLİ VE ŞİFRELİ TEKNİK GÖRÜŞME",
                    style: TextStyle(
                      color: AppTheme.neonGreen.withOpacity(0.8),
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildChatList(
                    context,
                    chatJobs
                        .where((j) =>
                            j.lastMessageSenderId != currentUserId &&
                            j.isLastMessageRead == false)
                        .toList(),
                    "BAŞLATTIĞINIZ TEKNİK GÖRÜŞMELER BURADA LİSTELENİR.",
                  ),
                  _buildChatList(
                    context,
                    chatJobs
                        .where((j) =>
                            j.lastMessageSenderId != currentUserId &&
                            j.isLastMessageRead == true)
                        .toList(),
                    "OKUNMUŞ MESAJ GEÇMİŞİNİZ TEMİZ.",
                  ),
                  _buildChatList(
                    context,
                    chatJobs
                        .where((j) => j.lastMessageSenderId == currentUserId)
                        .toList(),
                    "GÖNDERİLEN MESAJ BULUNAMADI.",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatList(
      BuildContext context, List<JobModel> jobs, String emptyMsg) {
    if (jobs.isEmpty) return _buildEmptyState(emptyMsg);
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
      itemCount: jobs.length,
      itemBuilder: (context, index) =>
          _buildLightChatCard(context, jobs[index]),
    );
  }

  // --- BOŞ SAYFA TASARIMI (GÖNDERDİĞİNİZ ÖRNEK GÖRSEL FORMATI) --- ✅
  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Örnek görseldeki gibi soft gri ikon
          Icon(
            Icons.mark_chat_read_outlined,
            size: 80,
            color: AppTheme.borderGrey.withOpacity(0.4),
          ),
          const SizedBox(height: 24),
          const Text(
            "KAYIT BULUNMUYOR",
            style: TextStyle(
                color: AppTheme.slateGrey,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 2),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              msg,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppTheme.slateGrey,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightChatCard(BuildContext context, JobModel job) {
    String displayName = widget.isClientView
        ? (job.providerName.isNotEmpty ? job.providerName : "TEKNİK UZMAN")
        : job.customerName;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderGrey, width: 1.5),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                jobId: job.id,
                userName: displayName,
                isProvider: !widget.isClientView,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              _buildAvatar(displayName),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(displayName.toUpperCase(),
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                color: AppTheme.primaryBlack)),
                        Text(DateFormat('HH:mm').format(job.date),
                            style: const TextStyle(
                                fontSize: 9,
                                color: AppTheme.slateGrey,
                                fontWeight: FontWeight.w900)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(job.lastMessage ?? "Görüşme içeriği...",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppTheme.slateGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 12, color: AppTheme.borderGrey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String name) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.primaryBlack, width: 1.5)),
      child: CircleAvatar(
        radius: 24,
        backgroundColor: AppTheme.offWhite,
        child: Text(name.isNotEmpty ? name[0].toUpperCase() : "?",
            style: const TextStyle(
                color: AppTheme.primaryBlack,
                fontWeight: FontWeight.w900,
                fontSize: 18)),
      ),
    );
  }
}
