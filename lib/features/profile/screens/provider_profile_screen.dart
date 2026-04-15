import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/location_data.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/providers/auth_provider.dart';

class ProviderProfileScreen extends StatefulWidget {
  final bool isMasked;
  final bool isReadOnly;
  final UserModel user;

  const ProviderProfileScreen({
    super.key,
    this.isMasked = false,
    this.isReadOnly = false,
    required this.user,
  });

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class ReferenceProject {
  final TextEditingController detailController = TextEditingController();
  final TextEditingController refController = TextEditingController();
  List<File> images = []; // Yeni seçilen dosyalar
  List<String> imageUrls = []; // Firebase'deki mevcut URL'ler
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  final TextEditingController _skillInputController = TextEditingController();

  final List<ReferenceProject> _projects = [];
  List<String> _skills = [];

  String? _employmentStatus = "Maaşlı bir işte çalışıyorum";
  String? _selectedProvince;
  String? _selectedDistrict;
  bool _isSaving = false;
  late bool _currentReadOnly;

  File? _profileImage;
  String? _profileImageUrl;
  final List<String> _certificateUrls = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _currentReadOnly = true; // Her zaman kilitli başlar
    _setupControllers();
    _fetchLatestData();
  }

  void _setupControllers() {
    String fullName = widget.user.fullName.trim();
    List<String> nameParts = fullName.split(' ');
    _firstNameController = TextEditingController(
        text: nameParts.isNotEmpty ? nameParts.first : "");
    _lastNameController = TextEditingController(
        text: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : "");
    _phoneController = TextEditingController(text: widget.user.phone);
    _bioController = TextEditingController(text: widget.user.bio ?? "");
    _profileImageUrl = widget.user.profileImageUrl;
    _initializeLocation(widget.user.location);
  }

  void _initializeLocation(String? location) {
    if (location != null && location.contains(" / ")) {
      final parts = location.split(" / ");
      _selectedProvince = parts[0].trim();
      _selectedDistrict = parts[1].trim();
    } else {
      _selectedProvince = location?.trim();
    }
  }

