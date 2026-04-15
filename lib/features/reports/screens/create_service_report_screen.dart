import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/models/job_model.dart';

class CreateServiceReportScreen extends StatefulWidget {
  final String jobId;
  final VoidCallback? onReportSent;

  const CreateServiceReportScreen({
    super.key,
    required this.jobId,
    this.onReportSent,
  });

  @override
  State<CreateServiceReportScreen> createState() =>
      _CreateServiceReportScreenState();
}

class _CreateServiceReportScreenState extends State<CreateServiceReportScreen> {
  final TextEditingController _detectionController = TextEditingController();
  final TextEditingController _actionsController = TextEditingController();
  final TextEditingController _partsController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  File? _beforeImage;
  File? _afterImage;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  @override
  void dispose() {
    _detectionController.dispose();
    _actionsController.dispose();
    _partsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleImageSelection(bool isBefore) async {
    FocusScope.of(context).unfocus();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded,
                  color: AppTheme.primaryBlack),
              title: const Text('Kamerayı Kullan',
                  style: TextStyle(
                      color: AppTheme.primaryBlack,
                      fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(isBefore, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: AppTheme.primaryBlack),
              title: const Text('Galeriden Seç',
                  style: TextStyle(
                      color: AppTheme.primaryBlack,
                      fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(isBefore, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(bool isBefore, ImageSource source) async {
    try {
      final XFile? pickedFile =
          await _picker.pickImage(source: source, imageQuality: 50);
      if (pickedFile != null) {
        setState(() {
          if (isBefore) {
            _beforeImage = File(pickedFile.path);
          } else {
            _afterImage = File(pickedFile.path);
          }
        });
      }
    } catch (e) {
      debugPrint("🚨 Görsel seçim hatası: $e");
    }
  }

  Future<String?> _uploadFile(File file, String type) async {
    try {
      String fileName =
          "${widget.jobId}_${type}_${DateTime.now().millisecondsSinceEpoch}.jpg";
      Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('reports/${widget.jobId}/$fileName');

      // Upload task ile dosyayı mühürle
      UploadTask uploadTask = storageRef.putFile(file);
      TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint("🚨 Yükleme hatası ($type): $e");
      return null;
    }
  }

  Future<void> _confirmAndSend(
      BuildContext context, JobProvider provider) async {
    if (_actionsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Yapılan işlemler kısmını doldurmak zorunludur.")));
      return;
    }

    setState(() => _isUploading = true);

    try {
      // --- FOTOĞRAF YÜKLEME MOTORU: ÖNCESİ VE SONRASI AYRIŞTIRILDI --- ✅
      String? beforeUrl = _beforeImage != null
          ? await _uploadFile(_beforeImage!, "before")
          : null;
      String? afterUrl =
          _afterImage != null ? await _uploadFile(_afterImage!, "after") : null;

      final report = ServiceReportModel(
        workDone:
            "TESPİT:\n${_detectionController.text}\n\nYAPILANLAR:\n${_actionsController.text}"
                .trim(),
        replacedParts: _partsController.text.trim(),
        suggestions: _notesController.text.trim(),
        // Listeler doğru şekilde mühürlendi
        beforeImages: beforeUrl != null ? [beforeUrl] : [],
        afterImages: afterUrl != null ? [afterUrl] : [],
        timestamp: DateTime.now(),
      );

      await provider.updateStatus(widget.jobId, JobStatus.reportSent,
          report: report);
      if (widget.onReportSent != null) widget.onReportSent!();

      if (context.mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: AppTheme.neonGreen,
          content: Text("Servis raporu başarıyla iletildi.",
              style: TextStyle(
                  color: AppTheme.primaryBlack, fontWeight: FontWeight.bold)),
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Gönderim hatası: $e")));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();
    final job = jobProvider.allJobs.firstWhere((j) => j.id == widget.jobId);

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "TEKNİK SERVİS RAPORU",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: AppTheme.primaryBlack),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              _buildLightInfoCard(job),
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
                          blurRadius: 15,
                          offset: Offset(0, -5))
                    ],
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel("ARIZA TESPİTİ VE NEDENİ"),
                        _reportTextField(_detectionController,
                            "Arızanın kaynağını ve nedenini belirtin"),
                        const SizedBox(height: 24),
                        _sectionLabel("YAPILAN İŞLEMLER (ZORUNLU)"),
                        _reportTextField(_actionsController,
                            "Bakım ve onarım detaylarını yazın",
                            maxLines: 4),
                        const SizedBox(height: 24),
                        _sectionLabel("DEĞİŞEN PARÇALAR"),
                        _reportTextField(_partsController,
                            "Varsa değişen endüstriyel parçaları listeleyin",
                            maxLines: 2),
                        const SizedBox(height: 24),
                        _sectionLabel("TEKNİK TAVSİYELER"),
                        _reportTextField(_notesController,
                            "Müşteri için koruyucu önlemler ve tavsiyeler"),
                        const SizedBox(height: 32),
                        _sectionLabel("GÖRSEL KANITLAR (ÖNCESİ / SONRASI)"),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _photoPickerBox("İŞLEM ÖNCESİ", _beforeImage,
                                () => _handleImageSelection(true)),
                            const SizedBox(width: 16),
                            _photoPickerBox("İŞLEM SONRASI", _afterImage,
                                () => _handleSelectionAfter()),
                          ],
                        ),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildSubmitArea(context, jobProvider)),
          if (_isUploading) _buildLoadingOverlay(),
        ],
      ),
    );
  }

  // Yardımcı metod: İş sonrası seçim için
  void _handleSelectionAfter() => _handleImageSelection(false);

  Widget _buildSubmitArea(BuildContext context, JobProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.borderGrey)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlack,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed:
              _isUploading ? null : () => _confirmAndSend(context, provider),
          child: const Text("RAPORU MÜŞTERİ ONAYINA GÖNDER",
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  color: AppTheme.neonGreen)),
        ),
      ),
    );
  }

  Widget _photoPickerBox(String label, File? imageFile, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppTheme.offWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderGrey, width: 1.5),
          ),
          child: imageFile != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.file(imageFile, fit: BoxFit.cover))
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_a_photo_rounded,
                        color: AppTheme.slateGrey, size: 28),
                    const SizedBox(height: 8),
                    Text(label,
                        style: const TextStyle(
                            fontSize: 9,
                            color: AppTheme.slateGrey,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.white
          .withValues(alpha: 0.9), // deprecated withOpacity düzeltildi ✅
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
                color: AppTheme.primaryBlack, strokeWidth: 3),
            SizedBox(height: 24),
            Text("RAPOR MÜHÜRLENİYOR...",
                style: TextStyle(
                    color: AppTheme.primaryBlack,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildLightInfoCard(JobModel job) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderGrey, width: 1.5)),
            child: const Icon(Icons.precision_manufacturing_rounded,
                color: AppTheme.primaryBlack, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.title.toUpperCase(),
                    style: const TextStyle(
                        color: AppTheme.primaryBlack,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: 0.5)),
                Text("MÜŞTERİ: ${job.customerName.toUpperCase()}",
                    style: const TextStyle(
                        fontSize: 9,
                        color: AppTheme.slateGrey,
                        fontWeight: FontWeight.w900)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(label,
          style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 10,
              color: AppTheme.slateGrey,
              letterSpacing: 1)),
    );
  }

  Widget _reportTextField(TextEditingController controller, String hint,
      {int maxLines = 3}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(
          fontSize: 14,
          color: AppTheme.primaryBlack,
          fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            fontSize: 13,
            color: AppTheme.slateGrey,
            fontWeight: FontWeight.normal),
        filled: true,
        fillColor: AppTheme.offWhite,
        contentPadding: const EdgeInsets.all(20),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide:
                const BorderSide(color: AppTheme.borderGrey, width: 1.5)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide:
                const BorderSide(color: AppTheme.primaryBlack, width: 1.5)),
      ),
    );
  }
}
