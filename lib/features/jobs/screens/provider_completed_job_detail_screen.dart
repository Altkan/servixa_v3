import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../reports/screens/create_service_report_screen.dart';
import 'job_history_screen.dart';

class ProviderCompletedJobDetailScreen extends StatefulWidget {
  final Map<String, String> jobData;

  const ProviderCompletedJobDetailScreen({super.key, required this.jobData});

  @override
  State<ProviderCompletedJobDetailScreen> createState() =>
      _ProviderCompletedJobDetailScreenState();
}

class _ProviderCompletedJobDetailScreenState
    extends State<ProviderCompletedJobDetailScreen> {
  final List<String> _statuses = [
    "İŞ EMRİ AÇILDI, HAZIRLIK YAPILIYOR",
    "SERVİS DEVAM EDİYOR",
    "SERVİS TAMAMLANDI",
    "RAPOR HAZIRLANDI, MÜŞTERİ ONAYINDA",
    "MÜŞTERİ ONAYI GELDİ, SONLANDIRILDI"
  ];

  late String _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.jobData['status'] ?? _statuses[0];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          "İŞ AKIŞ YÖNETİMİ",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: AppTheme.primaryBlack),
        ),
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLightJobSummaryHeader(),
            const SizedBox(height: 40),
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 16),
              child: Text(
                "GÜNCEL AŞAMAYI MÜHÜRLEYİN",
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                    color: AppTheme.slateGrey,
                    letterSpacing: 2.5),
              ),
            ),
            ..._statuses.asMap().entries.map((entry) {
              int index = entry.key;
              String status = entry.value;
              return _buildLightStatusItem(status, index);
            }),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildLightStatusItem(String status, int index) {
    bool isSelected = _currentStatus == status;

    return GestureDetector(
      onTap: () => _handleStatusSelection(status, index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlack : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryBlack : AppTheme.borderGrey,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 8))
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_off_rounded,
              color: isSelected ? AppTheme.neonGreen : const Color(0xFFCBD5E1),
              size: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                  color: isSelected ? Colors.white : AppTheme.slateGrey,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.bolt_rounded,
                  color: AppTheme.neonGreen, size: 16),
          ],
        ),
      ),
    );
  }

  void _handleStatusSelection(String status, int index) {
    if (index == 2) {
      _showLightReportPrompt();
    } else if (index == 4) {
      _showLightJobClosedDialog();
    } else {
      setState(() => _currentStatus = status);
    }
  }

  void _showLightReportPrompt() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: AppTheme.primaryBlack, width: 2)),
        title: const Text("SERVİS TAMAMLANDI MI?",
            style: TextStyle(
                color: AppTheme.primaryBlack,
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: 1)),
        content: const Text(
          "Teknik rapor ve görsel kanıtların sunulacağı raporlama ekranına geçilsin mi?",
          style: TextStyle(
              color: AppTheme.slateGrey,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.5),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("HAYIR",
                  style: TextStyle(
                      color: AppTheme.slateGrey, fontWeight: FontWeight.w900))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlack,
                foregroundColor: AppTheme.neonGreen,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (c) => CreateServiceReportScreen(
                          jobId: widget.jobData['id'] ?? '101')));
            },
            child: const Text("EVET, RAPORLA",
                style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  void _showLightJobClosedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: AppTheme.primaryBlack, width: 2)),
        title: const Text("OPERASYON MÜHÜRLENDİ",
            style: TextStyle(
                color: AppTheme.primaryBlack,
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: 1)),
        content: const Text(
            "Bu süreç başarıyla tamamlanmış ve arşiv listesine aktarılmıştır.",
            style: TextStyle(
                color: AppTheme.slateGrey,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.5)),
        actions: [
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.neonGreen,
                  foregroundColor: AppTheme.primaryBlack,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                          color: AppTheme.primaryBlack, width: 2))),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (c) =>
                            const JobHistoryScreen(isProviderView: true)));
              },
              child: const Text("TAMAMLANAN İŞLERE GİT",
                  style: TextStyle(
                      fontWeight: FontWeight.w900, letterSpacing: 0.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightJobSummaryHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderGrey, width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: AppTheme.offWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderGrey)),
            child: const Icon(Icons.precision_manufacturing_rounded,
                color: AppTheme.primaryBlack, size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (widget.jobData['title'] ?? "SERVİS OPERASYONU")
                      .toUpperCase(),
                  style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppTheme.primaryBlack,
                      fontSize: 15,
                      letterSpacing: -0.5),
                ),
                const SizedBox(height: 6),
                Text(
                  "MÜŞTERİ: ${widget.jobData['client'] ?? "BELİRTİLMEDİ"}",
                  style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.slateGrey,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