  Future<void> _fetchLatestData() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.id)
          .get();
      if (doc.exists && doc.data() != null) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        setState(() {
          String fName = data['fullName'] ?? "";
          List<String> parts = fName.trim().split(' ');
          _firstNameController.text = parts.isNotEmpty ? parts.first : "";
          _lastNameController.text =
              parts.length > 1 ? parts.sublist(1).join(' ') : "";
          _skills = List<String>.from(data['skills'] ?? []);
          _profileImageUrl = data['profileImageUrl'];
          _bioController.text = data['bio'] ?? "";
          _phoneController.text = data['phone'] ?? "";
          _employmentStatus =
              data['employmentStatus'] ?? "Maaşlı bir işte çalışıyorum";
          _initializeLocation(data['location']);
          _certificateUrls.clear();
          _certificateUrls
              .addAll(List<String>.from(data['certifications'] ?? []));
          if (data['projects'] != null) {
            _projects.clear();
            for (var p in data['projects']) {
              var proj = ReferenceProject();
              proj.detailController.text = p['detail'] ?? "";
              proj.refController.text = p['reference'] ?? "";
              proj.imageUrls = List<String>.from(p['images'] ?? []);
              _projects.add(proj);
            }
          }
        });
      }
    } catch (e) {
      debugPrint("🚨 Veri çekme hatası: $e");
    }
    if (_projects.isEmpty) {
      _projects.add(ReferenceProject());
    }
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // 1. Profil Resmini Yükle
      if (_profileImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('users/${widget.user.id}/avatar.jpg');
        await ref.putFile(_profileImage!);
        _profileImageUrl = await ref.getDownloadURL();
      }

      // 2. Proje Fotoğraflarını Yükle (Döngü) ✅
      for (var project in _projects) {
        if (project.images.isNotEmpty) {
          for (var file in project.images) {
            String fileName =
                "proj_${DateTime.now().millisecondsSinceEpoch}.jpg";
            final ref = FirebaseStorage.instance
                .ref()
                .child('users/${widget.user.id}/projects/$fileName');
            await ref.putFile(file);
            String url = await ref.getDownloadURL();
            project.imageUrls.add(url);
          }
          project.images.clear(); // Yüklenenleri temizle
        }
      }

      List<Map<String, dynamic>> projectsData = _projects
          .map((p) => {
                'detail': p.detailController.text.trim(),
                'reference': p.refController.text.trim(),
                'images': p.imageUrls,
              })
          .toList();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.id)
          .set({
        'fullName':
            "${_firstNameController.text.trim()} ${_lastNameController.text.trim()}",
        'phone': _phoneController.text.trim(),
        'bio': _bioController.text.trim(),
        'location': "${_selectedProvince ?? ""} / ${_selectedDistrict ?? ""}",
        'skills': _skills,
        'profileImageUrl': _profileImageUrl,
        'projects': projectsData,
        'employmentStatus': _employmentStatus,
        'certifications': _certificateUrls,
      }, SetOptions(merge: true));

      await authProvider.loadCurrentUser();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            backgroundColor: AppTheme.primaryBlack,
            content: Text("PROFİL VE PROJELER GÜNCELLENDİ ✅",
                style: TextStyle(
                    color: AppTheme.neonGreen, fontWeight: FontWeight.bold))));
        setState(() => _currentReadOnly = true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Hata: $e")));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _openPdf(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- YETKİ KONTROLÜ: MÜŞTERİ EDİTLEYEMEZ! --- ✅
    final bool isMyProfile =
        widget.user.id == context.read<AuthProvider>().currentUser?.id;

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          _currentReadOnly ? "UZMAN PROFİLİ" : "PROFİLİ DÜZENLE",
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: AppTheme.primaryBlack),
        ),
        iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
        actions: [
          if (isMyProfile && widget.isReadOnly == false)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: IconButton(
                onPressed: () {
                  setState(() => _currentReadOnly = !_currentReadOnly);
                },
                icon: Icon(
                  _currentReadOnly
                      ? Icons.lock_outline_rounded
                      : Icons.lock_open_rounded,
                  color: _currentReadOnly
                      ? AppTheme.slateGrey
                      : AppTheme.neonGreen,
                  size: 26,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          _buildLightProfileHeaderSection(),
          const SizedBox(height: 24),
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
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle("KİMLİK BİLGİLERİ"),
                    _buildLightFieldOrText(
                        "Ad", _firstNameController.text, _firstNameController),
                    _buildLightFieldOrText(
                        "Soyad", _lastNameController.text, _lastNameController),
                    _buildLightFieldOrText("İletişim Numarası",
                        _phoneController.text, _phoneController),
                    _buildLightLocationInfo(),
                    const SizedBox(height: 32),
                    _sectionTitle("ÇALIŞMA DURUMU"),
                    _buildLightEmploymentInfo(),
                    const SizedBox(height: 32),
                    _sectionTitle("MESLEKİ ÖZET (BİO)"),
                    _buildLightFieldOrText(
                        "Uzman Hakkında", _bioController.text, _bioController,
                        maxLines: 5),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _sectionTitle("REFERANS PROJELER VE İŞLER"),
                        if (!_currentReadOnly)
                          IconButton(
                            onPressed: () => setState(
                                () => _projects.add(ReferenceProject())),
                            icon: const Icon(Icons.add_circle_outline_rounded,
                                color: AppTheme.primaryBlack, size: 28),
                          ),
                      ],
                    ),
                    ..._projects.asMap().entries.map((entry) =>
                        _buildLightProjectItem(entry.key, entry.value)),
                    const SizedBox(height: 32),
                    _sectionTitle("UZMANLIK ALANLARI"),
                    _buildLightSkillArea(),
                    const SizedBox(height: 32),
                    _buildLightBelgeListesi(),
                    if (!_currentReadOnly) ...[
                      const SizedBox(height: 48),
                      _buildLightSaveButton(),
                    ],
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightFieldOrText(
      String label, String value, TextEditingController controller,
      {int maxLines = 1}) {
    if (_currentReadOnly) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.offWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderGrey),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(),
                  style: const TextStyle(
                      color: AppTheme.slateGrey,
                      fontSize: 9,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(value.isEmpty ? "Belirtilmemiş" : value,
                  style: const TextStyle(
                      color: AppTheme.primaryBlack,
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
    }
    return _buildLightTextField(controller, label, "", maxLines: maxLines);
  }

  Widget _buildLightTextField(
      TextEditingController controller, String label, String hint,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(
            fontSize: 14,
            color: AppTheme.primaryBlack,
            fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          labelText: label.toUpperCase(),
          labelStyle: const TextStyle(
              color: AppTheme.slateGrey,
              fontSize: 10,
              fontWeight: FontWeight.w900),
          hintText: hint,
          filled: true,
          fillColor: AppTheme.offWhite,
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppTheme.borderGrey)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide:
                  const BorderSide(color: AppTheme.primaryBlack, width: 1.5)),
        ),
      ),
    );
  }

  Widget _buildLightLocationInfo() {
    if (_currentReadOnly) {
      return _buildLightFieldOrText(
          "Konum",
          "${_selectedProvince ?? ''} / ${_selectedDistrict ?? ''}",
          TextEditingController());
    }
    return Column(
      children: [
        _buildLightDropdown(
            LocationData.provinces,
            _selectedProvince,
            "İl Seçiniz",
            (v) => setState(() {
                  _selectedProvince = v;
                  _selectedDistrict = null;
                })),
        const SizedBox(height: 12),
        _buildLightDropdown(
            LocationData.turkeyProvinceDistricts[_selectedProvince] ?? [],
            _selectedDistrict,
            "İlçe Seçiniz",
            (v) => setState(() => _selectedDistrict = v)),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildLightDropdown(List<String> items, String? val, String hint,
      Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      dropdownColor: Colors.white,
      initialValue: (val != null && items.contains(val)) ? val : null,
      hint: Text(hint,
          style: const TextStyle(color: AppTheme.slateGrey, fontSize: 13)),
      items: items
          .map((s) => DropdownMenuItem(
              value: s,
              child: Text(s,
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.primaryBlack,
                      fontWeight: FontWeight.w600))))
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppTheme.offWhite,
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.borderGrey)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.primaryBlack)),
      ),
    );
  }

  Widget _buildLightEmploymentInfo() {
    if (_currentReadOnly) {
      return _buildLightFieldOrText(
          "Statü", _employmentStatus ?? "", TextEditingController());
    }
    return _buildLightDropdown([
      "Maaşlı bir işte çalışıyorum",
      "Sadece Freelance (Bağımsız)",
      "Maaşlı + Freelance",
      "Kendi İş Yerim Var"
    ], _employmentStatus, "Çalışma Durumu",
        (v) => setState(() => _employmentStatus = v));
  }

  Widget _buildLightSkillArea() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (!_currentReadOnly)
        Row(children: [
          Expanded(
              child: _buildLightTextField(
                  _skillInputController, "Yeni Uzmanlık Ekle", "PLC, CNC...")),
          IconButton(
              onPressed: _addSkill,
              icon: const Icon(Icons.add_box_rounded,
                  color: AppTheme.primaryBlack, size: 32)),
        ]),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _skills
            .map((skill) => Chip(
                  label: Text(skill,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.primaryBlack)),
                  backgroundColor: AppTheme.neonGreen,
                  side:
                      const BorderSide(color: AppTheme.primaryBlack, width: 1),
                  onDeleted: _currentReadOnly
                      ? null
                      : () => setState(() => _skills.remove(skill)),
                  deleteIconColor: AppTheme.primaryBlack,
                ))
            .toList(),
      )
    ]);
  }

  Widget _buildLightBelgeListesi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle("BELGELER (CV VE SERTİFİKALAR)"),
        if (!_currentReadOnly)
          InkWell(
            onTap: _pickPdfFile,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.offWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppTheme.primaryBlack,
                    width: 1.5,
                    style: BorderStyle.solid),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.upload_file_rounded, color: AppTheme.primaryBlack),
                  SizedBox(width: 12),
                  Text("YENİ PDF BELGE/CV YÜKLE",
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          color: AppTheme.primaryBlack)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        ..._certificateUrls.map((url) => _lightBelgeKarti(url)),
      ],
    );
  }

  Widget _lightBelgeKarti(String url) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderGrey)),
      child: ListTile(
        onTap: () => _openPdf(url),
        leading:
            const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent),
        title: const Text("SERTİFİKA / CV",
            style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
                color: AppTheme.primaryBlack)),
        subtitle: const Text("Görüntülemek için dokunun",
            style: TextStyle(fontSize: 10, color: AppTheme.slateGrey)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!_currentReadOnly)
              IconButton(
                  icon: const Icon(Icons.delete_forever_rounded,
                      color: Colors.redAccent, size: 20),
                  onPressed: () =>
                      setState(() => _certificateUrls.remove(url))),
            const Icon(Icons.open_in_new_rounded,
                size: 18, color: AppTheme.primaryBlack),
          ],
        ),
      ),
    );
  }

  Widget _buildLightProfileHeaderSection() {
    return Center(
      child: Column(
        children: [
          Stack(children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primaryBlack, width: 2.5)),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: AppTheme.offWhite,
                backgroundImage: (_profileImage != null
                    ? FileImage(_profileImage!)
                    : (_profileImageUrl != null && _profileImageUrl!.isNotEmpty
                        ? NetworkImage(_profileImageUrl!)
                        : null)) as ImageProvider?,
                child: (_profileImage == null &&
                        (_profileImageUrl == null || _profileImageUrl!.isEmpty))
                    ? const Icon(Icons.person_rounded,
                        size: 60, color: AppTheme.slateGrey)
                    : null,
              ),
            ),
            if (!_currentReadOnly)
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _pickProfileImage,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: AppTheme.neonGreen,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppTheme.primaryBlack, width: 2)),
                    child: const Icon(Icons.camera_enhance_rounded,
                        size: 20, color: AppTheme.primaryBlack),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_rounded,
                  color: Color(0xFFF59E0B), size: 24),
              const SizedBox(width: 6),
              Text(
                (widget.user.rating).toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryBlack,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "(${widget.user.reviewCount} Değerlendirme)",
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.slateGrey,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLightProjectItem(int index, ReferenceProject project) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.borderGrey, width: 1.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: AppTheme.primaryBlack,
                borderRadius: BorderRadius.circular(6)),
            child: Text("PROJE #${index + 1}",
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 9,
                    color: AppTheme.neonGreen,
                    letterSpacing: 1)),
          ),
          const Spacer(),
          if (_projects.length > 1 && !_currentReadOnly)
            IconButton(
                onPressed: () => setState(() => _projects.removeAt(index)),
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.redAccent, size: 22))
        ]),
        const SizedBox(height: 20),
        if (_currentReadOnly) ...[
          _buildLightFieldOrText("İş Özeti", project.detailController.text,
              project.detailController,
              maxLines: 5),
          _buildLightFieldOrText(
              "Referans", project.refController.text, project.refController),
        ] else ...[
          _buildLightTextField(project.detailController, "İş Özeti", ""),
          _buildLightTextField(project.refController, "Referans", ""),
        ],
        _buildLightProjectImagePicker(index, project),
      ]),
    );
  }

  Widget _buildLightProjectImagePicker(
      int projectIndex, ReferenceProject project) {
    // Hem kayıtlı URL'leri hem de yeni seçilen File'ları birleştirip gösteriyoruz ✅
    int totalItems = project.imageUrls.length +
        project.images.length +
        (_currentReadOnly ? 0 : 1);

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: totalItems,
        itemBuilder: (context, i) {
          if (!_currentReadOnly && i == 0) {
            return GestureDetector(
              onTap: () => _pickProjectImages(projectIndex),
              child: Container(
                width: 90,
                margin: const EdgeInsets.only(right: 12, top: 10),
                decoration: BoxDecoration(
                    color: AppTheme.offWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppTheme.borderGrey, style: BorderStyle.solid)),
                child: const Icon(Icons.add_a_photo_rounded,
                    size: 24, color: AppTheme.slateGrey),
              ),
            );
          }

          int adjI = _currentReadOnly ? i : i - 1;

          // Eğer index URL listesindeyse (Mevcut resim)
          if (adjI < project.imageUrls.length) {
            return GestureDetector(
              onTap: () => _showFullImagePreview(project.imageUrls[adjI]),
              child: _imageContainer(NetworkImage(project.imageUrls[adjI])),
            );
          }
          // Eğer index yeni seçilen File listesindeyse
          else {
            int fileIndex = adjI - project.imageUrls.length;
            return GestureDetector(
              onTap: () => _showFullImagePreview(project.images[fileIndex]),
              child: _imageContainer(FileImage(project.images[fileIndex])),
            );
          }
        },
      ),
    );
  }

  Widget _imageContainer(ImageProvider provider) {
    return Container(
      width: 90,
      margin: const EdgeInsets.only(right: 12, top: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
        image: DecorationImage(image: provider, fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildLightSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlack,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16))),
        onPressed: _isSaving ? null : _handleSave,
        child: _isSaving
            ? const CircularProgressIndicator(color: AppTheme.neonGreen)
            : const Text("PROFİLİ KAYDET VE KİLİTLE",
                style: TextStyle(
                    color: AppTheme.neonGreen,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    fontSize: 13)),
      ),
    );
  }

  void _addSkill() {
    if (_skillInputController.text.trim().isNotEmpty) {
      setState(() {
        _skills.add(_skillInputController.text.trim());
        _skillInputController.clear();
      });
    }
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(title,
          style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: AppTheme.slateGrey,
              fontSize: 10,
              letterSpacing: 2)),
    );
  }

  Future<void> _pickProjectImages(int index) async {
    try {
      final List<XFile> picked = await _picker.pickMultiImage(imageQuality: 40);
      if (picked.isNotEmpty) {
        setState(() {
          // Dosyaları projenin geçici listesine ekle
          _projects[index]
              .images
              .addAll(picked.map((x) => File(x.path)).toList());
        });
      }
    } catch (e) {
      debugPrint("🚨 Fotoğraf seçim hatası: $e");
    }
  }

  Future<void> _pickProfileImage() async {
    final XFile? image =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 40);
    if (image != null) setState(() => _profileImage = File(image.path));
  }

  void _showFullImagePreview(dynamic imageSource) {
    showDialog(
        context: context,
        builder: (context) => Dialog(
            backgroundColor: Colors.transparent,
            child: Stack(alignment: Alignment.center, children: [
              GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(color: Colors.black.withValues(alpha: 0.9))),
              imageSource is String
                  ? Image.network(imageSource)
                  : (imageSource is File
                      ? Image.file(imageSource)
                      : const SizedBox()),
              Positioned(
                  top: 20,
                  right: 20,
                  child: IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white, size: 30),
                      onPressed: () => Navigator.pop(context)))
            ])));
  }

  Future<void> _pickPdfFile() async {
    FilePickerResult? result = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null) {
      File file = File(result.files.single.path!);
      setState(() => _isSaving = true);
      try {
        final ref = FirebaseStorage.instance
            .ref()
            .child('users/${widget.user.id}/certs/${result.files.single.name}');
        await ref.putFile(file);
        String downloadUrl = await ref.getDownloadURL();
        setState(() => _certificateUrls.add(downloadUrl));
      } catch (e) {
        debugPrint("PDF Yükleme Hatası: $e");
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }
}
