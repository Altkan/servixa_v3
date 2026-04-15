import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../jobs/screens/job_pool_screen.dart';
import '../../jobs/screens/provider_applied_jobs_screen.dart';
import '../../jobs/screens/job_history_screen.dart';
import '../../jobs/screens/discussed_jobs_screen.dart';
import 'provider_confirmed_jobs_screen.dart';
import '../../profile/screens/provider_profile_screen.dart';
import '../../auth/screens/login_screen.dart';
import '../../quotes/screens/provider_quotes_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../../core/providers/job_provider.dart';

class ProviderDashboard extends StatelessWidget {
  const ProviderDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final jobProvider = Provider.of<JobProvider>(context);
    final user = authProvider.currentUser;
    final unreadNotifCount = jobProvider.unreadNotificationsCount;

    if (user == null) {
      return const Scaffold(
          backgroundColor: Color(0xFFF8FAFC),
          body: Center(
              child: CircularProgressIndicator(
                  color: Colors.black, backgroundColor: Color(0xFFCCFF00))));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          "ANA MENÜ",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        centerTitle: true,
        actions: [
          _buildNotificationIcon(context, unreadNotifCount),
          IconButton(
            icon: const Icon(Icons.power_settings_new_rounded,
                color: Colors.black26, size: 22),
            onPressed: () =>
                _showLogoutDialog(context, authProvider, jobProvider),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildExpertHeader(user.fullName, user.rating),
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
                        blurRadius: 30,
                        offset: Offset(0, -10))
                  ]),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
                children: [
                  _mainActionCard(
                    context,
                    "İŞ HAVUZUNU KEŞFET",
                    "Yeni ve yüksek kazançlı projeleri incele",
                    Icons.manage_search_rounded,
                    const Color(0xFFCCFF00),
                    const JobPoolScreen(),
                  ),
                  const SizedBox(height: 40),
                  _sectionTitle("PROFESYONEL PROFİL"),
                  const SizedBox(height: 16),
                  _navTile(
                    context,
                    "Teknik Kimlik",
                    "Sertifikalar, uzmanlıklar ve ekipmanlar",
                    Icons.badge_rounded,
                    Future.value(0),
                    ProviderProfileScreen(user: user, isMasked: false),
                  ),
                  const SizedBox(height: 32),
                  _sectionTitle("SAHA OPERASYONLARI"),
                  const SizedBox(height: 16),
                  _navTile(
                    context,
                    "Aktif Başvurularım",
                    "Teklif verdiğin ve değerlendirilen işler",
                    Icons.hourglass_bottom_rounded,
                    Future.value(jobProvider.pendingJobs.length),
                    const ProviderAppliedJobsScreen(),
                  ),
                  _navTile(
                    context,
                    "Mesajlar ve Detaylar",
                    "Müşterilerle yapılan aktif yazışmalar",
                    Icons.forum_rounded,
                    Future.value(jobProvider.getUnreadMessagesCount()),
                    const DiscussedJobsScreen(),
                  ),
                  _navTile(
                    context,
                    "Servis Teklifleri",
                    "Hazırladığın resmi fiyat teklifleri",
                    Icons.receipt_long_rounded,
                    Future.value(jobProvider.getPendingOffersCount()),
                    const ProviderQuotesScreen(),
                  ),
                  _navTile(
                    context,
                    "Onaylanan & Devam Eden Servisler",
                    "İşleme alınmış ve ödemesi korunan işler",
                    Icons.precision_manufacturing_rounded,
                    Future.value(jobProvider.getOngoingConfirmedJobsCount()),
                    const ProviderConfirmedJobsScreen(),
                  ),
                  _navTile(
                    context,
                    "Servis Arşivi",
                    "Servis geçmişi ve kazanç arşivleri",
                    Icons.history_rounded,
                    Future.value(0),
                    const JobHistoryScreen(isProviderView: true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpertHeader(String name, double rating) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Text("HOŞGELDİN Sn.",
                  style: TextStyle(
                      color: Colors.black38,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2)),
              SizedBox(width: 8),
              Icon(Icons.verified_user_rounded,
                  color: Color(0xFFCCFF00), size: 14),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(name.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.black,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.black, width: 1.5)),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: Color(0xFFCCFF00), size: 18),
                    const SizedBox(width: 6),
                    Text(rating.toStringAsFixed(1),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mainActionCard(BuildContext context, String title, String sub,
      IconData icon, Color color, Widget dest) {
    return GestureDetector(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (c) => dest)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10))
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                  color: Colors.black, shape: BoxShape.circle),
              child: Icon(icon, color: const Color(0xFFCCFF00), size: 32),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: 0.5)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.5),
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.black26, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _navTile(BuildContext context, String title, String sub, IconData icon,
      Future<int> badgeFuture, Widget dest) {
    return FutureBuilder<int>(
        future: badgeFuture,
        builder: (context, snapshot) {
          int count = snapshot.data ?? 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
              ),
              child: ListTile(
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (c) => dest)),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: count > 0 ? Colors.black : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon,
                      size: 20,
                      color:
                          count > 0 ? const Color(0xFFCCFF00) : Colors.black26),
                ),
                title: Text(title.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: -0.2)),
                subtitle: Text(sub,
                    style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
                trailing: count > 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                            color: const Color(0xFFCCFF00),
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: Colors.black, width: 1.5)),
                        child: Text(count.toString(),
                            style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w900,
                                fontSize: 10)),
                      )
                    : const Icon(Icons.chevron_right_rounded,
                        color: Color(0xFFCBD5E1)),
              ),
            ),
          );
        });
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(title,
            style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w900,
                fontSize: 10,
                letterSpacing: 2.5)),
      );

  Widget _buildNotificationIcon(BuildContext context, int count) {
    return IconButton(
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_none_rounded,
              color: Colors.black, size: 24),
          if (count > 0)
            Positioned(
                right: -2,
                top: -2,
                child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        color: const Color(0xFFCCFF00),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 1.5)),
                    constraints:
                        const BoxConstraints(minWidth: 12, minHeight: 12))),
        ],
      ),
      onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (c) => const NotificationsScreen())),
    );
  }

  void _showLogoutDialog(
      BuildContext context, AuthProvider auth, JobProvider job) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: Colors.black, width: 2)),
        title: const Text("SİSTEM ÇIKIŞI",
            style: TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 2)),
        content: const Text(
          "Teknik oturum sonlandırılıp güvenli çıkış yapılsın mı?",
          style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İPTAL",
                  style: TextStyle(
                      color: Color(0xFF94A3B8), fontWeight: FontWeight.w900))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: const Color(0xFFCCFF00),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              job.clearData();
              await auth.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (c) => const LoginScreen()),
                    (route) => false);
              }
            },
            child: const Text("ÇIKIŞ YAP",
                style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}
