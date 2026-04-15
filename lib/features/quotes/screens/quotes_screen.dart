import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/models/job_model.dart';
import 'quote_negotiation_screen.dart';

class QuotesScreen extends StatelessWidget {
  final bool isProviderView;

  const QuotesScreen({super.key, required this.isProviderView});

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context);
    final List<QuoteModel> quotes = jobProvider.getAllQuotes();

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "FİNANSAL TEKLİFLER",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: quotes.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
              itemCount: quotes.length,
              itemBuilder: (context, index) {
                final quote = quotes[index];
                bool amISender =
                    (quote.senderRole == (isProviderView ? "USTA" : "MUSTERI"));
                Color statusColor = _getStatusColor(quote.status);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 15,
                          offset: const Offset(0, 8))
                    ],
                  ),
                  child: InkWell(
                    onTap: () {
                      final String foundJobId = jobProvider.allJobs
                          .firstWhere((job) => job.activeQuote == quote)
                          .id;

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => QuoteNegotiationScreen(
                            jobId: foundJobId,
                            isProvider: isProviderView,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.1),
                                    shape: BoxShape.circle),
                                child: Icon(
                                  amISender
                                      ? Icons.upload_file_rounded
                                      : Icons.download_for_offline_rounded,
                                  color: statusColor,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "SERVİS TEKLİFİ",
                                      style: TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      amISender
                                          ? "GÖNDERİLEN TEKLİF"
                                          : "GELEN TEKLİF",
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                              ),
                              // HATA GİDERİLDİ: quote.status non-nullable mühürlendi ✅
                              _statusBadge(quote.status, statusColor),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Divider(color: Color(0xFFF1F5F9), height: 1),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("TOPLAM TUTAR",
                                      style: TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900)),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${quote.price} ₺",
                                    style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -1),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(12)),
                                child: const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: Color(0xFFCCFF00),
                                    size: 14),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.black, borderRadius: BorderRadius.circular(8)),
      child: Text(
        text,
        style: TextStyle(
            color: color,
            fontSize: 8,
            fontWeight: FontWeight.w900,
            letterSpacing: 1),
      ),
    );
  }

  // HATA GİDERİLDİ: Const mühürleri basıldı ve performans mühürlendi ✅
  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance_wallet_outlined,
              size: 80, color: Color(0xFFE2E8F0)),
          SizedBox(height: 20),
          Text("TEKLİF TRAFİĞİ YOK",
              style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 2)),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "Henüz bir finansal süreç başlamadı. İşlemler başladığında burada listelenecektir.",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case "ONAYLANDI":
        return const Color(0xFFCCFF00);
      case "REDDEDİLDİ":
        return Colors.redAccent;
      case "BEKLIYOR":
      default:
        return Colors.orangeAccent;
    }
  }
}
