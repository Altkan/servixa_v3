import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/models/job_model.dart';

class RateServiceProviderScreen extends StatefulWidget {
  final JobModel job;

  const RateServiceProviderScreen({super.key, required this.job});

  @override
  State<RateServiceProviderScreen> createState() =>
      _RateServiceProviderScreenState();
}

class _RateServiceProviderScreenState extends State<RateServiceProviderScreen> {
  double _rating = 0;
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitRating() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text("LÜTFEN BİR PUANLAMA SEÇİNİZ",
              style: TextStyle(fontWeight: FontWeight.w900)),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final jobProvider = Provider.of<JobProvider>(context, listen: false);

      // Usta ID'sini alıyoruz (JobModel'den gelmeli, usta atanmış olmalı)
      // Eğer ustaId modelde farklı bir isimdeyse burayı ona göre güncelle usta.
      await jobProvider.rateProvider(
        jobId: widget.job.id,
        ustaId: widget.job.providerName, // Burada ustaId kullanılmalı
        rating: _rating,
        comment: _commentController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppTheme.primaryBlack,
            content: Text("DENEYİMİNİZ MÜHÜRLENDİ ✅",
                style: TextStyle(
                    color: AppTheme.neonGreen, fontWeight: FontWeight.bold)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.redAccent, content: Text("Hata: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- KİLİTLEME KONTROLÜ --- ✅
    if (widget.job.applicantStatus == "PUANLANDI") {
      return _buildLockedState();
    }

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "DENEYİMİ MÜHÜRLE",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: AppTheme.primaryBlack),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            const SizedBox(height: 40),
            _buildStatusHeader(),
            const SizedBox(height: 40),
            _buildElegantStars(),
            const SizedBox(height: 40),
            _sectionLabel("PROFESYONEL GERİ BİLDİRİM"),
            _buildCommentField(),
            const SizedBox(height: 160),
          ],
        ),
      ),
      bottomSheet: _buildActionArea(),
    );
  }

  Widget _buildStatusHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)]),
          child: const Icon(Icons.verified_rounded,
              color: AppTheme.neonGreen, size: 54),
        ),
        const SizedBox(height: 24),
        const Text("GÖREV TAMAMLANDI",
            style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: -0.5)),
        const SizedBox(height: 8),
        Text("'${widget.job.title}' sürecini değerlendirin.",
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: AppTheme.slateGrey,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildElegantStars() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.borderGrey)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          return GestureDetector(
            onTap: () => setState(() => _rating = index + 1.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Icon(
                index < _rating
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: index < _rating
                    ? const Color(0xFFF59E0B)
                    : AppTheme.borderGrey,
                size: 36,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCommentField() {
    return TextField(
      controller: _commentController,
      maxLines: 4,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      decoration: InputDecoration(
        hintText: "Deneyiminizi kısaca özetleyin...",
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: AppTheme.borderGrey)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide:
                const BorderSide(color: AppTheme.primaryBlack, width: 2)),
      ),
    );
  }

  Widget _buildActionArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.borderGrey))),
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlack,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16))),
          onPressed: _isSubmitting ? null : _submitRating,
          child: _isSubmitting
              ? const CircularProgressIndicator(color: AppTheme.neonGreen)
              : const Text("GÖREVİ ONAYLA VE KAPAT",
                  style: TextStyle(
                      fontWeight: FontWeight.w900, color: AppTheme.neonGreen)),
        ),
      ),
    );
  }

  Widget _buildLockedState() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_person_rounded,
                size: 64, color: AppTheme.slateGrey),
            const SizedBox(height: 20),
            const Text("BU İŞ DAHA ÖNCE PUANLANDI",
                style: TextStyle(fontWeight: FontWeight.bold)),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("GERİ DÖN"))
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 10,
                color: AppTheme.slateGrey,
                letterSpacing: 2)),
      );
}
