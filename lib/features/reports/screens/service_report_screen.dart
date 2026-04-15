import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/job_provider.dart';
import '../../../core/models/job_model.dart';

class ServiceReportScreen extends StatefulWidget {
  final String jobId;
  const ServiceReportScreen({super.key, required this.jobId});

  @override
  State<ServiceReportScreen> createState() => _ServiceReportScreenState();
}

class _ServiceReportScreenState extends State<ServiceReportScreen> {
  final TextEditingController _actionController = TextEditingController();
  final TextEditingController _partsController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  final List<File> _beforeFiles = [];
  final List<File> _afterFiles = [];
  bool _isSubmitting = false;

  // --- MÜHÜRLENMİŞ GÜVENLİ SEÇİM --- ✅
  Future<void> _pickMedia(bool isBefore) async {
    debugPrint(
        "🚀 [DEBUG] Butona tıklandı. isBefore: $isBefore"); // Terminalden kontrol et

    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.camera, // Varsayılan kamera
        imageQuality: 30,
        maxWidth: 1000,
      );

      if (file != null) {
        debugPrint("📸 [DEBUG] Resim başarıyla alındı: ${file.path}");
        setState(() {
          if (isBefore) {
            _beforeFiles.add(File(file.path));
          } else {
            _afterFiles.add(File(file.path));
          }
        });
      } else {
        debugPrint(
            "⚠️ [DEBUG] Resim seçimi kullanıcı tarafından iptal edildi.");
      }
    } catch (e) {
      debugPrint("🚨 [DEBUG] Kamera hatası: $e");
    }
  }

  // Firebase yükleme motoru (aynı kalıyor)
  Future<List<String>> _uploadFiles(List<File> files, String folder) async {
    List<String> urls = [];
    for (var i = 0; i < files.length; i++) {
      String fileName =
          "${folder}_${DateTime.now().millisecondsSinceEpoch}_$i.jpg";
      Reference ref = FirebaseStorage.instance
          .ref()
          .child("jobs/${widget.jobId}/reports/$fileName");
      await ref.putFile(files[i]);
      urls.add(await ref.getDownloadURL());
    }
    return urls;
  }

  Future<void> _submitReport() async {
    if (_actionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lütfen işlem detaylarını yazın.")));
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      List<String> beforeUrls = await _uploadFiles(_beforeFiles, "before");
      List<String> afterUrls = await _uploadFiles(_afterFiles, "after");
      final report = ServiceReportModel(
        workDone: _actionController.text.trim(),
        replacedParts: _partsController.text.trim(),
        beforeImages: beforeUrls,
        afterImages: afterUrls,
        timestamp: DateTime.now(),
      );
      await FirebaseFirestore.instance
          .collection('jobs')
          .doc(widget.jobId)
          .update({
        'serviceReport': report.toMap(),
        'status': JobStatus.reportSent.name,
      });
      if (mounted) {
        await context
            .read<JobProvider>()
            .updateStatus(widget.jobId, JobStatus.reportSent);
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Hata: $e")));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryAntrasit,
        title: const Text("Servis Teslim Raporu",
            style: TextStyle(color: Colors.white, fontSize: 14)),
      ),
      body: _isSubmitting
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.neonGreen))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader("Yapılan İşlemler (Zorunlu)"),
                  _inputField(_actionController, "Neler yapıldı?"),
                  const SizedBox(height: 30),

                  // --- RADİKAL DEĞİŞİKLİK: ARTIK STANDART BUTON KULLANIYORUZ --- ✅
                  _sectionHeader("İş Öncesi Fotoğraflar"),
                  _buildDirectButton(_beforeFiles, true),

                  const SizedBox(height: 25),

                  _sectionHeader("İş Sonrası Fotoğraflar"),
                  _buildDirectButton(_afterFiles, false),

                  const SizedBox(height: 50),
                  _buildSubmitButton(),
                ],
              ),
            ),
    );
  }

  // --- %100 TIKLAMA GARANTİLİ YENİ BUTON --- ✅
  Widget _buildDirectButton(List<File> files, bool isBefore) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          height: 65,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryAntrasit,
              elevation: 0,
              side: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => _pickMedia(isBefore), // Kesin tetikleyici ✅
            icon: const Icon(Icons.add_a_photo_outlined, size: 24),
            label: Text(isBefore ? "ÖNCESİ RESMİ ÇEK" : "SONRASI RESMİ ÇEK",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ),
        if (files.isNotEmpty)
          Container(
            height: 80,
            margin: const EdgeInsets.only(top: 15),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: files.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(files[index],
                      width: 80, height: 80, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _sectionHeader(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11,
                color: Colors.blueGrey)),
      );

  Widget _inputField(TextEditingController controller, String hint) =>
      TextField(
        controller: controller,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200)),
        ),
      );

  Widget _buildSubmitButton() => SizedBox(
        width: double.infinity,
        height: 60,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepNeonGreen,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          onPressed: _submitReport,
          child: const Text("MÜŞTERİYE GÖNDER",
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      );
}
