import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
// GEREKSİZ IMPORT KALDIRILDI: app_colors.dart ✅
import '../../../../core/constants/location_data.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/providers/auth_provider.dart';

class CreateJobScreen extends StatefulWidget {
  const CreateJobScreen({super.key});

  @override
  State<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends State<CreateJobScreen> {
  String? selectedProvince;
  String? selectedDistrict;
  String? selectedSector;
  String? selectedSubCategory;
  String? selectedServiceType;

  bool showSectorOther = false;
  bool showSubOther = false;
  bool _isPublishing = false;

  final TextEditingController _otherSectorController = TextEditingController();
  final TextEditingController _otherSubController = TextEditingController();
  final TextEditingController _detailController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  final List<File> _selectedMedia = [];
  final List<String> _mediaUrls = [];

  final Map<String, List<String>> sectorData = {
    "Metal Makine": [
      "Lazer Kesim",
      "Plazma Kesim",
      "Abkant Pres",
      "CNC Torna",
      "Diğer"
    ],
    "Ağaç İşleme": ["Ebatlama", "Kenar Bantlama", "CNC İşlem", "Diğer"],
    "Tekstil": ["Örme Makinesi", "Dokuma Tezgahı", "Boya & Apre", "Diğer"],
    "Otomasyon": ["PLC Sistemleri", "Pano Revizyonu", "SCADA-HMI", "Diğer"],
    "Robotik Sistemler": [
      "Kaynak Robotu",
      "Paletleme Robotu",
      "Boyama Robotu",
      "Diğer"
    ],
    "Diğer": []
  };

  final List<String> serviceTypes = [
    "Genel Bakım",
    "Kurulum / Montaj",
    "Eğitim Talebi",
    "Arıza Onarım",
    "Yazılım Desteği",
    "Diğer"
  ];

  @override
  void dispose() {
    _otherSectorController.dispose();
    _otherSubController.dispose();
    _detailController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickMedia(bool isVideo) async {
    final XFile? file = isVideo
        ? await _picker.pickVideo(source: ImageSource.gallery)
        : await _picker.pickImage(
            source: ImageSource.gallery, imageQuality: 50);
    if (file != null) setState(() => _selectedMedia.add(File(file.path)));
  }

  Future<void> _uploadMediaAndPublish() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final jobProvider = Provider.of<JobProvider>(context, listen: false);

    if (authProvider.currentUser == null) return;
    if (selectedProvince == null ||
        selectedSector == null ||
        selectedServiceType == null) {
      _showWarning("Lütfen zorunlu alanları doldurunuz.");
      return;
    }

    setState(() => _isPublishing = true);

    try {
      _mediaUrls.clear();
      for (var file in _selectedMedia) {
        String ext = file.path.split('.').last;
        String name =
            "jobs/${authProvider.currentUser!.id}/${DateTime.now().millisecondsSinceEpoch}_${_selectedMedia.indexOf(file)}.$ext";
        Reference ref = FirebaseStorage.instance.ref().child(name);
        await ref.putFile(file);
        String url = await ref.getDownloadURL();
        _mediaUrls.add(url);
      }

      final newJob = JobModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title:
            "${showSectorOther ? _otherSectorController.text : selectedSector} - ${showSubOther ? _otherSubController.text : (selectedSubCategory ?? 'Genel')}"
                .toUpperCase(),
        sector: showSectorOther ? _otherSectorController.text : selectedSector!,
        subCategory: showSubOther
            ? _otherSubController.text
            : (selectedSubCategory ?? "Genel"),
        serviceType: selectedServiceType!,
        description: _detailController.text.trim(),
        customerName: authProvider.currentUser!.fullName,
        location: selectedDistrict != null
            ? "$selectedProvince / $selectedDistrict"
            : selectedProvince!,
        date: DateTime.now(),
        status: JobStatus.pending,
        price: double.tryParse(_priceController.text) ?? 0.0,
        mediaUrls: _mediaUrls,
      );

      await jobProvider.addJob(newJob);
      if (mounted) _showSuccessDialog(context);
    } catch (e) {
      _showWarning("Hata oluştu.");
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  void _showWarning(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg,
            style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: Colors.white,
                fontSize: 16)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black, size: 24),
        title: const Text("YENİ SERVİS TALEBİ",
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: Colors.black,
                letterSpacing: 4)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("OPERASYON BÖLGESİ"),
            _buildLightDropdown(
                "Şehir Seçiniz", selectedProvince, LocationData.provinces,
                (val) {
              setState(() {
                selectedProvince = val;
                selectedDistrict = null;
              });
            }),
            if (selectedProvince != null) ...[
              const SizedBox(height: 12),
              _buildLightDropdown(
                  "İlçe Seçiniz",
                  selectedDistrict,
                  LocationData.turkeyProvinceDistricts[selectedProvince!] ?? [],
                  (val) => setState(() => selectedDistrict = val)),
            ],
            const SizedBox(height: 32),
            _buildLabel("MAKİNE VE SEKTÖR BİLGİSİ"),
            _buildLightDropdown(
                "Ana Sektör", selectedSector, sectorData.keys.toList(), (val) {
              setState(() {
                selectedSector = val;
                selectedSubCategory = null;
                showSectorOther = (val == "Diğer");
              });
            }),
            if (selectedSector != null && !showSectorOther) ...[
              const SizedBox(height: 12),
              _buildLightDropdown(
                  "Makine Grubu / Alt Kategori",
                  selectedSubCategory,
                  sectorData[selectedSector!]!,
                  (val) => setState(() => selectedSubCategory = val)),
            ],
            const SizedBox(height: 32),
            _buildLabel("İŞ DETAYLARI"),
            _buildLightDropdown(
                "Servis / Talep Türü",
                selectedServiceType,
                serviceTypes,
                (val) => setState(() => selectedServiceType = val)),
            const SizedBox(height: 12),
            _buildLightInput(_detailController,
                "Arıza tanımı ve yapılması istenen iş detaylarını buraya yazınız...",
                maxLines: 5),
            const SizedBox(height: 32),
            _buildLabel("TAHMİNİ SERVİS BÜTÇESİ (₺)"),
            _buildLightInput(_priceController, "Bütçe Giriniz",
                keyboardType: TextInputType.number),
            const SizedBox(height: 32),
            _buildLabel("TEKNİK GÖRSEL VE VİDEOLAR"),
            Row(
              children: [
                _buildMediaBtn(Icons.add_a_photo_rounded, "FOTOĞRAF",
                    () => _pickMedia(false)),
                const SizedBox(width: 12),
                _buildMediaBtn(
                    Icons.videocam_rounded, "VİDEO", () => _pickMedia(true)),
              ],
            ),
            if (_selectedMedia.isNotEmpty) _buildMediaPreview(),
            const SizedBox(height: 48),
            _buildSubmitButton(),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(text,
          style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 10,
              color: Colors.black,
              letterSpacing: 2)),
    );
  }

  Widget _buildLightDropdown(String hint, String? value, List<String> items,
      Function(String?) onChanged) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          dropdownColor: Colors.white,
          hint: Text(hint,
              style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w700)),
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: Colors.black, size: 24),
          items: items
              .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item,
                      style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black,
                          fontWeight: FontWeight.w800))))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildLightInput(TextEditingController controller, String hint,
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(
            color: Colors.black, fontSize: 15, fontWeight: FontWeight.w800),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontWeight: FontWeight.w600,
              fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(18),
        ),
      ),
    );
  }

  Widget _buildMediaBtn(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFFCCFF00), size: 20),
              const SizedBox(width: 10),
              Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                      letterSpacing: 1)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaPreview() {
    return Container(
      height: 90,
      margin: const EdgeInsets.only(top: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _selectedMedia.length,
        itemBuilder: (context, index) => Container(
          width: 90,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black, width: 2),
            image: DecorationImage(
                image: FileImage(_selectedMedia[index]), fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 70,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFCCFF00),
          foregroundColor: Colors.black,
          elevation: 10,
          shadowColor: Colors.black.withValues(alpha: 0.1),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Colors.black, width: 1.5)),
        ),
        onPressed: _isPublishing ? null : _uploadMediaAndPublish,
        child: _isPublishing
            ? const CircularProgressIndicator(
                color: Colors.black, strokeWidth: 4)
            : const Text("TALEBİ SİSTEME GÖNDER",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1)),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.black, width: 2)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded,
                color: Color(0xFFCCFF00),
                size: 80,
                shadows: [Shadow(color: Colors.black, blurRadius: 2)]),
            const SizedBox(height: 20),
            const Text("İŞLEM BAŞARILI",
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: Colors.black,
                    letterSpacing: 2)),
            const SizedBox(height: 10),
            const Text(
                "Servis talebiniz incelenmek üzere teknik havuza aktarıldı.",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.black54)),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text("PANELİNE DÖN",
                    style: TextStyle(
                        color: Color(0xFFCCFF00),
                        fontWeight: FontWeight.w900,
                        fontSize: 14)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
