import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/location_data.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/providers/auth_provider.dart';

class ProviderEditProfileScreen extends StatefulWidget {
  final UserModel user;
  final bool isReadOnly;

  const ProviderEditProfileScreen({
    super.key,
    required this.user,
    this.isReadOnly = false,
  });

  @override
  State<ProviderEditProfileScreen> createState() =>
      _ProviderEditProfileScreenState();
}

class ReferenceProject {
  final TextEditingController detailController = TextEditingController();
  final TextEditingController refController = TextEditingController();
  List<File> images = [];
  List<String> imageUrls = [];
}

class _ProviderEditProfileScreenState extends State<ProviderEditProfileScreen> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  final TextEditingController _skillInputController = TextEditingController();

  final List<ReferenceProject> _projects = [];
  List<String> _skills = [];
  String? _selectedProvince;
  String? _selectedDistrict;
  bool _isSaving = false;

  File? _profileImage;
  String? _profileImageUrl;
  final List<String> _certificateUrls = [];
  final List<PlatformFile> _newCertificates = [];

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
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
        if (!mounted) return;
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
      debugPrint("🚨 Senkronizasyon hatası: $e");
    }
    if (_projects.isEmpty) {
      _projects.add(ReferenceProject());
    }
  }

  void _showFullImage(dynamic imageSource) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black.withValues(alpha: 0.8),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imageSource is String
                  ? Image.network(imageSource, fit: BoxFit.contain)
                  : Image.file(imageSource as File, fit: BoxFit.contain),
            ),
            Positioned(
              top: 20,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 35),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUserId = authProvider.currentUser?.id;

    // --- KİLİT MEKANİZMASI --- ✅
    final bool forceReadOnly =
        widget.isReadOnly || (currentUserId != widget.user.id);

    Widget content = SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildAvatarSection(forceReadOnly),
          _buildRatingSummary(),
          const SizedBox(height: 30),
          _buildModernTextField(
              _firstNameController, "İsim", "Adınız", forceReadOnly),
          _buildModernTextField(
              _lastNameController, "Soyisim", "Soyadınız", forceReadOnly),
          _buildModernTextField(
              _phoneController, "Telefon", "05xx xxx xx xx", forceReadOnly,
              type: TextInputType.phone),
          _buildLocationDropdowns(forceReadOnly),
          _buildModernTextField(_bioController, "Teknik Özet & Hakkımda",
              "Deneyimlerinizi detaylandırın...", forceReadOnly,
              maxLines: 5),
          const Divider(height: 40),
          _buildSectionHeader("YETKİNLİKLER"),
          _buildSkillsWrap(forceReadOnly),
          const SizedBox(height: 30),
          _buildSectionHeader("PROJELER & REFERANSLAR",
              onAdd: forceReadOnly
                  ? null
                  : () => setState(() => _projects.add(ReferenceProject()))),
          ..._projects
              .asMap()
              .entries
              .map((e) => _buildProjectCard(e.key, e.value, forceReadOnly)),
          const SizedBox(height: 20),
          _buildDinamikCertificateList(forceReadOnly),
          const Divider(height: 60),
          _buildReviewsSection(),
          const SizedBox(height: 40),
          if (!forceReadOnly) _buildSaveButton(),
          const SizedBox(height: 100),
        ],
      ),
    );

    if (forceReadOnly) {
      return Container(color: AppColors.background, child: content);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryAntrasit,
        title: const Text("PROFİLİ DÜZENLE",
            style: TextStyle(
                color: Colors.white, fontSize: 14, letterSpacing: 1.2)),
        centerTitle: true,
      ),
      body: content,
    );
  }

  Widget _buildRatingSummary() {
    return Column(
      children: [
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 24),
            const SizedBox(width: 6),
            Text(
              widget.user.rating.toStringAsFixed(1),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(width: 8),
            Text(
              "(${widget.user.reviewCount} Değerlendirme)",
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReviewsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("MÜŞTERİ DEĞERLENDİRMELERİ"),
        const SizedBox(height: 10),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('jobs')
              .where('providerName', isEqualTo: widget.user.fullName)
              .where('isRated', isEqualTo: true)
              .orderBy('date', descending: true)
              .limit(10)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: LinearProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _buildEmptyReviewPlaceholder();
            }

            return Column(
              children: snapshot.data!.docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return _buildReviewItem(data);
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildReviewItem(Map<String, dynamic> data) {
    String rawName = data['customerName'] ?? "Müşteri";
    String maskedName = rawName
        .split(' ')
        .map((e) => e.isNotEmpty ? "${e[0]}***" : "")
        .join(' ');

    double rating = (data['ratingValue'] ?? 5.0).toDouble();
    String comment = data['ratingComment'] ?? "";
    DateTime date = (data['date'] as Timestamp).toDate();

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(maskedName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13)),
              Text(DateFormat('dd.MM.yyyy').format(date),
                  style: const TextStyle(color: Colors.grey, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(
                5,
                (index) => Icon(
                      index < rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: Colors.amber,
                      size: 14,
                    )),
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(comment,
                style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    fontStyle: FontStyle.italic)),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyReviewPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Text("Henüz değerlendirme yapılmamış.",
            style: TextStyle(color: Colors.grey, fontSize: 12)),
      ),
    );
  }

  // --- KAYDETME MOTORU GÜNCELLENDİ --- ✅
  Future<void> _handleSave() async {
    if (widget.isReadOnly) return;

    if (_firstNameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Lütfen isim ve telefon bilgilerini doldurun.")),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      if (_profileImage != null) {
        _profileImageUrl = await _uploadFile(
            _profileImage!, 'users/${widget.user.id}/avatar.jpg');
      }

      for (var file in _newCertificates) {
        if (file.path != null) {
          String pathType =
              file.name.toLowerCase().contains('cv') ? 'cvs' : 'certs';
          String? url = await _uploadFile(File(file.path!),
              'users/${widget.user.id}/$pathType/${file.name}');
          if (url != null) _certificateUrls.add(url);
        }
      }

      // --- PROJE FOTOĞRAFLARINI STORAGE'A YÜKLE --- ✅
      List<Map<String, dynamic>> projectsData = [];
      for (var p in _projects) {
        for (var localImg in p.images) {
          String? url = await _uploadFile(localImg,
              'users/${widget.user.id}/projects/${DateTime.now().millisecondsSinceEpoch}_${localImg.path.split('/').last}');
          if (url != null) {
            p.imageUrls.add(url); // URL'yi asıl listeye ekle
          }
        }
        p.images.clear(); // Yüklenen yerel kopyaları temizle

        projectsData.add({
          'detail': p.detailController.text.trim(),
          'reference': p.refController.text.trim(),
          'images': p.imageUrls
        });
      }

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
        'certifications': _certificateUrls,
        'projects': projectsData,
      }, SetOptions(merge: true));

      await authProvider.loadCurrentUser();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            backgroundColor: Colors.green,
            content: Text("Profil başarıyla mühürlendi! ✅")));
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint("🚨 Kayıt hatası: $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildDinamikCertificateList(bool lock) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("RESMİ BELGELER (CV & SERTİFİKALAR)"),
        if (!lock)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 15),
            child: OutlinedButton.icon(
              onPressed: _pickCertificate,
              icon: const Icon(Icons.add_circle_outline,
                  color: AppColors.deepNeonGreen),
              label: const Text("YENİ PDF BELGE EKLE",
                  style: TextStyle(
                      color: AppColors.primaryAntrasit,
                      fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                side:
                    const BorderSide(color: AppColors.deepNeonGreen, width: 2),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ..._certificateUrls.map((url) {
          String fileName =
              Uri.decodeFull(url.split('/').last.split('?').first);
          bool isCV = fileName.toLowerCase().contains('cv');
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300)),
            child: ListTile(
              leading: Icon(Icons.picture_as_pdf,
                  color: isCV ? Colors.blue : Colors.red),
              title: Text(isCV ? "PROFESYONEL CV" : "Sertifika / Belge",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: Text(fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.open_in_new,
                        color: Colors.blue, size: 20),
                    onPressed: () => _openPdf(url),
                  ),
                  if (!lock)
                    IconButton(
                      icon: const Icon(Icons.delete_forever,
                          color: Colors.red, size: 20),
                      onPressed: () =>
                          setState(() => _certificateUrls.remove(url)),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // --- KRİTİK GÖRSEL DÜZELTME: PROJE KARTI --- ✅
  Widget _buildProjectCard(int index, ReferenceProject project, bool lock) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(children: [
              Text("PROJE #${index + 1}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 12)),
              const Spacer(),
              if (!lock)
                IconButton(
                    onPressed: () => setState(() => _projects.removeAt(index)),
                    icon: const Icon(Icons.delete_outline, color: Colors.red))
            ]),
            _buildModernTextField(
                project.detailController, "İşlem Özeti", "Ne yapıldı?", lock),
            _buildModernTextField(
                project.refController, "Kurum/Referans", "Kime yapıldı?", lock),

            // --- FOTOĞRAF LİSTELEME ALANI (Senin kodunda eksikti) --- ✅
            if (project.imageUrls.isNotEmpty || project.images.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  height: 90,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      // Kayıtlı resimler
                      ...project.imageUrls.map((url) => GestureDetector(
                            onTap: () => _showFullImage(url),
                            child: Container(
                              width: 90,
                              margin: const EdgeInsets.only(right: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                image: DecorationImage(
                                    image: NetworkImage(url),
                                    fit: BoxFit.cover),
                              ),
                            ),
                          )),
                      // Yeni seçilen resimler
                      ...project.images.map((file) => GestureDetector(
                            onTap: () => _showFullImage(file),
                            child: Container(
                              width: 90,
                              margin: const EdgeInsets.only(right: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                image: DecorationImage(
                                    image: FileImage(file), fit: BoxFit.cover),
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
              ),

            if (!lock)
              TextButton.icon(
                  onPressed: () => _pickProjectImages(index),
                  icon: const Icon(Icons.add_a_photo, size: 18),
                  label: const Text("Fotoğraf Ekle")),
          ],
        ),
      ),
    );
  }

  // --- DİĞER FONKSİYONLAR AYNI KALDI ---

  Widget _buildModernTextField(
      TextEditingController controller, String label, String hint, bool lock,
      {int maxLines = 1, TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty) ...[
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.primaryAntrasit)),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: controller,
            maxLines: maxLines,
            readOnly: lock,
            keyboardType: type,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              filled: true,
              fillColor:
                  lock ? Colors.grey.withValues(alpha: 0.05) : Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade200)),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationDropdowns(bool lock) {
    return Column(
      children: [
        _buildLabel("Şehir"),
        DropdownButtonFormField<String>(
          initialValue: LocationData.provinces.contains(_selectedProvince)
              ? _selectedProvince
              : null,
          hint: const Text("Şehir Seçiniz"),
          items: LocationData.provinces
              .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(fontSize: 13))))
              .toList(),
          onChanged: lock
              ? null
              : (val) => setState(() {
                    _selectedProvince = val;
                    _selectedDistrict = null;
                  }),
          decoration: _dropdownDecoration(),
        ),
        const SizedBox(height: 20),
        _buildLabel("İlçe"),
        DropdownButtonFormField<String>(
          initialValue:
              (LocationData.turkeyProvinceDistricts[_selectedProvince] ?? [])
                      .contains(_selectedDistrict)
                  ? _selectedDistrict
                  : null,
          hint: const Text("İlçe Seçiniz"),
          items: (LocationData.turkeyProvinceDistricts[_selectedProvince] ?? [])
              .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(fontSize: 13))))
              .toList(),
          onChanged:
              lock ? null : (val) => setState(() => _selectedDistrict = val),
          decoration: _dropdownDecoration(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  InputDecoration _dropdownDecoration() => InputDecoration(
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)));

  Widget _buildLabel(String title) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Align(
          alignment: Alignment.centerLeft,
          child: Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))));

  Widget _buildSectionHeader(String title, {VoidCallback? onAdd}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.primaryAntrasit)),
        if (onAdd != null)
          IconButton(
              onPressed: onAdd,
              icon: const Icon(Icons.add_circle,
                  color: AppColors.deepNeonGreen, size: 28)),
      ]));

  Widget _buildSkillsWrap(bool lock) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (!lock)
          Row(children: [
            Expanded(
                child: _buildModernTextField(_skillInputController, "",
                    "Yetkinlik yazın (Örn: CNC)", lock)),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: ElevatedButton(
                  onPressed: _addSkillFromButton,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAntrasit,
                      padding: const EdgeInsets.all(14)),
                  child: const Icon(Icons.add, color: AppColors.neonGreen)),
            )
          ]),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _skills
                .map((s) => Chip(
                    label: Text(s, style: const TextStyle(fontSize: 12)),
                    onDeleted:
                        lock ? null : () => setState(() => _skills.remove(s)),
                    backgroundColor: AppColors.neonGreen.withValues(alpha: 0.1),
                    side: const BorderSide(
                        color: AppColors.neonGreen, width: 0.5)))
                .toList())
      ]);

  Widget _buildAvatarSection(bool lock) => Center(
          child: Stack(alignment: Alignment.bottomRight, children: [
        CircleAvatar(
          radius: 65,
          backgroundColor: AppColors.primaryAntrasit,
          backgroundImage: _profileImage != null
              ? FileImage(_profileImage!)
              : (_profileImageUrl != null
                  ? NetworkImage(_profileImageUrl!)
                  : null) as ImageProvider?,
          child: (_profileImage == null && _profileImageUrl == null)
              ? const Icon(Icons.person, size: 60, color: AppColors.neonGreen)
              : null,
        ),
        if (!lock)
          CircleAvatar(
              backgroundColor: AppColors.deepNeonGreen,
              radius: 20,
              child: IconButton(
                  icon: const Icon(Icons.camera_alt,
                      size: 18, color: Colors.white),
                  onPressed: _pickProfileImage))
      ]));

  Widget _buildSaveButton() => SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAntrasit,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 4),
          onPressed: _isSaving ? null : _handleSave,
          child: _isSaving
              ? const CircularProgressIndicator(color: AppColors.neonGreen)
              : const Text("PROFESYONEL KİMLİĞİ KAYDET",
                  style: TextStyle(
                      color: AppColors.neonGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 15))));

  void _addSkillFromButton() {
    if (_skillInputController.text.isNotEmpty) {
      setState(() {
        _skills.add(_skillInputController.text.trim());
        _skillInputController.clear();
      });
    }
  }

  Future<void> _pickProfileImage() async {
    final XFile? image =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 40);
    if (image != null) {
      setState(() => _profileImage = File(image.path));
    }
  }

  Future<void> _pickProjectImages(int index) async {
    final List<XFile> images = await _picker.pickMultiImage(imageQuality: 40);
    if (images.isNotEmpty) {
      setState(() {
        _projects[index].images.addAll(images.map((e) => File(e.path)));
      });
    }
  }

  Future<void> _pickCertificate() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom, allowedExtensions: ['pdf'], allowMultiple: true);
    if (result != null) {
      setState(() => _newCertificates.addAll(result.files));
    }
  }

  Future<String?> _uploadFile(File file, String path) async {
    try {
      Reference ref = FirebaseStorage.instance.ref().child(path);
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  void _openPdf(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
