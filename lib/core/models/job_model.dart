import 'package:cloud_firestore/cloud_firestore.dart';

enum JobStatus {
  paymentReceived,
  ongoing,
  reportSent,
  completed,
  rejected,
  disputed,
  pending,
  canceled
}

class ServiceReportModel {
  final String workDone;
  final String replacedParts;
  final String suggestions;
  final List<String> beforeImages;
  final List<String> afterImages;
  final DateTime timestamp;

  ServiceReportModel({
    required this.workDone,
    this.replacedParts = "",
    this.suggestions = "",
    this.beforeImages = const [],
    this.afterImages = const [],
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'workDone': workDone,
      'replacedParts': replacedParts,
      'suggestions': suggestions,
      'beforeImages': beforeImages,
      'afterImages': afterImages,
      'timestamp': timestamp,
    };
  }

  factory ServiceReportModel.fromMap(Map<String, dynamic> map) {
    return ServiceReportModel(
      workDone: map['workDone'] ?? "",
      replacedParts: map['replacedParts'] ?? "",
      suggestions: map['suggestions'] ?? "",
      beforeImages: map['beforeImages'] != null
          ? List<String>.from(map['beforeImages'])
          : [],
      afterImages: map['afterImages'] != null
          ? List<String>.from(map['afterImages'])
          : [],
      timestamp: map['timestamp'] != null
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

class QuoteModel {
  final String price;
  final String startDate;
  final String endDate;
  final String description;
  final String? note;
  final DateTime timestamp;
  final String senderRole;
  final String status;

  QuoteModel({
    required this.price,
    required this.startDate,
    required this.endDate,
    required this.description,
    this.note,
    required this.timestamp,
    required this.senderRole,
    this.status = "BEKLIYOR",
  });

  Map<String, dynamic> toMap() {
    return {
      'price': price,
      'startDate': startDate,
      'endDate': endDate,
      'description': description,
      'note': note,
      'timestamp': timestamp,
      'senderRole': senderRole,
      'status': status,
    };
  }

  factory QuoteModel.fromMap(Map<String, dynamic> map) {
    return QuoteModel(
      price: map['price']?.toString() ?? "0",
      startDate: map['startDate'] ?? "",
      endDate: map['endDate'] ?? "",
      description: map['description'] ?? "",
      note: map['note'],
      timestamp: map['timestamp'] != null
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
      senderRole: map['senderRole'] ?? "",
      status: map['status'] ?? "BEKLIYOR",
    );
  }
}

class JobModel {
  final String id;
  final String title;
  final String sector;
  final String subCategory;
  final String serviceType;
  final String description;
  final String customerName;
  final String providerName;
  final String location;
  final DateTime date;
  final JobStatus status;
  final double price;
  final QuoteModel? activeQuote;
  final ServiceReportModel? serviceReport;
  final String? applicantStatus;
  final List<String> mediaUrls;

  // --- MESAJLAŞMA İÇİN EKLENEN ALANLAR --- ✅
  final String? lastMessage;
  final bool isLastMessageRead;
  final String? lastMessageSenderId;

  static const double commissionRate = 0.03;
  double get platformCommission => price * commissionRate;
  double get totalClientPrice => price + platformCommission;

  JobModel({
    required this.id,
    required this.title,
    required this.sector,
    required this.subCategory,
    required this.serviceType,
    required this.description,
    required this.customerName,
    this.providerName = "",
    required this.location,
    required this.date,
    required this.status,
    required this.price,
    this.activeQuote,
    this.serviceReport,
    this.applicantStatus,
    this.mediaUrls = const [],
    // Yeni eklenenler
    this.lastMessage,
    this.isLastMessageRead = false,
    this.lastMessageSenderId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'sector': sector,
      'subCategory': subCategory,
      'serviceType': serviceType,
      'description': description,
      'customerName': customerName,
      'providerName': providerName,
      'location': location,
      'date': date,
      'status': status.name,
      'price': price,
      'activeQuote': activeQuote?.toMap(),
      'serviceReport': serviceReport?.toMap(),
      'applicantStatus': applicantStatus,
      'mediaUrls': mediaUrls,
      'totalClientPrice': totalClientPrice,
      'commissionAmount': platformCommission,
      // Map'e dahil edilenler
      'lastMessage': lastMessage,
      'isLastMessageRead': isLastMessageRead,
      'lastMessageSenderId': lastMessageSenderId,
    };
  }

  factory JobModel.fromMap(Map<String, dynamic> map) {
    return JobModel(
      id: map['id'] ?? "",
      title: map['title'] ?? "Başlıksız İş",
      sector: map['sector'] ?? "",
      subCategory: map['subCategory'] ?? "",
      serviceType: map['serviceType'] ?? "",
      description: map['description'] ?? "",
      customerName: map['customerName'] ?? "Müşteri Bilgisi Yok",
      providerName: map['providerName'] ?? "",
      location: map['location'] ?? "Konum Belirtilmedi",
      date: map['date'] != null
          ? (map['date'] as Timestamp).toDate()
          : DateTime.now(),
      status: JobStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => JobStatus.pending,
      ),
      price: double.tryParse(map['price']?.toString() ?? '0.0') ?? 0.0,
      activeQuote: map['activeQuote'] != null
          ? QuoteModel.fromMap(map['activeQuote'])
          : null,
      serviceReport: map['serviceReport'] != null
          ? ServiceReportModel.fromMap(map['serviceReport'])
          : null,
      applicantStatus: map['applicantStatus'],
      mediaUrls:
          map['mediaUrls'] != null ? List<String>.from(map['mediaUrls']) : [],
      // Firestore verisini çekerken eşleme ✅
      lastMessage: map['lastMessage'],
      isLastMessageRead: map['isLastMessageRead'] ?? false,
      lastMessageSenderId: map['lastMessageSenderId'],
    );
  }

  JobModel copyWith({
    JobStatus? status,
    String? providerName,
    QuoteModel? activeQuote,
    ServiceReportModel? serviceReport,
    double? price,
    String? applicantStatus,
    List<String>? mediaUrls,
    String? lastMessage,
    bool? isLastMessageRead,
    String? lastMessageSenderId,
  }) {
    return JobModel(
      id: id,
      title: title,
      sector: sector,
      subCategory: subCategory,
      serviceType: serviceType,
      description: description,
      customerName: customerName,
      providerName: providerName ?? this.providerName,
      location: location,
      date: date,
      status: status ?? this.status,
      price: price ?? this.price,
      activeQuote: activeQuote ?? this.activeQuote,
      serviceReport: serviceReport ?? this.serviceReport,
      applicantStatus: applicantStatus ?? this.applicantStatus,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      lastMessage: lastMessage ?? this.lastMessage,
      isLastMessageRead: isLastMessageRead ?? this.isLastMessageRead,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
    );
  }
}
