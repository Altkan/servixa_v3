import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // Tarih formatlama için gerekli
import '../../../../core/providers/job_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/theme/app_theme.dart';

class CreateQuoteScreen extends StatefulWidget {
  final bool isProvider;
  final String jobId;

  const CreateQuoteScreen({
    super.key,
    this.isProvider = true,
    required this.jobId,
  });

  @override
  State<CreateQuoteScreen> createState() => _CreateQuoteScreenState();
}

class _CreateQuoteScreenState extends State<CreateQuoteScreen> {
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final jobProvider = Provider.of<JobProvider>(context, listen: false);
      final existingQuote = jobProvider.getActiveQuote(widget.jobId);

      if (existingQuote != null) {
        setState(() {
          _startDateController.text = existingQuote.startDate;
          _endDateController.text = existingQuote.endDate;
          _detailsController.text = existingQuote.description;
          _noteController.text = existingQuote.note ?? "";
          _priceController.text = existingQuote.price;
        });
      }
    });
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    _detailsController.dispose();
    _noteController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // --- TAKVİM MOTORU: TARİH SEÇİMİ --- ✅
  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime now = DateTime.now();
    // Eğer bitiş tarihi seçiliyorsa, başlangıç tarihinden sonrasını baz al
    final DateTime firstDate =
        (isStartDate || _selectedStartDate == null) ? now : _selectedStartDate!;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: firstDate,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 2), // En fazla 2 yıl ileriye
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryBlack,
              onPrimary: AppTheme.neonGreen,
              onSurface: AppTheme.primaryBlack,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        String formattedDate = DateFormat('dd.MM.yyyy').format(picked);
        if (isStartDate) {
          _selectedStartDate = picked;
          _startDateController.text = formattedDate;
          // Başlangıç tarihi değişirse bitişi sıfırla (mantık hatasını önlemek için)
          if (_selectedEndDate != null && _selectedEndDate!.isBefore(picked)) {
            _selectedEndDate = null;
            _endDateController.clear();
          }
        } else {
          _selectedEndDate = picked;
          _endDateController.text = formattedDate;
        }
      });
    }
  }

  void _submitQuote() {
    if (_priceController.text.isEmpty ||
        _startDateController.text.isEmpty ||
        _endDateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Lütfen tarihleri ve tutarı eksiksiz giriniz.",
              style: TextStyle(fontWeight: FontWeight.w900)),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    final String role = widget.isProvider ? "USTA" : "MUSTERI";

    final newQuote = QuoteModel(
      price: _priceController.text,
      startDate: _startDateController.text,
      endDate: _endDateController.text,
      description: _detailsController.text,
      note: _noteController.text,
      timestamp: DateTime.now(),
      senderRole: role,
      status: "BEKLIYOR",
    );

    jobProvider.negotiateQuote(
      jobId: widget.jobId,
      newQuote: newQuote,
      isFromProvider: widget.isProvider,
    );

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            widget.isProvider
                ? "RESMİ TEKLİF BAŞARIYLA İLETİLDİ"
                : "REVİZE TEKLİFİNİZ USTAYA İLETİLDİ",
            style: const TextStyle(
                color: Colors.black, fontWeight: FontWeight.w900)),
        backgroundColor: const Color(0xFFCCFF00),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          widget.isProvider ? "TEKLİF FORMU" : "REVİZE TALEBİ",
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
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
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader("SÜREÇ VE PLANLAMA"),
                    const SizedBox(height: 20),
                    _buildLightInput(
                      "İşe Başlama Tarihi",
                      "Takvimden seçiniz...",
                      Icons.calendar_today_rounded,
                      controller: _startDateController,
                      readOnly: true,
                      onTap: () => _selectDate(context, true),
                    ),
                    _buildLightInput(
                      "Tahmini Teslim Tarihi",
                      "Takvimden seçiniz...",
                      Icons.event_available_rounded,
                      controller: _endDateController,
                      readOnly: true,
                      onTap: () => _selectDate(context, false),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: Color(0xFFF1F5F9)),
                    ),
                    _sectionHeader("TEKNİK DETAYLAR"),
                    const SizedBox(height: 20),
                    _buildLightInput(
                      "Kapsam ve İşlem Detayları",
                      "Yapılacak işlemleri teknik olarak özetleyin...",
                      Icons.settings_suggest_rounded,
                      maxLines: 4,
                      controller: _detailsController,
                    ),
                    _buildLightInput(
                      "Özel Not (Opsiyonel)",
                      "Eklemek istediğiniz notlar...",
                      Icons.note_add_outlined,
                      controller: _noteController,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: Color(0xFFF1F5F9)),
                    ),
                    _sectionHeader("MALİ TEKLİF"),
                    const SizedBox(height: 20),
                    _buildLightInput(
                      "Toplam Hizmet Bedeli (₺)",
                      "0.00",
                      Icons.payments_rounded,
                      keyboardType: TextInputType.number,
                      controller: _priceController,
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildLightSubmitButton(),
    );
  }

  Widget _sectionHeader(String title) => Text(title,
      style: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 10,
          color: Color(0xFF94A3B8),
          letterSpacing: 2));

  Widget _buildLightInput(String label, String hint, IconData icon,
      {int maxLines = 1,
      TextInputType keyboardType = TextInputType.text,
      required TextEditingController controller,
      bool readOnly = false,
      VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(label.toUpperCase(),
                style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: Colors.black87)),
          ),
          TextField(
            controller: controller,
            maxLines: maxLines,
            readOnly: readOnly,
            onTap: onTap,
            keyboardType: keyboardType,
            style: const TextStyle(
                color: Colors.black, fontSize: 14, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              prefixIcon: Icon(icon, size: 20, color: Colors.black),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide:
                      const BorderSide(color: Color(0xFFE2E8F0), width: 1.5)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide:
                      const BorderSide(color: Colors.black, width: 1.5)),
              contentPadding: const EdgeInsets.all(20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightSubmitButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      decoration: const BoxDecoration(
        color: Colors.white, // Artık mühürlendi ✅
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 64,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFCCFF00),
              foregroundColor: Colors.black,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Colors.black, width: 2))),
          onPressed: _submitQuote,
          child: Text(
            widget.isProvider
                ? "TEKLİFİ MÜHÜRLE VE GÖNDER"
                : "REVİZE TALEBİNİ İLET",
            style: const TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                color: Colors.black),
          ),
        ),
      ),
    );
  }
}
