import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/job_model.dart';
import '../models/user_model.dart';

enum NotificationType { info, success, warning, quote, status }

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'timestamp': timestamp,
      'type': type.name,
      'isRead': isRead,
    };
  }
}

class JobProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  StreamSubscription? _jobsSubscription;
  final Map<String, StreamSubscription> _messageSubscriptions = {};
  int _unreadMessagesCount = 0;
  List<JobModel> _allJobs = [];

  List<JobModel> get allJobs => _allJobs;
  List<JobModel> get pendingJobs =>
      _allJobs.where((j) => j.applicantStatus == "BEKLEMEDE").toList();
  List<JobModel> get approvedJobs =>
      _allJobs.where((j) => j.applicantStatus == "ONAYLANDI").toList();
  List<JobModel> get rejectedJobs =>
      _allJobs.where((j) => j.applicantStatus == "REDDEDILDI").toList();

  // --- DASHBOARD SAYAÇLARI ---
  Future<int> getUnreadResponsesCount() async {
    int count = 0;
    try {
      for (var job in _allJobs) {
        final snapshot = await _db
            .collection('jobs')
            .doc(job.id)
            .collection('applicants')
            .where('status', isEqualTo: 'REQUESTED')
            .get();
        count += snapshot.docs.length;
      }
    } catch (e) {
      debugPrint("🚨 Sayaç hatası (Responses): $e");
    }
    return count;
  }

  int getPendingOffersCount() {
    return _allJobs
        .where(
            (j) => j.activeQuote != null && j.activeQuote!.status == "BEKLIYOR")
        .length;
  }

  int getOngoingConfirmedJobsCount() {
    return _allJobs
        .where((j) =>
            j.status == JobStatus.paymentReceived ||
            j.status == JobStatus.ongoing ||
            j.status == JobStatus.reportSent)
        .length;
  }

  // --- PUANLAMA VE YORUM MOTORU ---
  Future<void> rateProvider({
    required String jobId,
    required String ustaId,
    required double rating,
    String? comment,
  }) async {
    try {
      final ustaRef = _db.collection('users').doc(ustaId);
      final jobRef = _db.collection('jobs').doc(jobId);

      await _db.runTransaction((transaction) async {
        DocumentSnapshot ustaSnapshot = await transaction.get(ustaRef);
        if (!ustaSnapshot.exists) return;

        double currentRating = (ustaSnapshot.get('rating') ?? 0.0).toDouble();
        int currentReviewCount = ustaSnapshot.get('reviewCount') ?? 0;

        int newReviewCount = currentReviewCount + 1;
        double newRating =
            ((currentRating * currentReviewCount) + rating) / newReviewCount;

        transaction.update(ustaRef, {
          'rating': double.parse(newRating.toStringAsFixed(1)),
          'reviewCount': newReviewCount,
        });

        final reviewRef = ustaRef.collection('reviews').doc(jobId);
        transaction.set(reviewRef, {
          'rating': rating,
          'comment': comment ?? "",
          'date': FieldValue.serverTimestamp(),
          'jobId': jobId,
          'customerName':
              _allJobs.firstWhere((j) => j.id == jobId).customerName,
        });

        transaction.update(jobRef, {
          'isRated': true,
          'ratingValue': rating,
          'ratingComment': comment ?? "",
          'applicantStatus': 'PUANLANDI',
        });
      });

      notifyListeners();
    } catch (e) {
      debugPrint("🚨 Puanlama işlemi başarısız: $e");
    }
  }

  // --- BAŞLATICI VE BİLDİRİM KURULUMU ---
  void initializeJobs(UserModel user) {
    _allJobs = [];
    notifyListeners();

    _initJobsSync(user);
    _setupNotifications(user);
  }

  Future<void> _setupNotifications(UserModel user) async {
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      String? token = await _fcm.getToken();
      if (token != null) {
        await _db.collection('users').doc(user.id).update({
          'fcmToken': token,
          'lastTokenUpdate': FieldValue.serverTimestamp(),
        });
      }

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (message.notification != null) {
          addNotification(
            message.notification!.title ?? "Yeni Bildirim",
            message.notification!.body ?? "",
            NotificationType.info,
          );
        }
      });
    }
  }

  void _initJobsSync(UserModel user) {
    _jobsSubscription?.cancel();
    final String? authUid = _auth.currentUser?.uid;
    if (authUid == null) return;

    Query query;
    if (user.role == UserRole.provider) {
      query = _db.collection('jobs').orderBy('date', descending: true);
    } else {
      query = _db
          .collection('jobs')
          .where('customerName', isEqualTo: user.fullName)
          .orderBy('date', descending: true);
    }

    _jobsSubscription = query.snapshots().listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.modified) {
          final updatedJob =
              JobModel.fromMap(change.doc.data() as Map<String, dynamic>);

          if (user.role == UserRole.provider &&
              updatedJob.status == JobStatus.completed) {
            addNotification(
                "TEBRİKLER! İŞ TAMAMLANDI",
                "${updatedJob.title} işi için müşteri onay verdi.",
                NotificationType.success);
          }
        }
      }

      Future.microtask(() async {
        if (_jobsSubscription == null) return;

        List<JobModel> rawJobs = snapshot.docs
            .map((doc) => JobModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList();

        final List<JobModel?> matchedResults =
            await Future.wait(rawJobs.map((job) async {
          try {
            bool isMe = (job.customerName == user.fullName ||
                job.providerName == user.fullName);
            bool isNewJobForProvider =
                (user.role == UserRole.provider && job.providerName.isEmpty);

            if (!isMe && !isNewJobForProvider) {
              return null;
            }

            if (user.role == UserRole.client) {
              return job.copyWith(
                  applicantStatus: (job.applicantStatus == "PUANLANDI")
                      ? "PUANLANDI"
                      : "ONAYLANDI");
            }

            final appDoc = await _db
                .collection('jobs')
                .doc(job.id)
                .collection('applicants')
                .doc(authUid)
                .get();

            if (appDoc.exists) {
              final String rawStatus = appDoc.data()?['status'] ?? "REQUESTED";
              String mappedStatus = _mapApplicantStatus(rawStatus);
              return job.copyWith(applicantStatus: mappedStatus);
            }

            final interactionDoc = await _db
                .collection('jobs')
                .doc(job.id)
                .collection('interactions')
                .doc(authUid)
                .get();

            if (interactionDoc.exists) {
              return job.copyWith(applicantStatus: "İNCELENDİ");
            }

            if (job.status == JobStatus.pending) {
              return job.copyWith(applicantStatus: "YENİ İLAN");
            }
          } catch (e) {
            debugPrint("🚨 Başvuru çekme hatası: $e");
          }
          return null;
        }));

        _allJobs = matchedResults.whereType<JobModel>().toList();

        _syncMessageListeners(user);
        notifyListeners();
      });
    });
  }

  void _syncMessageListeners(UserModel user) {
    final activeJobIds = _allJobs.map((j) => j.id).toSet();

    _messageSubscriptions.removeWhere((id, sub) {
      if (!activeJobIds.contains(id)) {
        sub.cancel();
        return true;
      }
      return false;
    });

    for (var job in _allJobs) {
      if (!_messageSubscriptions.containsKey(job.id)) {
        _messageSubscriptions[job.id] = _db
            .collection('jobs')
            .doc(job.id)
            .collection('messages')
            .snapshots()
            .listen((_) {
          _calculateUnreadMessages(user);
        });
      }
    }
  }

  Future<void> _calculateUnreadMessages(UserModel user) async {
    try {
      int totalNew = 0;
      bool isProvider = user.role == UserRole.provider;

      for (var jobId in _messageSubscriptions.keys) {
        final snapshot = await _db
            .collection('jobs')
            .doc(jobId)
            .collection('messages')
            .where('status', isEqualTo: 'NEW')
            .where('senderIsProvider', isEqualTo: !isProvider)
            .get();
        totalNew += snapshot.docs.length;
      }

      if (_unreadMessagesCount != totalNew) {
        _unreadMessagesCount = totalNew;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("🚨 Mesaj sayacı hatası: $e");
    }
  }

  Future<void> markMessagesAsRead(String jobId, UserRole role) async {
    try {
      bool isProvider = role == UserRole.provider;
      await _db
          .collection('jobs')
          .doc(jobId)
          .update({'isLastMessageRead': true});

      final snapshot = await _db
          .collection('jobs')
          .doc(jobId)
          .collection('messages')
          .where('status', isEqualTo: 'NEW')
          .where('senderIsProvider', isEqualTo: !isProvider)
          .get();

      if (snapshot.docs.isNotEmpty) {
        WriteBatch batch = _db.batch();
        for (var doc in snapshot.docs) {
          batch.update(doc.reference, {'status': 'READ'});
        }
        await batch.commit();
      }
      notifyListeners();
    } catch (e) {
      debugPrint("🚨 markMessagesAsRead Hatası: $e");
    }
  }

  Future<void> _markMessagesAsReplied(String jobId, UserRole role) async {
    bool isProvider = role == UserRole.provider;
    final snapshot = await _db
        .collection('jobs')
        .doc(jobId)
        .collection('messages')
        .where('status', isEqualTo: 'READ')
        .where('senderIsProvider', isEqualTo: !isProvider)
        .get();

    if (snapshot.docs.isNotEmpty) {
      WriteBatch batch = _db.batch();
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'status': 'REPLIED'});
      }
      await batch.commit();
    }
  }

  int getUnreadMessagesCount() => _unreadMessagesCount;

  String _mapApplicantStatus(String raw) {
    final String status = raw.toUpperCase();
    if (status == "REQUESTED" || status == "PENDING") return "BEKLEMEDE";
    if (status == "ACCEPTED" || status == "APPROVED") return "ONAYLANDI";
    if (status == "REJECTED" || status == "DECLINED") return "REDDEDILDI";
    if (status == "PUANLANDI") return "PUANLANDI";
    return "BEKLEMEDE";
  }

  Future<void> updateStatus(String jobId, JobStatus newStatus,
      {ServiceReportModel? report}) async {
    try {
      Map<String, dynamic> updateData = {'status': newStatus.name};
      if (report != null) updateData['serviceReport'] = report.toMap();
      await _db.collection('jobs').doc(jobId).update(updateData);

      final index = _allJobs.indexWhere((j) => j.id == jobId);
      if (index != -1) {
        _allJobs[index] = _allJobs[index].copyWith(
          status: newStatus,
          serviceReport: report ?? _allJobs[index].serviceReport,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint("🚨 Durum güncelleme hatası: $e");
    }
  }

  Future<void> negotiateQuote(
      {required String jobId,
      required QuoteModel newQuote,
      required bool isFromProvider}) async {
    try {
      await _db
          .collection('jobs')
          .doc(jobId)
          .update({'activeQuote': newQuote.toMap()});
      String systemMsg = isFromProvider
          ? "Usta yeni bir teklif sundu."
          : "Müşteri teklifi revize etti.";
      await addMessage(jobId, systemMsg, isFromProvider,
          role: isFromProvider ? UserRole.provider : UserRole.client,
          isQuote: true);
      notifyListeners();
    } catch (e) {
      debugPrint("🚨 Pazarlık hatası: $e");
    }
  }

  Future<void> applyToJob(String jobId, UserModel user) async {
    final String? authUid = _auth.currentUser?.uid;
    if (authUid == null) return;
    try {
      await _db
          .collection('jobs')
          .doc(jobId)
          .collection('applicants')
          .doc(authUid)
          .set({
        'ustaId': authUid,
        'status': 'REQUESTED',
        'appliedAt': FieldValue.serverTimestamp(),
        'ustaName': user.fullName,
      });
      notifyListeners();
    } catch (e) {
      debugPrint("🚨 Başvuru hatası: $e");
    }
  }

  Future<void> updateApplicantStatus(
      String jobId, String ustaId, String newStatus) async {
    try {
      String dbStatus = newStatus == 'ONAYLANDI'
          ? 'ACCEPTED'
          : (newStatus == 'REDDEDİLDİ' ? 'REJECTED' : newStatus);
      await _db
          .collection('jobs')
          .doc(jobId)
          .collection('applicants')
          .doc(ustaId)
          .update({'status': dbStatus});

      if (dbStatus == 'ACCEPTED') {
        final ustaDoc = await _db.collection('users').doc(ustaId).get();
        if (ustaDoc.exists) {
          await _db.collection('jobs').doc(jobId).update({
            'providerName': ustaDoc.get('fullName'),
            'status': JobStatus.pending.name
          });
        }
      }
    } catch (e) {
      debugPrint("🚨 Aday güncelleme hatası: $e");
    }
  }

  Stream<List<JobModel>> get allJobsStream => _db
      .collection('jobs')
      .orderBy('date', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => JobModel.fromMap(d.data())).toList());

  Future<void> addJob(JobModel newJob) async =>
      await _db.collection('jobs').doc(newJob.id).set(newJob.toMap());

  Future<void> addMessage(String jobId, String text, bool isFromProvider,
      {required UserRole role, bool isQuote = false}) async {
    try {
      final String? myUid = _auth.currentUser?.uid;
      await _markMessagesAsReplied(jobId, role);

      await _db.collection('jobs').doc(jobId).collection('messages').add({
        'text': text.trim(),
        'senderIsProvider': isFromProvider,
        'senderId': myUid,
        'isQuote': isQuote,
        'status': 'NEW',
        'time': FieldValue.serverTimestamp()
      });

      await _db.collection('jobs').doc(jobId).update({
        'lastMessage': text.trim(),
        'lastMessageSenderId': myUid,
        'isLastMessageRead': false,
        'lastMessageSenderIsProvider': isFromProvider,
        'lastViewUpdate': FieldValue.serverTimestamp(),
      });

      notifyListeners();
    } catch (e) {
      debugPrint("🚨 Mesaj gönderme hatası: $e");
    }
  }

  Stream<List<Map<String, dynamic>>> getMessagesStream(String jobId) => _db
      .collection('jobs')
      .doc(jobId)
      .collection('messages')
      .orderBy('time', descending: false)
      .snapshots()
      .map((s) => s.docs.map((d) => d.data()).toList());

  Future<bool> hasUserApplied(String jobId) async {
    final String? authUid = _auth.currentUser?.uid;
    if (authUid == null) return false;
    final doc = await _db
        .collection('jobs')
        .doc(jobId)
        .collection('applicants')
        .doc(authUid)
        .get();
    return doc.exists;
  }

  Future<List<UserModel>> getApplicantsForJob(String jobId) async {
    try {
      final snapshot = await _db
          .collection('jobs')
          .doc(jobId)
          .collection('applicants')
          .get();
      List<UserModel> applicants = [];
      for (var doc in snapshot.docs) {
        final userDoc = await _db.collection('users').doc(doc.id).get();
        if (userDoc.exists) {
          applicants
              .add(UserModel.fromMap(userDoc.data() as Map<String, dynamic>));
        }
      }
      return applicants;
    } catch (e) {
      debugPrint("🚨 Aday listesi hatası: $e");
      return [];
    }
  }

  QuoteModel? getActiveQuote(String jobId) {
    final index = _allJobs.indexWhere((j) => j.id == jobId);
    return index != -1 ? _allJobs[index].activeQuote : null;
  }

  List<QuoteModel> getAllQuotes() => _allJobs
      .where((j) => j.activeQuote != null)
      .map((j) => j.activeQuote!)
      .toList();

  Future<void> updateQuoteStatus(
      String jobId, String newStatus, UserRole role) async {
    try {
      await _db
          .collection('jobs')
          .doc(jobId)
          .update({'activeQuote.status': newStatus});
      bool isFromProvider = role == UserRole.provider;
      String senderTitle = isFromProvider ? "Usta" : "Müşteri";

      if (newStatus == "ONAYLANDI") {
        await addMessage(
            jobId,
            "🤝 $senderTitle teklifi onayladı. İş süreci başlatıldı.",
            isFromProvider,
            role: role,
            isQuote: true);
      } else if (newStatus == "REDDEDİLDİ") {
        await addMessage(
            jobId, "🚫 $senderTitle teklifi reddetti.", isFromProvider,
            role: role, isQuote: true);
      }
      notifyListeners();
    } catch (e) {
      debugPrint("🚨 Teklif statü hatası: $e");
    }
  }

  final List<NotificationModel> notifications = [];
  int get unreadNotificationsCount =>
      notifications.where((n) => !n.isRead).length;

  void addNotification(String title, String message, NotificationType type) {
    notifications.insert(
        0,
        NotificationModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: title,
            message: message,
            timestamp: DateTime.now(),
            type: type));
    notifyListeners();
  }

  void markAsRead(String notificationId) {
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (var n in notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  Future<String> getJobInteractionStatus(String jobId) async {
    final String? authUid = _auth.currentUser?.uid;
    if (authUid == null) return "YENİ İLAN";
    try {
      final applicantDoc = await _db
          .collection('jobs')
          .doc(jobId)
          .collection('applicants')
          .doc(authUid)
          .get();
      if (applicantDoc.exists) return "BAŞVURULDU";

      final viewDoc = await _db
          .collection('jobs')
          .doc(jobId)
          .collection('interactions')
          .doc(authUid)
          .get();
      if (viewDoc.exists) return "İNCELENDİ";

      return "YENİ İLAN";
    } catch (e) {
      return "YENİ İLAN";
    }
  }

  Future<void> markJobAsViewed(String jobId, UserModel user) async {
    final String? authUid = _auth.currentUser?.uid;
    if (authUid == null || user.role != UserRole.provider) return;
    try {
      await _db
          .collection('jobs')
          .doc(jobId)
          .collection('interactions')
          .doc(authUid)
          .set({
        'viewedAt': FieldValue.serverTimestamp(),
        'ustaName': user.fullName,
      }, SetOptions(merge: true));

      await _db.collection('jobs').doc(jobId).update({
        'lastViewUpdate': FieldValue.serverTimestamp(),
      });

      notifyListeners();
    } catch (e) {
      debugPrint("🚨 İzleme Tetikleme Hatası: $e");
    }
  }

  Future<void> loadCurrentUser() async {
    notifyListeners();
  }

  void clearData() {
    _allJobs = [];
    notifications.clear();
    _jobsSubscription?.cancel();
    _jobsSubscription = null;
    for (var sub in _messageSubscriptions.values) {
      sub.cancel();
    }
    _messageSubscriptions.clear();
    _unreadMessagesCount = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _jobsSubscription?.cancel();
    for (var sub in _messageSubscriptions.values) {
      sub.cancel();
    }
    super.dispose();
  }
}
