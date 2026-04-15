import 'dart:async';
import 'dart:io'; // SocketException kontrolü için eklendi
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserModel? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  FirebaseAuth get auth => _auth;

  AuthProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _auth.authStateChanges().listen((User? user) async {
      if (user == null) {
        _currentUser = null;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      } else {
        await loadCurrentUser();
      }
    });
  }

  // Kullanıcı verilerini Firestore'dan yükle
  Future<void> loadCurrentUser() async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        _isLoading = true;
        _errorMessage = null;
        notifyListeners();

        // 1. Ağ kontrolü ve oturum tazeleme
        await user.reload().timeout(const Duration(seconds: 10), onTimeout: () {
          throw TimeoutException("Bağlantı zaman aşımına uğradı.");
        });

        // 2. Veritabanından dökümanı al
        DocumentSnapshot doc =
            await _db.collection('users').doc(user.uid).get();

        if (doc.exists) {
          _currentUser = UserModel.fromMap(doc.data() as Map<String, dynamic>);
          // Bildirim tokenini güncelle
          await _updateFcmToken(user.uid);
        } else {
          _errorMessage =
              "Profil bilgileriniz bulunamadı. Lütfen destekle iletişime geçin.";
        }
      } on FirebaseAuthException catch (e) {
        _errorMessage = _getErrorMessage(e.code);
      } on FirebaseException catch (e) {
        _errorMessage = _getErrorMessage(e.code);
      } on SocketException {
        _errorMessage = "İnternet bağlantınız yok veya sunucuya erişilemiyor.";
      } on TimeoutException {
        _errorMessage =
            "Sunucu yanıt vermiyor, lütfen internetinizi kontrol edin.";
      } catch (e) {
        _errorMessage = "Oturum yüklenirken beklenmedik bir sorun oluştu.";
        debugPrint("🚨 AuthProvider Error: $e");
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // Bildirimler için token güncelleme
  Future<void> _updateFcmToken(String uid) async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _db.collection('users').doc(uid).update({
          'fcmToken': token,
          'lastSeen': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      // FCM hatası kritik değil, sadece logla
      debugPrint("🚨 AuthProvider - FCM Hatası: $e");
    }
  }

  // Çıkış yap
  Future<void> signOut() async {
    try {
      _isLoading = true;
      notifyListeners();
      await _auth.signOut();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = "Çıkış yapılırken bir sistem hatası oluştu.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // MERKEZİ HATA MOTORU ✅
  String _getErrorMessage(String code) {
    switch (code) {
      // Auth Hataları
      case 'user-not-found':
        return 'Bu hesap sistemde kayıtlı görünmüyor.';
      case 'wrong-password':
        return 'Şifre hatalı, lütfen tekrar deneyin.';
      case 'network-request-failed':
        return 'İnternet bağlantınız stabil değil.';
      case 'user-disabled':
        return 'Hesabınız askıya alınmıştır. Lütfen iletişime geçin.';
      case 'too-many-requests':
        return 'Çok fazla deneme yaptınız. Lütfen biraz bekleyin.';

      // Firestore Hataları
      case 'permission-denied':
        return 'Bu işlem için yetkiniz bulunmuyor.';
      case 'unavailable':
        return 'Sistem şu an bakımda veya ulaşılamıyor.';

      default:
        return 'Bir sistem sorunu oluştu ($code). Lütfen tekrar deneyin.';
    }
  }
}
