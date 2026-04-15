import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/job_model.dart';
import 'quote_negotiation_screen.dart';

class ProviderQuotesScreen extends StatelessWidget {
  const ProviderQuotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return const Scaffold(
          backgroundColor: Color(0xFFF8FAFC),
          body: Center(
              child: CircularProgressIndicator(
                  color: Colors.black, backgroundColor: Color(0xFFCCFF00))));
    }

    final List<QuoteModel> myQuotes = jobProvider.getAllQuotes();

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "SERVİS TEKLİFLERİM",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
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
              child: myQuotes.isEmpty
                  ? _buildLightEmptyState()
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 100),
                      itemCount: myQuotes.length,
                      itemBuilder: (context, index) {
                        final quote = myQuotes[index];
                        JobModel? relatedJob;
                        try {
                          relatedJob = jobProvider.allJobs.firstWhere(
                            (job) => job.activeQuote == quote,
                          );
                        } catch (e) {
                          relatedJob = null;
                        }

                        if (relatedJob == null) return const SizedBox.shrink();

                        bool iSentThis = quote.senderRole == "USTA";
                        Color statusColor;
                        String statusLabel;

                        switch (quote.status) {
                          case "ONAYLANDI":
                            statusColor = const Color(0xFFCCFF00);
                            statusLabel = "ONAYLANDI";
                            break;
                          case "REDDEDİLDİ":
                            statusColor = Colors.redAccent;
                            statusLabel = "REDDEDİLDİ";
                            break;
                          default:
                            statusColor = iSentThis
                                ? Colors.blueAccent
                                : Colors.orangeAccent;
                            statusLabel = iSentThis
                                ? "YANIT BEKLENİYOR"
                                : "ONAYINIZ BEKLENİYOR";
                        }

                        return _buildLightQuoteCard(context, relatedJob, quote,
                            statusColor, statusLabel, iSentThis);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightQuoteCard(BuildContext context, JobModel job,
      QuoteModel quote, Color statusColor, String statusLabel, bool iSentThis) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (c) =>
                  QuoteNegotiationScreen(jobId: job.id, isProvider: true),
            ),
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle),
                    child: Icon(
                      iSentThis
                          ? Icons.outbox_rounded
                          : Icons.move_to_inbox_rounded,
                      color: statusColor == const Color(0xFFCCFF00)
                          ? Colors.black
                          : statusColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(job.title.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                letterSpacing: -0.5)),
                        const SizedBox(height: 4),
                        _statusBadge(statusLabel, statusColor),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      color: Color(0xFFCBD5E1), size: 14),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(color: Color(0xFFF1F5F9), height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("GÜNCEL TEKLİF TUTARI",
                      style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1)),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(8)),
                    child: Text("${quote.price} ₺",
                        style: const TextStyle(
                            color: Color(0xFFCCFF00),
                            fontWeight: FontWeight.w900,
                            fontSize: 16)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: text == "ONAYLANDI" ? const Color(0xFFCCFF00) : Colors.black,
          borderRadius: BorderRadius.circular(6)),
      child: Text(
        text,
        style: TextStyle(
            color: text == "ONAYLANDI" ? Colors.black : color,
            fontSize: 8,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildLightEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.request_quote_outlined,
              size: 80, color: Color(0xFFE2E8F0)),
          SizedBox(height: 24),
          Text("AKTİF TEKLİF BULUNAMADI",
              style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 2)),
          SizedBox(height: 8),
          Text("Başlattığınız fiyat müzakereleri burada listelenir.",
              style: TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
