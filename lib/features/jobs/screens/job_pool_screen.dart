import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/job_provider.dart';
import '../../../../core/models/job_model.dart';
import 'job_detail_screen.dart';

class JobPoolScreen extends StatefulWidget {
  const JobPoolScreen({super.key});

  @override
  State<JobPoolScreen> createState() => _JobPoolScreenState();
}

class _JobPoolScreenState extends State<JobPoolScreen> {
  @override
  Widget build(BuildContext context) {
    // listen: true kalarak Provider'daki her değişimde ekranın 1 kez çizilmesini sağlıyoruz
    final jobProvider = Provider.of<JobProvider>(context);

    // Havuzdaki tüm aktif işleri süzüyoruz
    final List<JobModel> poolJobs = jobProvider.allJobs
        .where((j) => j.status == JobStatus.pending)
        .toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppTheme.offWhite,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          title: const Text(
            "TEKNİK İŞ HAVUZU",
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
                color: AppTheme.primaryBlack),
          ),
          iconTheme: const IconThemeData(color: AppTheme.primaryBlack),
          bottom: const TabBar(
            indicatorColor: AppTheme.primaryBlack,
            indicatorWeight: 3,
            labelColor: AppTheme.primaryBlack,
            unselectedLabelColor: AppTheme.slateGrey,
            dividerColor: AppTheme.borderGrey,
            labelStyle: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
            tabs: [
              Tab(text: "YENİ İLANLAR"),
              Tab(text: "BAŞVURULANLAR"),
              Tab(text: "İNCELENENLER"),
            ],
          ),
        ),
        body: Column(
          children: [
            _buildLightFilterBar(),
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
                          blurRadius: 15,
                          offset: Offset(0, -5))
                    ]),
                child: TabBarView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // --- 1. YENİ İLANLAR --- ✅
                    _StaticJobListView(
                      jobs: poolJobs
                          .where((j) =>
                              j.applicantStatus == "YENİ İLAN" ||
                              j.applicantStatus == null)
                          .toList(),
                      emptyText: "YENİ",
                    ),

                    // --- 2. BAŞVURULANLAR --- ✅
                    _StaticJobListView(
                      jobs: poolJobs
                          .where((j) => j.applicantStatus == "BEKLEMEDE")
                          .toList(),
                      emptyText: "BAŞVURULAN",
                    ),

                    // --- 3. İNCELENENLER --- ✅
                    _StaticJobListView(
                      jobs: poolJobs
                          .where((j) =>
                              j.applicantStatus == "İNCELENDİ" ||
                              j.applicantStatus == "REDDEDILDI")
                          .toList(),
                      emptyText: "İNCELENEN",
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLightFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              height: 52,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderGrey, width: 1.5)),
              child: const Row(
                children: [
                  Icon(Icons.search_rounded,
                      color: AppTheme.slateGrey, size: 20),
                  SizedBox(width: 12),
                  Text("İş emri ara...",
                      style: TextStyle(
                          color: AppTheme.slateGrey,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
                color: AppTheme.primaryBlack,
                borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.tune_rounded,
                color: AppTheme.neonGreen, size: 22),
          ),
        ],
      ),
    );
  }
}

class _StaticJobListView extends StatelessWidget {
  final List<JobModel> jobs;
  final String emptyText;

  const _StaticJobListView({required this.jobs, required this.emptyText});

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inventory_2_outlined,
                size: 60, color: AppTheme.offWhite),
            const SizedBox(height: 16),
            Text("$emptyText İLAN BULUNMUYOR",
                style: const TextStyle(
                    color: AppTheme.slateGrey,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 1.5)),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
      itemCount: jobs.length,
      itemBuilder: (context, index) => _buildLightJobCard(context, jobs[index]),
    );
  }

  Widget _buildLightJobCard(BuildContext context, JobModel job) {
    String formattedDate;
    try {
      formattedDate = DateFormat('dd MMM yyyy', 'tr_TR').format(job.date);
    } catch (e) {
      formattedDate = DateFormat('dd.MM.yyyy').format(job.date);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderGrey, width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (c) => JobDetailScreen(jobId: job.id)),
        ),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectorBadge(job.sector),
                  _buildLightStatusTag(job.applicantStatus ?? "YENİ İLAN"),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                job.title.toUpperCase(),
                style: const TextStyle(
                    color: AppTheme.primaryBlack,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    letterSpacing: -0.5),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on_rounded,
                      size: 14, color: AppTheme.slateGrey),
                  const SizedBox(width: 4),
                  Text(job.location,
                      style: const TextStyle(
                          color: AppTheme.slateGrey,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(formattedDate,
                      style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(color: AppTheme.borderGrey, height: 1)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("SERVİS BÜTÇESİ",
                          style: TextStyle(
                              color: AppTheme.slateGrey,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1)),
                      const SizedBox(height: 4),
                      Text("${job.price.toStringAsFixed(0)} ₺",
                          style: const TextStyle(
                              color: AppTheme.primaryBlack,
                              fontWeight: FontWeight.w900,
                              fontSize: 20)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                        color: AppTheme.neonGreen,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.primaryBlack, width: 1.5)),
                    child: const Text("DETAYLARI GÖR",
                        style: TextStyle(
                            color: AppTheme.primaryBlack,
                            fontWeight: FontWeight.w900,
                            fontSize: 10)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLightStatusTag(String status) {
    bool isNew = status == "YENİ İLAN";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isNew ? AppTheme.primaryBlack : AppTheme.offWhite,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
            color: isNew ? AppTheme.primaryBlack : AppTheme.borderGrey),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
            color: isNew ? AppTheme.neonGreen : AppTheme.slateGrey,
            fontSize: 8,
            fontWeight: FontWeight.w900,
            letterSpacing: 1),
      ),
    );
  }

  Widget _buildSectorBadge(String sector) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: AppTheme.offWhite,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.borderGrey)),
      child: Text(sector.toUpperCase(),
          style: const TextStyle(
              color: AppTheme.slateGrey,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5)),
    );
  }
}
