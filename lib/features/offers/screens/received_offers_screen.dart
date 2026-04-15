import 'package:flutter/material.dart';
import '../../chat/screens/chat_screen.dart';
// GEREKSİZ IMPORT KALDIRILDI: ProviderProfileScreen ✅

class ReceivedOffersScreen extends StatefulWidget {
  const ReceivedOffersScreen({super.key});

  @override
  State<ReceivedOffersScreen> createState() => _ReceivedOffersScreenState();
}

class _ReceivedOffersScreenState extends State<ReceivedOffersScreen> {
  // Simüle edilmiş usta listesi
  List<Map<String, dynamic>> interestedProviders = [
    {
      "id": "1",
      "jobId": "101",
      "name": "Ahmet Teknik",
      "specialty": "CNC Uzmanı",
      "rating": "4.9"
    },
    {
      "id": "2",
      "jobId": "102",
      "name": "Mehmet Mekanik",
      "specialty": "Hidrolik Sistemler",
      "rating": "4.7"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "GELEN BAŞVURULAR",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: interestedProviders.isEmpty
          ? _buildLightEmptyState()
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
              itemCount: interestedProviders.length,
              itemBuilder: (context, index) {
                final usta = interestedProviders[index];
                return _buildLightProviderCard(usta, index);
              },
            ),
    );
  }

  Widget _buildLightProviderCard(Map<String, dynamic> usta, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 15,
              offset: const Offset(0, 8))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 1.5)),
                child: const CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFFF1F5F9),
                  child:
                      Icon(Icons.person_rounded, color: Colors.black, size: 24),
                ),
              ),
              title: Text(
                usta['name'].toUpperCase(),
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    letterSpacing: -0.5,
                    color: Colors.black),
              ),
              subtitle: Row(
                children: [
                  Text(
                    usta['specialty'],
                    style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                  const Text("|", style: TextStyle(color: Color(0xFFE2E8F0))),
                  const SizedBox(width: 8),
                  const Icon(Icons.star_rounded,
                      color: Color(0xFFCCFF00), size: 14),
                  Text(
                    usta['rating'],
                    style: const TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              trailing: TextButton(
                onPressed: () {
                  // Profil inceleme fonksiyonu buraya bağlanabilir
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(8)),
                  child: const Text("CV İNCELE",
                      style: TextStyle(
                          color: Color(0xFFCCFF00),
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1)),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: Color(0xFFF1F5F9), height: 1),
            ),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side:
                            const BorderSide(color: Colors.redAccent, width: 2),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        setState(() => interestedProviders.removeAt(index));
                      },
                      child: const Text("REDDET",
                          style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w900,
                              fontSize: 12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFCCFF00),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                                color: Colors.black, width: 2)),
                      ),
                      onPressed: () => _approveAndStartChat(
                        usta['name'],
                        usta['jobId'] ?? "101",
                      ),
                      child: const Text("ONAYLA & BAŞLAT",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w900,
                              fontSize: 12)),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLightEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_rounded, size: 80, color: Color(0xFFE2E8F0)),
          SizedBox(height: 24),
          Text(
            "HENÜZ BAŞVURU YOK",
            style: TextStyle(
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 2),
          ),
          SizedBox(height: 8),
          Text(
            "İlanınızla ilgilenen ustalar burada görünecektir.",
            style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 11,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  void _approveAndStartChat(String ustaName, String jobId) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          jobId: jobId,
          userName: ustaName,
          isProvider: false,
        ),
      ),
    );
  }
}
