import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/models/user_model.dart';
import '../../quotes/screens/create_quote_screen.dart';
import '../../quotes/screens/quote_negotiation_screen.dart';
import '../../profile/screens/provider_profile_screen.dart';

class ChatScreen extends StatefulWidget {
  final String jobId;
  final String userName;
  final bool isProvider;

  const ChatScreen({
    super.key,
    required this.jobId,
    required this.userName,
    required this.isProvider,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        context
            .read<JobProvider>()
            .markMessagesAsRead(widget.jobId, authProvider.currentUser!.role);
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleSend() {
    if (_messageController.text.trim().isNotEmpty) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final jobProvider = Provider.of<JobProvider>(context, listen: false);

      if (authProvider.currentUser == null) return;

      jobProvider.addMessage(
        widget.jobId,
        _messageController.text.trim(),
        widget.isProvider,
        role: authProvider.currentUser!.role,
      );

      _messageController.clear();
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _viewProviderProfile() async {
    if (widget.isProvider) return;

    try {
      final ustaDoc = await FirebaseFirestore.instance
          .collection('users')
          .where('fullName', isEqualTo: widget.userName)
          .limit(1)
          .get();

      if (ustaDoc.docs.isNotEmpty && mounted) {
        final ustaData = UserModel.fromMap(ustaDoc.docs.first.data());
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (c) => ProviderProfileScreen(
              user: ustaData,
              isMasked: false,
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint("🚨 Profile load error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);

    return StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('jobs')
            .doc(widget.jobId)
            .snapshots(),
        builder: (context, jobSnapshot) {
          if (!jobSnapshot.hasData || !jobSnapshot.data!.exists) {
            return const Scaffold(
                backgroundColor: Color(0xFFF8FAFC),
                body: Center(
                    child: CircularProgressIndicator(
                        color: Colors.black,
                        backgroundColor: Color(0xFFCCFF00))));
          }

          final job = JobModel.fromMap(
              jobSnapshot.data!.data() as Map<String, dynamic>);
          final activeQuote = job.activeQuote;

          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              iconTheme: const IconThemeData(color: Colors.black),
              title: GestureDetector(
                onTap: _viewProviderProfile,
                child: Column(
                  children: [
                    Text(widget.userName.toUpperCase(),
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1)),
                    Text(
                      widget.isProvider
                          ? "MÜŞTERİ OTURUMU"
                          : "TEKNİK UZMAN OTURUMU",
                      style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 7,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
            ),
            body: Column(
              children: [
                _buildLightActionHeader(context, activeQuote, job.status),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(32),
                          topRight: Radius.circular(32)),
                    ),
                    child: StreamBuilder<List<Map<String, dynamic>>>(
                      stream: jobProvider.getMessagesStream(widget.jobId),
                      builder: (context, msgSnapshot) {
                        if (msgSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator(
                                  color: Colors.black));
                        }
                        final messages =
                            (msgSnapshot.data ?? []).reversed.toList();

                        return ListView.builder(
                          controller: _scrollController,
                          reverse: true,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 32),
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final msg = messages[index];
                            final bool sentByProvider =
                                msg['senderIsProvider'] == true;
                            bool isMe = (sentByProvider == widget.isProvider);

                            if (msg['isQuote'] == true) {
                              return _buildLightSystemQuote(msg['text'] ?? "");
                            }
                            return _buildLightMessageBubble(
                              text: msg['text'] ?? "",
                              isMe: isMe,
                              status: msg['status'] ?? 'NEW',
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
                _buildLightInputArea(),
              ],
            ),
          );
        });
  }

  Widget _buildLightActionHeader(
      BuildContext context, QuoteModel? quote, JobStatus status) {
    bool isOperational =
        (status != JobStatus.pending && status != JobStatus.paymentReceived);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        children: [
          if (isOperational)
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12)),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shield_rounded,
                        color: Color(0xFFCCFF00), size: 14),
                    SizedBox(width: 8),
                    Text("GÜVENLİ SERVİS AKIŞI AKTİF",
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFCCFF00),
                            letterSpacing: 1)),
                  ],
                ),
              ),
            )
          else ...[
            if (widget.isProvider)
              _actionHeaderBtn("TEKLİF HAZIRLA", Icons.add_chart_rounded, () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (c) => CreateQuoteScreen(
                            isProvider: true, jobId: widget.jobId)));
              }),
            if (quote != null) ...[
              if (widget.isProvider) const SizedBox(width: 12),
              _actionHeaderBtn("TEKLİFİ İNCELE", Icons.handshake_rounded, () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (c) => QuoteNegotiationScreen(
                            jobId: widget.jobId,
                            isProvider: widget.isProvider)));
              }),
            ]
          ]
        ],
      ),
    );
  }

  Widget _actionHeaderBtn(String label, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 14, color: Colors.black),
        label: Text(label,
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: Colors.black)),
        style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFCCFF00),
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.black, width: 1.5))),
      ),
    );
  }

  Widget _buildLightMessageBubble(
      {required String text, required bool isMe, required String status}) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75),
            decoration: BoxDecoration(
              color: isMe ? Colors.black : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isMe ? 20 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 20),
              ),
              border: Border.all(
                  color: isMe ? Colors.black : const Color(0xFFE2E8F0),
                  width: 1.5),
            ),
            child: Text(text,
                style: TextStyle(
                    color: isMe ? Colors.white : Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.4)),
          ),
          if (isMe)
            Padding(
              padding: const EdgeInsets.only(right: 4, bottom: 8),
              child: Icon(
                  status == 'READ'
                      ? Icons.done_all_rounded
                      : Icons.done_rounded,
                  size: 14,
                  color: status == 'READ'
                      ? const Color(0xFFCCFF00)
                      : const Color(0xFFCBD5E1)),
            ),
        ],
      ),
    );
  }

  Widget _buildLightSystemQuote(String content) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        content.toUpperCase(),
        textAlign: TextAlign.center,
        style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 8,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildLightInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1))),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              onSubmitted: (_) => _handleSend(),
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: "Mesajınızı yazın...",
                hintStyle: const TextStyle(color: Color(0xFFCBD5E1)),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: Color(0xFFE2E8F0), width: 1.5)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: Colors.black, width: 1.5)),
                prefixIcon: const Icon(Icons.add_circle_outline_rounded,
                    color: Color(0xFF94A3B8), size: 22),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _handleSend,
            child: Container(
              height: 54,
              width: 54,
              decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black
                            .withValues(alpha: 0.1), // DEPRECATED DÜZELTİLDİ ✅
                        blurRadius: 10,
                        offset: const Offset(0, 4))
                  ]),
              child: const Icon(Icons.send_rounded,
                  color: Color(0xFFCCFF00), size: 22),
            ),
          ),
        ],
      ),
    );
  }
}
