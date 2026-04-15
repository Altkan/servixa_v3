import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ErrorHandler {
  static String getMessage(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
          return 'Bu e-posta adresiyle kayıtlı bir hesap bulunamadı.';
        case 'wrong-password':
          return 'Girdiğiniz şifre hatalı. Lütfen kontrol edin.';
        case 'network-request-failed':
          return 'İnternet bağlantınız zayıf veya kopmuş durumda.';
        case 'too-many-requests':
          return 'Çok fazla deneme yaptınız. Lütfen bir süre bekleyin.';
        case 'email-already-in-use':
          return 'Bu e-posta adresi zaten başka bir hesap tarafından kullanılıyor.';
        default:
          return 'Oturum açma sırasında bir hata oluştu (${e.code})';
      }
    }

    if (e is FirebaseException) {
      switch (e.code) {
        case 'permission-denied':
          return 'Bu işlem için yetkiniz bulunmuyor.';
        case 'unavailable':
          return 'Veritabanı şu an meşgul, lütfen az sonra tekrar deneyin.';
        default:
          return 'Veritabanı hatası oluştu: ${e.message}';
      }
    }

    if (e.toString().contains('SocketException')) {
      return 'Sunucuya bağlanılamadı. İnternet bağlantınızı kontrol edin.';
    }

    return 'Beklenmedik bir sorun oluştu. Teknik ekip bilgilendirildi.';
  }
}
