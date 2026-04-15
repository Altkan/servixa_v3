enum UserRole { client, provider }

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final String? profileImageUrl;
  final String? location;
  final String? specialty;
  final String? bio;
  final List<String>? skills;
  final double rating;
  final int completedJobsCount;
  final int reviewCount;
  final List<String>? certifications;

  // Profesyonel Uygulama İçin Eklenen Alanlar ✅
  final String? fcmToken; // Bildirimler için cihaz anahtarı
  final bool isApproved; // Yönetici onayı (özellikle servisler için)
  final DateTime? createdAt; // Kayıt tarihi

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.profileImageUrl,
    this.location,
    this.specialty,
    this.bio,
    this.skills,
    this.rating = 0.0,
    this.completedJobsCount = 0,
    this.reviewCount = 0,
    this.certifications,
    this.fcmToken,
    this.isApproved = false,
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['uid'] ?? map['id'] ?? '',
      fullName: map['fullName'] ?? 'İsimsiz Kullanıcı',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] == 'provider' ? UserRole.provider : UserRole.client,
      profileImageUrl: map['profileImageUrl'],
      location: map['location'],
      specialty: map['specialty'],
      bio: map['bio'],
      skills: map['skills'] != null ? List<String>.from(map['skills']) : null,
      // Sayısal dönüşümlerde hata payını sıfırlıyoruz ✅
      rating: double.tryParse(map['rating']?.toString() ?? '0.0') ?? 0.0,
      completedJobsCount:
          int.tryParse(map['completedJobsCount']?.toString() ?? '0') ?? 0,
      reviewCount: int.tryParse(map['reviewCount']?.toString() ?? '0') ?? 0,
      certifications: map['certifications'] != null
          ? List<String>.from(map['certifications'])
          : null,
      fcmToken: map['fcmToken'],
      isApproved: map['isApproved'] ?? false,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'role': role == UserRole.provider ? 'provider' : 'client',
      'profileImageUrl': profileImageUrl,
      'location': location,
      'specialty': specialty,
      'bio': bio,
      'skills': skills,
      'rating': rating,
      'completedJobsCount': completedJobsCount,
      'reviewCount': reviewCount,
      'certifications': certifications,
      'fcmToken': fcmToken,
      'isApproved': isApproved,
      'createdAt': createdAt,
    };
  }

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? bio,
    String? location,
    List<String>? skills,
    String? specialty,
    double? rating,
    int? reviewCount,
    String? profileImageUrl,
    String? fcmToken,
    bool? isApproved,
  }) {
    return UserModel(
      id: id,
      email: email,
      role: role,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      skills: skills ?? this.skills,
      specialty: specialty ?? this.specialty,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      rating: rating ?? this.rating,
      completedJobsCount: completedJobsCount,
      reviewCount: reviewCount ?? this.reviewCount,
      certifications: certifications,
      fcmToken: fcmToken ?? this.fcmToken,
      isApproved: isApproved ?? this.isApproved,
      createdAt: createdAt,
    );
  }
}
