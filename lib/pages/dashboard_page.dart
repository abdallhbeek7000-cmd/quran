import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:widgets_to_image/widgets_to_image.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../services/theme_provider.dart';
import '../widgets/offline_wrapper.dart';
import 'edit_student_page.dart';

bool _isHolidaySession(Map<String, dynamic> data) {
  if (data['isHoliday'] == true) return true;
  final String type = data['sessionType']?.toString().toLowerCase().trim() ?? '';
  final String status = data['status']?.toString().trim() ?? '';
  return type == 'holiday' || status == 'عطلة';
}

bool _hasRecitation(Map<String, dynamic> data) {
  bool hasMemo = (data['newMemo'] != null && data['newMemo'].toString().trim().isNotEmpty) ||
      (data['newMemorization'] != null && data['newMemorization'].toString().trim().isNotEmpty) ||
      (data['memo'] != null && data['memo'].toString().trim().isNotEmpty) ||
      (data['memorization'] != null && data['memorization'].toString().trim().isNotEmpty) ||
      (data['hifz'] != null && data['hifz'].toString().trim().isNotEmpty) ||
      (data['newMemoPage'] != null && data['newMemoPage'].toString().trim().isNotEmpty) ||
      (data['memoPage'] != null && data['memoPage'].toString().trim().isNotEmpty) ||
      (data['memoFromPage'] != null && data['memoFromPage'].toString().trim().isNotEmpty) ||
      (data['memoToPage'] != null && data['memoToPage'].toString().trim().isNotEmpty) ||
      (data['memoFromSurah'] != null && data['memoFromSurah'].toString().trim().isNotEmpty);

  bool hasReview = (data['review'] != null && data['review'].toString().trim().isNotEmpty) ||
      (data['nearReview'] != null && data['nearReview'].toString().trim().isNotEmpty) ||
      (data['farReview'] != null && data['farReview'].toString().trim().isNotEmpty) ||
      (data['revision'] != null && data['revision'].toString().trim().isNotEmpty) ||
      (data['muraja'] != null && data['muraja'].toString().trim().isNotEmpty) ||
      (data['reviewPage'] != null && data['reviewPage'].toString().trim().isNotEmpty) ||
      (data['reviewFromPage'] != null && data['reviewFromPage'].toString().trim().isNotEmpty) ||
      (data['reviewToPage'] != null && data['reviewToPage'].toString().trim().isNotEmpty) ||
      (data['reviewFromSurah'] != null && data['reviewFromSurah'].toString().trim().isNotEmpty);

  bool hasGrade = (data['memoMark'] != null && data['memoMark'].toString().trim().isNotEmpty) ||
      (data['reviewMark'] != null && data['reviewMark'].toString().trim().isNotEmpty) ||
      (data['grade'] != null && data['grade'].toString().trim().isNotEmpty) ||
      (data['rating'] != null && data['rating'].toString().trim().isNotEmpty);

  bool hasGeneralPages = (data['pages'] != null && data['pages'].toString().trim().isNotEmpty) ||
      (data['fromPage'] != null && data['fromPage'].toString().trim().isNotEmpty) ||
      (data['toPage'] != null && data['toPage'].toString().trim().isNotEmpty);

  return hasMemo || hasReview || hasGrade || hasGeneralPages;
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final Color primaryColor = const Color(0xff425c75);
  final Color accentGold = const Color(0xffd4af37);

  late Future<String> _activeCycleFuture;

  @override
  void initState() {
    super.initState();
    _activeCycleFuture = _fetchActiveCycleId();
  }

  Future<String> _fetchActiveCycleId() async {
    try {
      var cycleSnap = await FirebaseFirestore.instance
          .collection('cycles')
          .where('isCurrent', isEqualTo: true)
          .where('status', isEqualTo: 'active')
          .limit(1)
          .get();

      if (cycleSnap.docs.isNotEmpty) {
        return cycleSnap.docs.first.id;
      }
    } catch (_) {}
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: isDarkMode ? const Color(0xff0b1220) : const Color(0xffeef3f9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "إحصائيات المعهد 📊",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : primaryColor,
            fontFamily: 'Cairo',
            fontSize: 18,
          ),
        ),
        iconTheme: IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
        centerTitle: true,
      ),
      body: FutureBuilder<String>(
        future: _activeCycleFuture,
        builder: (context, cycleSnapshot) {
          if (cycleSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final String activeCycleId = cycleSnapshot.data ?? '';

          return Stack(
            children: [
              // خلفية متدرجة ناعمة ثابتة بدون إعادة رسم
              RepaintBoundary(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDarkMode
                              ? [
                                  const Color(0xff090f1d),
                                  const Color(0xff162238),
                                  const Color(0xff0c1526),
                                ]
                              : [
                                  const Color(0xffe3ebf6),
                                  const Color(0xffd2e2f5),
                                  const Color(0xffeaf1fb),
                                ],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                      ),
                    ),
                    Positioned(
                      top: -60,
                      right: -40,
                      child: Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              accentGold.withOpacity(isDarkMode ? 0.16 : 0.24),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 80,
                      left: -70,
                      child: Container(
                        width: 260,
                        height: 260,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.lightBlueAccent.withOpacity(isDarkMode ? 0.12 : 0.22),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: StreamBuilder<QuerySnapshot>(
                  stream: activeCycleId.isNotEmpty
                      ? FirebaseFirestore.instance
                          .collection('students')
                          .where('cycleId', isEqualTo: activeCycleId)
                          .snapshots()
                      : FirebaseFirestore.instance.collection('students').snapshots(),
                  builder: (context, studentsSnap) {
                    if (studentsSnap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('supervisors').snapshots(),
                      builder: (context, supervisorsSnap) {
                        if (supervisorsSnap.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        return StreamBuilder<QuerySnapshot>(
                          stream: activeCycleId.isNotEmpty
                              ? FirebaseFirestore.instance
                                  .collection('sessions')
                                  .where('cycleId', isEqualTo: activeCycleId)
                                  .snapshots()
                              : FirebaseFirestore.instance.collection('sessions').snapshots(),
                          builder: (context, sessionsSnap) {
                            if (sessionsSnap.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }

                            final allStudentsDocs = studentsSnap.hasData ? studentsSnap.data!.docs : [];
                            final supervisors = supervisorsSnap.hasData ? supervisorsSnap.data!.docs : [];
                            final sessions = sessionsSnap.hasData ? sessionsSnap.data!.docs : [];

                            if (allStudentsDocs.isEmpty && supervisors.isEmpty && sessions.isEmpty) {
                              return Center(
                                child: _buildLiquidGlassContainer(
                                  isDarkMode: isDarkMode,
                                  padding: const EdgeInsets.all(25),
                                  margin: const EdgeInsets.symmetric(horizontal: 20),
                                  tintColor: Colors.orange,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.lock_clock_rounded, color: Colors.orange, size: 55),
                                      const SizedBox(height: 15),
                                      Text(
                                        "لا توجد بيانات مسجلة حالياً 🛑",
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: isDarkMode ? Colors.white : primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            final students = allStudentsDocs.where((doc) {
                              var data = doc.data() as Map<String, dynamic>;
                              bool isArchived = data['archived'] == true || data['isArchived'] == true;
                              bool isStopped = data['isStopped'] == true;
                              String status = data['status']?.toString().toLowerCase() ?? '';
                              return !isArchived && !isStopped && status != 'stopped' && status != 'archived';
                            }).toList();

                            int absentCount = 0;
                            int holidayCount = 0;
                            int unrecitedCount = 0;
                            int noSupervisor = 0;

                            for (var s in sessions) {
                              final data = s.data() as Map<String, dynamic>;
                              if (data['absent'] == true) {
                                absentCount++;
                              } else if (_isHolidaySession(data)) {
                                holidayCount++;
                              } else if (!_hasRecitation(data)) {
                                unrecitedCount++;
                              }
                            }

                            Set<String> activeCircleSupervisorIds = {};

                            for (var s in students) {
                              final data = s.data() as Map<String, dynamic>;
                              String supId = data['supervisorId']?.toString().trim() ?? '';
                              if (supId.isEmpty) {
                                noSupervisor++;
                              } else {
                                activeCircleSupervisorIds.add(supId);
                              }
                            }

                            int activeCirclesCount = activeCircleSupervisorIds.length;
                            int totalStudents = students.length;
                            int assignedStudents = totalStudents - noSupervisor;
                            double assignedPercentage =
                                totalStudents > 0 ? (assignedStudents / totalStudents) : 0.0;

                            return CustomScrollView(
                              physics: const BouncingScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics(),
                              ),
                              slivers: [
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                                  sliver: SliverToBoxAdapter(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _buildHeaderSection(isDarkMode),
                                        const SizedBox(height: 15),
                                        _buildProgressSummaryCard(
                                          totalStudents: totalStudents,
                                          assignedStudents: assignedStudents,
                                          percentage: assignedPercentage,
                                          isDarkMode: isDarkMode,
                                        ),
                                        const SizedBox(height: 18),
                                      ],
                                    ),
                                  ),
                                ),

                                // شبكة الإحصائيات السريعة (6 بطاقات متناسقة 2×3)
                                SliverPadding(
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  sliver: SliverGrid.count(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: 1.04,
                                    children: [
                                      _buildLiquidStatCard(
                                        title: "إجمالي الطلاب",
                                        value: totalStudents.toString(),
                                        subtitle: "طلاب نشطون 👨‍🎓",
                                        icon: Icons.people_alt_rounded,
                                        color: isDarkMode
                                            ? Colors.lightBlueAccent
                                            : Colors.blue.shade600,
                                        isDarkMode: isDarkMode,
                                      ),
                                      _buildLiquidStatCard(
                                        title: "الحلقات الفعالة",
                                        value: activeCirclesCount.toString(),
                                        subtitle: "مشرف لديه طلاب 🕌",
                                        icon: Icons.groups_rounded,
                                        color: Colors.tealAccent.shade700,
                                        isDarkMode: isDarkMode,
                                      ),
                                      _buildTapCard(
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => SupervisorsStudentsCountPage(
                                              cycleId: activeCycleId,
                                            ),
                                          ),
                                        ),
                                        child: _buildLiquidStatCard(
                                          title: "المشرفين",
                                          value: supervisors.length.toString(),
                                          subtitle: "اضغط للتوزيع 👥",
                                          icon: Icons.admin_panel_settings_rounded,
                                          color: isDarkMode ? accentGold : Colors.amber.shade700,
                                          isDarkMode: isDarkMode,
                                        ),
                                      ),
                                      _buildLiquidStatCard(
                                        title: "إجمالي الجلسات",
                                        value: sessions.length.toString(),
                                        subtitle: "جلسة موثقة 📖",
                                        icon: Icons.auto_stories_rounded,
                                        color: Colors.greenAccent.shade700,
                                        isDarkMode: isDarkMode,
                                      ),
                                      _buildTapCard(
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => AllAbsentStudentsSummaryPage(
                                              cycleId: activeCycleId,
                                            ),
                                          ),
                                        ),
                                        child: _buildLiquidStatCard(
                                          title: "طلاب غائبون",
                                          value: absentCount.toString(),
                                          subtitle: "عرض السجل 🚨",
                                          icon: Icons.person_off_rounded,
                                          color: Colors.redAccent.shade200,
                                          isDarkMode: isDarkMode,
                                        ),
                                      ),
                                      // 🌴 بطاقة العطل المسجلة
                                      _buildTapCard(
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => AllHolidayStudentsSummaryPage(
                                              cycleId: activeCycleId,
                                            ),
                                          ),
                                        ),
                                        child: _buildLiquidStatCard(
                                          title: "العطل المسجلة",
                                          value: holidayCount.toString(),
                                          subtitle: "عرض السجل 🌴",
                                          icon: Icons.beach_access_rounded,
                                          color: isDarkMode ? accentGold : const Color(0xffb8860b),
                                          isDarkMode: isDarkMode,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                                  sliver: SliverList(
                                    delegate: SliverChildListDelegate([
                                      _buildActionBanner(
                                        isDarkMode: isDarkMode,
                                        accent: Colors.purpleAccent,
                                        icon: Icons.history_edu_rounded,
                                        title: "حضور بدون تسميع 📝",
                                        subtitle: "جلسات تم حضورها دون تسجيل تسميع",
                                        badgeText: unrecitedCount.toString(),
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => UnrecitedSessionsPage(
                                              cycleId: activeCycleId,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      _buildActionBanner(
                                        isDarkMode: isDarkMode,
                                        accent: accentGold,
                                        icon: Icons.workspace_premium_rounded,
                                        title: "أكثر المشرفين تسميعاً 🏆",
                                        subtitle: "ترتيب المشرفين بحسب إجمالي الجلسات المسجلة",
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => TopSessionSupervisorsPage(
                                              cycleId: activeCycleId,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      _buildActionBanner(
                                        isDarkMode: isDarkMode,
                                        accent: Colors.orange,
                                        icon: Icons.warning_amber_rounded,
                                        title: "طلاب يحتاجون مشرف",
                                        subtitle: noSupervisor > 0
                                            ? "هناك $noSupervisor طالباً ينتظرون التوزيع"
                                            : "تم توزيع جميع الطلاب بنجاح 🎉",
                                        badgeText: noSupervisor.toString(),
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => UnassignedStudentsPage(
                                              cycleId: activeCycleId,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      _buildNotesSection(isDarkMode),
                                    ]),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTapCard({required VoidCallback onTap, required Widget child}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        splashColor: accentGold.withOpacity(0.15),
        highlightColor: Colors.white.withOpacity(0.08),
        onTap: onTap,
        child: child,
      ),
    );
  }

  Widget _buildActionBanner({
    required bool isDarkMode,
    required Color accent,
    required IconData icon,
    required String title,
    required String subtitle,
    String? badgeText,
    required VoidCallback onTap,
  }) {
    return _buildTapCard(
      onTap: onTap,
      child: _buildLiquidGlassContainer(
        isDarkMode: isDarkMode,
        padding: const EdgeInsets.all(16),
        tintColor: accent,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    accent.withOpacity(0.28),
                    accent.withOpacity(0.10),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: accent.withOpacity(0.45), width: 1),
              ),
              child: Icon(icon, color: accent, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color: isDarkMode ? Colors.white : primaryColor,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDarkMode ? Colors.white70 : Colors.black54,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
            if (badgeText != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent, accent.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withOpacity(0.32),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'Cairo',
                  ),
                ),
              )
            else
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: isDarkMode ? accentGold : primaryColor,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "نظرة عامة 👑",
          style: TextStyle(
            color: isDarkMode ? Colors.white : primaryColor,
            fontSize: 25,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        Text(
          "إليك أحدث الإحصائيات والأداء العام للمعهد",
          style: TextStyle(
            color: isDarkMode ? Colors.white60 : Colors.grey[700],
            fontSize: 12.5,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSummaryCard({
    required int totalStudents,
    required int assignedStudents,
    required double percentage,
    required bool isDarkMode,
  }) {
    return _buildLiquidGlassContainer(
      isDarkMode: isDarkMode,
      padding: const EdgeInsets.all(18),
      tintColor: accentGold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.pie_chart_rounded,
                      color: isDarkMode ? accentGold : primaryColor, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    "مؤشر توزيع الطلاب",
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDarkMode ? Colors.white : primaryColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: (isDarkMode ? accentGold : primaryColor).withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${(percentage * 100).toStringAsFixed(0)}%",
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isDarkMode ? accentGold : primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 10,
              backgroundColor:
                  isDarkMode ? Colors.white12 : Colors.black.withOpacity(0.08),
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage == 1.0 ? Colors.greenAccent.shade700 : accentGold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "تم توزيع $assignedStudents طالب من أصل $totalStudents على المشرفين.",
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              color: isDarkMode ? Colors.white60 : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

Widget _buildLiquidStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isDarkMode,
  }) {
    return _buildLiquidGlassContainer(
      isDarkMode: isDarkMode,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      tintColor: color,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.28),
                  color.withOpacity(0.10),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: color.withOpacity(0.45), width: 1.2),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: isDarkMode ? Colors.white : primaryColor,
              fontFamily: 'Cairo',
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : primaryColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                fontFamily: 'Cairo',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection(bool isDarkMode) {
    return _buildLiquidGlassContainer(
      isDarkMode: isDarkMode,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tips_and_updates_rounded,
                  color: isDarkMode ? accentGold : primaryColor, size: 22),
              const SizedBox(width: 8),
              Text(
                "توصيات الإدارة اليومية",
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : primaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          Divider(height: 22, color: isDarkMode ? Colors.white12 : Colors.black12),
          _noteItem("تأكد من توزيع الطلاب الجدد فور تسجيلهم.",
              Icons.person_add_alt_1_rounded, Colors.blueAccent, isDarkMode),
          _noteItem("متابعة تقارير غياب الطلاب وتفعيل الاتصال بأولياء الأمور.",
              Icons.phone_callback_rounded, Colors.greenAccent.shade700, isDarkMode),
          _noteItem("تكريم المشرفين والطلاب المتميزين نهاية كل أسبوع.",
              Icons.military_tech_rounded, accentGold, isDarkMode),
        ],
      ),
    );
  }

  Widget _noteItem(String text, IconData icon, Color color, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.black87,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFamily: 'Cairo',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 🫧 حاوية Liquid Glass خفيفة وعالية السلاسة بدون BackdropFilter ثقيل داخل القوائم
Widget _buildLiquidGlassContainer({
  required Widget child,
  required bool isDarkMode,
  EdgeInsetsGeometry padding = EdgeInsets.zero,
  EdgeInsetsGeometry? margin,
  Color? tintColor,
  double radius = 26,
}) {
  final Color effectiveTint = tintColor ?? Colors.white;
  return RepaintBoundary(
    child: Container(
      width: double.infinity, // 👈 مهم جداً لتمدد البطاقة بالكامل
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDarkMode
              ? [
                  Colors.white.withOpacity(0.11),
                  effectiveTint.withOpacity(0.08),
                  Colors.white.withOpacity(0.04),
                ]
              : [
                  Colors.white.withOpacity(0.84),
                  effectiveTint.withOpacity(0.08),
                  Colors.white.withOpacity(0.58),
                ],
        ),
        border: Border.all(
          color: tintColor != null
              ? tintColor.withOpacity(isDarkMode ? 0.35 : 0.40)
              : (isDarkMode
                  ? Colors.white.withOpacity(0.16)
                  : Colors.white.withOpacity(0.85)),
          width: 1.35,
        ),
        boxShadow: [
          BoxShadow(
            color: (tintColor ?? Colors.black).withOpacity(isDarkMode ? 0.16 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center, // 👈 توسيط كل المحتوى جوا البطاقة
        children: [
          // لمعة زجاجية علوية (Specular Highlight)
          Positioned(
            top: 0,
            left: 18,
            right: 18,
            child: Container(
              height: 1.2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.0),
                    Colors.white.withOpacity(isDarkMode ? 0.35 : 0.95),
                    Colors.white.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: padding,
            child: child,
          ),
        ],
      ),
    ),
  );
}

String _formatDateWithDay(dynamic dateVal) {
  DateTime? dt;
  if (dateVal is Timestamp) {
    dt = dateVal.toDate();
  } else if (dateVal is String && dateVal.isNotEmpty) {
    dt = DateTime.tryParse(dateVal);
  }
  if (dt != null) {
    try {
      initializeDateFormatting('ar_SA', null);
      String dayName = DateFormat('EEEE', 'ar').format(dt);
      String formattedDate = DateFormat('yyyy/MM/dd').format(dt);
      return "$dayName $formattedDate";
    } catch (_) {
      return "${dt.year}/${dt.month}/${dt.day}";
    }
  }
  return dateVal?.toString().split(' ').first ?? 'غير محدد';
}

DateTime _getDateTime(dynamic dateVal) {
  if (dateVal is Timestamp) return dateVal.toDate();
  if (dateVal is String) return DateTime.tryParse(dateVal) ?? DateTime(1970);
  return DateTime(1970);
}

class TopSessionSupervisorsPage extends StatelessWidget {
  final String cycleId;
  const TopSessionSupervisorsPage({super.key, required this.cycleId});

  final Color primaryColor = const Color(0xff425c75);
  final Color accentGold = const Color(0xffd4af37);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return OfflineWrapper(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: isDarkMode ? const Color(0xff0b1220) : const Color(0xffeef3f9),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          title: Text(
            "أكثر المشرفين تسجيلاً للجلسات 🏆",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : primaryColor,
              fontFamily: 'Cairo',
              fontSize: 16,
            ),
          ),
          iconTheme: IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [const Color(0xff090f1d), const Color(0xff162238), const Color(0xff0c1526)]
                      : [const Color(0xffe3ebf6), const Color(0xffd2e2f5), const Color(0xffeaf1fb)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            SafeArea(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('supervisors').snapshots(),
                builder: (context, supSnap) {
                  if (!supSnap.hasData) return const Center(child: CircularProgressIndicator());

                  final supervisors = supSnap.data!.docs;

                  if (supervisors.isEmpty) {
                    return Center(
                      child: Text(
                        "لا يوجد مشرفون مسجلون 📭",
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white70 : primaryColor,
                          fontSize: 15,
                        ),
                      ),
                    );
                  }

                  return StreamBuilder<QuerySnapshot>(
                    stream: cycleId.isNotEmpty
                        ? FirebaseFirestore.instance
                            .collection('sessions')
                            .where('cycleId', isEqualTo: cycleId)
                            .where('absent', isEqualTo: false)
                            .snapshots()
                        : FirebaseFirestore.instance
                            .collection('sessions')
                            .where('absent', isEqualTo: false)
                            .snapshots(),
                    builder: (context, sessionSnap) {
                      if (!sessionSnap.hasData) return const Center(child: CircularProgressIndicator());

                      final sessions = sessionSnap.data!.docs;
                      Map<String, int> supervisorSessionCounts = {};

                      for (var s in sessions) {
                        var data = s.data() as Map<String, dynamic>;
                        if (_isHolidaySession(data)) continue;

                        Set<String> sessionSupervisors = {};

                        List<dynamic>? memoSupList = data['newMemoSupervisorNames'];
                        if (memoSupList != null) {
                          for (var name in memoSupList) {
                            if (name.toString().trim().isNotEmpty) {
                              sessionSupervisors.add(name.toString().trim());
                            }
                          }
                        }

                        List<dynamic>? revSupList = data['reviewSupervisorNames'];
                        if (revSupList != null) {
                          for (var name in revSupList) {
                            if (name.toString().trim().isNotEmpty) {
                              sessionSupervisors.add(name.toString().trim());
                            }
                          }
                        }

                        List<dynamic>? supNamesList = data['supervisorNames'];
                        if (supNamesList != null) {
                          for (var name in supNamesList) {
                            if (name.toString().trim().isNotEmpty) {
                              sessionSupervisors.add(name.toString().trim());
                            }
                          }
                        }

                        String singleSup = data['supervisorName']?.toString().trim() ?? '';
                        if (singleSup.isNotEmpty) {
                          sessionSupervisors.add(singleSup);
                        }

                        for (String supName in sessionSupervisors) {
                          supervisorSessionCounts[supName] =
                              (supervisorSessionCounts[supName] ?? 0) + 1;
                        }
                      }

                      List<Map<String, dynamic>> supervisorsList = supervisors.map((sup) {
                        var supData = sup.data() as Map<String, dynamic>;
                        String supName = supData['name']?.toString().trim() ?? 'مشرف';
                        String imageUrl = supData['imageUrl'] ?? '';

                        return {
                          'id': sup.id,
                          'name': supName,
                          'imageUrl': imageUrl,
                          'count': supervisorSessionCounts[supName] ?? 0,
                        };
                      }).toList();

                      supervisorsList.sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: const EdgeInsets.all(20),
                        itemCount: supervisorsList.length,
                        itemBuilder: (context, index) {
                          final item = supervisorsList[index];
                          final String supName = item['name'];
                          final String imageUrl = item['imageUrl'];
                          final int sessionCount = item['count'];

                          return _buildLiquidGlassContainer(
                            isDarkMode: isDarkMode,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            radius: 22,
                            tintColor: index == 0 ? accentGold : null,
                            child: Row(
                              children: [
                                Stack(
                                  alignment: Alignment.bottomRight,
                                  children: [
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: index == 0
                                              ? accentGold
                                              : primaryColor.withOpacity(0.3),
                                          width: 2,
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: imageUrl.isNotEmpty
                                            ? Image.network(
                                                imageUrl,
                                                width: 50,
                                                height: 50,
                                                fit: BoxFit.cover,
                                                alignment: Alignment.topCenter,
                                                errorBuilder: (c, e, s) => _buildAvatarFallback(
                                                  supName,
                                                  isDarkMode,
                                                  primaryColor,
                                                ),
                                              )
                                            : _buildAvatarFallback(
                                                supName,
                                                isDarkMode,
                                                primaryColor,
                                              ),
                                      ),
                                    ),
                                    if (index == 0)
                                      const CircleAvatar(
                                        radius: 10,
                                        backgroundColor: Colors.amber,
                                        child: Icon(Icons.star_rounded,
                                            size: 12, color: Colors.white),
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        supName,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          fontFamily: 'Cairo',
                                          color: isDarkMode ? Colors.white : primaryColor,
                                        ),
                                      ),
                                      Text(
                                        "الترتيب: #${index + 1}",
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 11,
                                          color: isDarkMode ? Colors.white54 : Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: sessionCount > 0
                                        ? (isDarkMode
                                            ? accentGold.withOpacity(0.2)
                                            : Colors.green.withOpacity(0.12))
                                        : Colors.grey.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: sessionCount > 0
                                          ? (isDarkMode ? accentGold : Colors.green)
                                          : Colors.grey,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    "$sessionCount جلسة",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                      color: sessionCount > 0
                                          ? (isDarkMode ? accentGold : Colors.green.shade800)
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarFallback(String name, bool isDarkMode, Color primaryColor) {
    return Container(
      color: isDarkMode ? primaryColor.withOpacity(0.5) : primaryColor.withOpacity(0.12),
      child: Center(
        child: Text(
          name.isNotEmpty ? name.substring(0, 1) : 'م',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : primaryColor,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}

class SupervisorsStudentsCountPage extends StatelessWidget {
  final String cycleId;
  const SupervisorsStudentsCountPage({super.key, required this.cycleId});

  final Color primaryColor = const Color(0xff425c75);
  final Color accentGold = const Color(0xffd4af37);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return OfflineWrapper(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: isDarkMode ? const Color(0xff0b1220) : const Color(0xffeef3f9),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          title: Text(
            "توزيع الطلاب على المشرفين 👥",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : primaryColor,
              fontFamily: 'Cairo',
              fontSize: 16,
            ),
          ),
          iconTheme: IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [const Color(0xff090f1d), const Color(0xff162238), const Color(0xff0c1526)]
                      : [const Color(0xffe3ebf6), const Color(0xffd2e2f5), const Color(0xffeaf1fb)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            SafeArea(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('supervisors').snapshots(),
                builder: (context, supSnap) {
                  if (!supSnap.hasData) return const Center(child: CircularProgressIndicator());

                  final supervisors = supSnap.data!.docs;

                  return StreamBuilder<QuerySnapshot>(
                    stream: cycleId.isNotEmpty
                        ? FirebaseFirestore.instance
                            .collection('students')
                            .where('cycleId', isEqualTo: cycleId)
                            .snapshots()
                        : FirebaseFirestore.instance.collection('students').snapshots(),
                    builder: (context, stdSnap) {
                      if (!stdSnap.hasData) return const Center(child: CircularProgressIndicator());

                      final studentsDocs = stdSnap.data!.docs;
                      final students = studentsDocs.where((doc) {
                        var data = doc.data() as Map<String, dynamic>;
                        bool isArchived = data['archived'] == true || data['isArchived'] == true;
                        bool isStopped = data['isStopped'] == true;
                        String status = data['status']?.toString().toLowerCase() ?? '';
                        return !isArchived && !isStopped && status != 'stopped' && status != 'archived';
                      }).toList();

                      Map<String, int> supervisorCounts = {};
                      for (var std in students) {
                        var data = std.data() as Map<String, dynamic>;
                        String sId = data['supervisorId']?.toString() ?? '';
                        if (sId.isNotEmpty) {
                          supervisorCounts[sId] = (supervisorCounts[sId] ?? 0) + 1;
                        }
                      }

                      List<Map<String, dynamic>> supervisorsList = supervisors.map((sup) {
                        var supData = sup.data() as Map<String, dynamic>;
                        String supId = sup.id;
                        return {
                          'id': supId,
                          'name': supData['name'] ?? 'مشرف',
                          'imageUrl': supData['imageUrl'] ?? '',
                          'count': supervisorCounts[supId] ?? 0,
                        };
                      }).toList();

                      supervisorsList.sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: const EdgeInsets.all(20),
                        itemCount: supervisorsList.length,
                        itemBuilder: (context, index) {
                          final item = supervisorsList[index];
                          final String supName = item['name'];
                          final String imageUrl = item['imageUrl'];
                          final int studentCount = item['count'];

                          return _buildLiquidGlassContainer(
                            isDarkMode: isDarkMode,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            radius: 22,
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: primaryColor.withOpacity(0.3),
                                      width: 2,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child: imageUrl.isNotEmpty
                                        ? Image.network(
                                            imageUrl,
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                            alignment: Alignment.topCenter,
                                            errorBuilder: (c, e, s) => _buildAvatarFallback(
                                              supName,
                                              isDarkMode,
                                              primaryColor,
                                            ),
                                          )
                                        : _buildAvatarFallback(
                                            supName,
                                            isDarkMode,
                                            primaryColor,
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        supName,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          fontFamily: 'Cairo',
                                          color: isDarkMode ? Colors.white : primaryColor,
                                        ),
                                      ),
                                      Text(
                                        "الترتيب: #${index + 1}",
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 11,
                                          color: isDarkMode ? Colors.white54 : Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: studentCount > 0
                                        ? (isDarkMode
                                            ? accentGold.withOpacity(0.2)
                                            : primaryColor.withOpacity(0.12))
                                        : Colors.grey.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: studentCount > 0
                                          ? (isDarkMode ? accentGold : primaryColor)
                                          : Colors.grey,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    "$studentCount طلاب",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                      color: studentCount > 0
                                          ? (isDarkMode ? accentGold : primaryColor)
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarFallback(String name, bool isDarkMode, Color primaryColor) {
    return Container(
      color: isDarkMode ? primaryColor.withOpacity(0.5) : primaryColor.withOpacity(0.12),
      child: Center(
        child: Text(
          name.isNotEmpty ? name.substring(0, 1) : 'م',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : primaryColor,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}

class AllAbsentStudentsSummaryPage extends StatelessWidget {
  final String cycleId;
  const AllAbsentStudentsSummaryPage({super.key, required this.cycleId});

  final Color primaryColor = const Color(0xff425c75);

  Future<void> _makePhoneCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) return;
    try {
      await Share.share("رقم هاتف ولي الأمر للمتابعة: $phoneNumber");
    } catch (e) {
      debugPrint("Error sharing phone number: $e");
    }
  }

  void _shareAbsenceReportAsImage(
    BuildContext context, {
    required String studentName,
    required List<dynamic> sessions,
  }) {
    final WidgetsToImageController controller = WidgetsToImageController();

    sessions.sort((a, b) {
      dynamic dateA = (a as Map<String, dynamic>)['date'] ?? a['createdAt'] ?? a['timestamp'];
      dynamic dateB = (b as Map<String, dynamic>)['date'] ?? b['createdAt'] ?? b['timestamp'];
      return _getDateTime(dateB).compareTo(_getDateTime(dateA));
    });

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                WidgetsToImage(
                  controller: controller,
                  child: Container(
                    width: 380,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xfff8fafc),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xffcbd5e1), width: 1.5),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 4))
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent.withOpacity(0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.event_busy_rounded,
                                      color: Colors.redAccent, size: 24),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  "إشعار غياب طالب",
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Color(0xff425c75),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xff425c75),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                "تقرير متابعة 📊",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 22, thickness: 1),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xffe2e8f0)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "الطالب: $studentName",
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff1e293b),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "${sessions.length} غيابات",
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "تفاصيل جميع الجلسات المسجلة (حسب التاريخ):",
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xff425c75),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Column(
                          children: sessions.map((session) {
                            var data = session as Map<String, dynamic>;
                            dynamic rawDate = data['date'] ?? data['createdAt'] ?? data['timestamp'];
                            String dateStr = _formatDateWithDay(rawDate);
                            String supervisor = data['supervisorName'] ?? 'غير محدد';
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xfff1f5f9)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.circle, size: 6, color: Colors.redAccent),
                                      const SizedBox(width: 8),
                                      Text(
                                        dateStr,
                                        style: const TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xff334155),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    "المشرف: $supervisor",
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 10,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        const Center(
                          child: Text(
                            "شاكرين لكم حسن التعاون والحرص على التزام الطالب 🌸",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 10,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                    label: const Text(
                      "مشاركة البطاقة كصورة 🚀",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    onPressed: () async {
                      Uint8List? bytes = await controller.capture();
                      if (bytes != null) {
                        final tempDir = await getTemporaryDirectory();
                        final file = await File('${tempDir.path}/absence_card.png').create();
                        await file.writeAsBytes(bytes);

                        if (context.mounted) Navigator.pop(dialogContext);

                        await Share.shareXFiles(
                          [XFile(file.path)],
                          text: "إشعار غياب الطالب: $studentName 📌",
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showStudentAbsenceDetails(
      BuildContext context, String studentName, List<dynamic> sessions, bool isDarkMode) {
    sessions.sort((a, b) {
      dynamic dateA = (a as Map<String, dynamic>)['date'] ?? a['createdAt'] ?? a['timestamp'];
      dynamic dateB = (b as Map<String, dynamic>)['date'] ?? b['createdAt'] ?? b['timestamp'];
      return _getDateTime(dateB).compareTo(_getDateTime(dateA));
    });

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xff131e33) : const Color(0xfff8fafc),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 20, spreadRadius: 5)
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.white24 : Colors.black26,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.person_off_rounded, color: Colors.redAccent, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "سجل غيابات: $studentName",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                        color: isDarkMode ? Colors.white : primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                "إجمالي الغيابات: ${sessions.length} جلسة (مرتبة حسب التاريخ)",
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
              const Divider(height: 30),
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final session = sessions[index] as Map<String, dynamic>;
                    dynamic rawDate =
                        session['date'] ?? session['createdAt'] ?? session['timestamp'];
                    String dateStr = _formatDateWithDay(rawDate);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.white.withOpacity(0.06) : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.redAccent.withOpacity(0.25)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.event_busy_rounded,
                                color: Colors.redAccent, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dateStr,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                    color: isDarkMode ? Colors.white : primaryColor,
                                  ),
                                ),
                                Text(
                                  "المشرف: ${session['supervisorName'] ?? 'غير محدد'}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Cairo',
                                    color: isDarkMode ? Colors.white54 : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _shareAbsenceReportAsImage(
                    context,
                    studentName: studentName,
                    sessions: sessions,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  icon: const Icon(Icons.image_rounded, color: Colors.white),
                  label: const Text(
                    "مشاركة البطاقة كصورة إلكترونية 🖼️",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return OfflineWrapper(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: isDarkMode ? const Color(0xff0b1220) : const Color(0xffeef3f9),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          title: Text(
            "سجل غيابات الطلاب 🚨",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : primaryColor,
              fontFamily: 'Cairo',
              fontSize: 16,
            ),
          ),
          iconTheme: IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [const Color(0xff090f1d), const Color(0xff162238), const Color(0xff0c1526)]
                      : [const Color(0xffe3ebf6), const Color(0xffd2e2f5), const Color(0xffeaf1fb)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            SafeArea(
              child: StreamBuilder<QuerySnapshot>(
                stream: cycleId.isNotEmpty
                    ? FirebaseFirestore.instance
                        .collection('students')
                        .where('cycleId', isEqualTo: cycleId)
                        .snapshots()
                    : FirebaseFirestore.instance.collection('students').snapshots(),
                builder: (context, studentsSnap) {
                  final Map<String, String> phonesByStudentId = {};
                  if (studentsSnap.hasData) {
                    for (var doc in studentsSnap.data!.docs) {
                      final d = doc.data() as Map<String, dynamic>;
                      phonesByStudentId[doc.id] =
                          (d['parentPhone'] ?? d['phone'] ?? '').toString();
                    }
                  }

                  return StreamBuilder<QuerySnapshot>(
                    stream: cycleId.isNotEmpty
                        ? FirebaseFirestore.instance
                            .collection('sessions')
                            .where('cycleId', isEqualTo: cycleId)
                            .where('absent', isEqualTo: true)
                            .snapshots()
                        : FirebaseFirestore.instance
                            .collection('sessions')
                            .where('absent', isEqualTo: true)
                            .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                      final absentSessions = snapshot.data!.docs;

                      if (absentSessions.isEmpty) {
                        return Center(
                          child: Text(
                            "لا توجد أي غيابات مسجلة حتى الآن 🎉",
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white70 : primaryColor,
                              fontSize: 15,
                            ),
                          ),
                        );
                      }

                      Map<String, Map<String, dynamic>> studentAbsenceMap = {};

                      for (var doc in absentSessions) {
                        var data = doc.data() as Map<String, dynamic>;
                        String studentId = data['studentId'] ?? '';
                        String studentName = data['studentName'] ?? 'طالب';

                        if (studentId.isEmpty) continue;

                        if (!studentAbsenceMap.containsKey(studentId)) {
                          studentAbsenceMap[studentId] = {
                            'studentId': studentId,
                            'studentName': studentName,
                            'sessions': [data],
                          };
                        } else {
                          (studentAbsenceMap[studentId]!['sessions'] as List).add(data);
                        }
                      }

                      List<Map<String, dynamic>> sortedAbsenceList =
                          studentAbsenceMap.values.toList();
                      sortedAbsenceList.sort((a, b) =>
                          (b['sessions'] as List).length.compareTo((a['sessions'] as List).length));

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: const EdgeInsets.all(20),
                        itemCount: sortedAbsenceList.length,
                        itemBuilder: (context, index) {
                          final item = sortedAbsenceList[index];
                          final String studentId = item['studentId'];
                          final String studentName = item['studentName'];
                          final List<dynamic> studentSessions = item['sessions'];
                          final int totalAbsences = studentSessions.length;
                          final String lastSupervisorName =
                              studentSessions.last['supervisorName'] ?? 'غير محدد';
                          final String parentPhone = phonesByStudentId[studentId] ?? '';

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(24),
                                onTap: () => _showStudentAbsenceDetails(
                                    context, studentName, studentSessions, isDarkMode),
                                child: _buildLiquidGlassContainer(
                                  isDarkMode: isDarkMode,
                                  padding: const EdgeInsets.all(15),
                                  radius: 24,
                                  tintColor: Colors.redAccent,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                const Icon(Icons.person_off_rounded,
                                                    color: Colors.redAccent, size: 22),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    studentName,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 14,
                                                      fontFamily: 'Cairo',
                                                      color: isDarkMode ? Colors.white : primaryColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.red.shade400,
                                              borderRadius: BorderRadius.circular(12),
                                              boxShadow: [
                                                BoxShadow(
                                                    color: Colors.red.withOpacity(0.3),
                                                    blurRadius: 6)
                                              ],
                                            ),
                                            child: Text(
                                              "$totalAbsences غيابات",
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'Cairo',
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "المشرف (آخر جلسة): $lastSupervisorName",
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontFamily: 'Cairo',
                                          color: isDarkMode ? Colors.white60 : Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          if (parentPhone.isNotEmpty)
                                            TextButton.icon(
                                              style: TextButton.styleFrom(
                                                backgroundColor: Colors.green.withOpacity(0.15),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                              ),
                                              onPressed: () => _makePhoneCall(parentPhone),
                                              icon: const Icon(Icons.phone,
                                                  size: 15, color: Colors.green),
                                              label: const Text(
                                                "اتصال بولي الأمر",
                                                style: TextStyle(
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: 'Cairo',
                                                  fontSize: 11,
                                                ),
                                              ),
                                            )
                                          else
                                            const SizedBox.shrink(),
                                          Text(
                                            "اضغط للتفاصيل والمشاركة 👆",
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: isDarkMode
                                                  ? Colors.amber
                                                  : Colors.amber.shade700,
                                              fontFamily: 'Cairo',
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🌴 صفحة سجل العطل المسجلة للطلاب
class AllHolidayStudentsSummaryPage extends StatelessWidget {
  final String cycleId;
  const AllHolidayStudentsSummaryPage({super.key, required this.cycleId});

  final Color primaryColor = const Color(0xff425c75);
  final Color accentGold = const Color(0xffd4af37);

  Future<void> _makePhoneCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) return;
    try {
      await Share.share("رقم هاتف ولي الأمر للمتابعة: $phoneNumber");
    } catch (e) {
      debugPrint("Error sharing phone number: $e");
    }
  }

  void _shareHolidayReportAsImage(
    BuildContext context, {
    required String studentName,
    required List<dynamic> sessions,
  }) {
    final WidgetsToImageController controller = WidgetsToImageController();

    sessions.sort((a, b) {
      dynamic dateA = (a as Map<String, dynamic>)['date'] ?? a['createdAt'] ?? a['timestamp'];
      dynamic dateB = (b as Map<String, dynamic>)['date'] ?? b['createdAt'] ?? b['timestamp'];
      return _getDateTime(dateB).compareTo(_getDateTime(dateA));
    });

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                WidgetsToImage(
                  controller: controller,
                  child: Container(
                    width: 380,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xfff8fafc),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xffcbd5e1), width: 1.5),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 4))
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: accentGold.withOpacity(0.18),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.beach_access_rounded,
                                      color: accentGold, size: 24),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  "سجل عطل الطالب",
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Color(0xff425c75),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xff425c75),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                "تقرير متابعة 🌴",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 22, thickness: 1),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xffe2e8f0)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "الطالب: $studentName",
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff1e293b),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xffb8860b),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "${sessions.length} عطل",
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "تفاصيل أيام العطل المسجلة (حسب التاريخ):",
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xff425c75),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Column(
                          children: sessions.map((session) {
                            var data = session as Map<String, dynamic>;
                            dynamic rawDate = data['date'] ?? data['createdAt'] ?? data['timestamp'];
                            String dateStr = _formatDateWithDay(rawDate);
                            String supervisor = data['supervisorName'] ?? 'غير محدد';
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xfff1f5f9)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.circle, size: 6, color: accentGold),
                                      const SizedBox(width: 8),
                                      Text(
                                        dateStr,
                                        style: const TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xff334155),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    "المشرف: $supervisor",
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 10,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        const Center(
                          child: Text(
                            "أيام العطل المسجلة لا تُحتسب ضمن الغياب 🌸",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 10,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                    label: const Text(
                      "مشاركة البطاقة كصورة 🚀",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    onPressed: () async {
                      Uint8List? bytes = await controller.capture();
                      if (bytes != null) {
                        final tempDir = await getTemporaryDirectory();
                        final file = await File('${tempDir.path}/holiday_card.png').create();
                        await file.writeAsBytes(bytes);

                        if (context.mounted) Navigator.pop(dialogContext);

                        await Share.shareXFiles(
                          [XFile(file.path)],
                          text: "سجل عطل الطالب: $studentName 🌴",
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showStudentHolidayDetails(
      BuildContext context, String studentName, List<dynamic> sessions, bool isDarkMode) {
    sessions.sort((a, b) {
      dynamic dateA = (a as Map<String, dynamic>)['date'] ?? a['createdAt'] ?? a['timestamp'];
      dynamic dateB = (b as Map<String, dynamic>)['date'] ?? b['createdAt'] ?? b['timestamp'];
      return _getDateTime(dateB).compareTo(_getDateTime(dateA));
    });

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xff131e33) : const Color(0xfff8fafc),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 20, spreadRadius: 5)
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.white24 : Colors.black26,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.beach_access_rounded, color: accentGold, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "سجل عطل: $studentName",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                        color: isDarkMode ? Colors.white : primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                "إجمالي أيام العطل: ${sessions.length} يوم (غير محتسبة بالغياب)",
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
              const Divider(height: 30),
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final session = sessions[index] as Map<String, dynamic>;
                    dynamic rawDate =
                        session['date'] ?? session['createdAt'] ?? session['timestamp'];
                    String dateStr = _formatDateWithDay(rawDate);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.white.withOpacity(0.06) : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: accentGold.withOpacity(0.35)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: accentGold.withOpacity(0.18),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.beach_access_rounded,
                                color: accentGold, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dateStr,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                    color: isDarkMode ? Colors.white : primaryColor,
                                  ),
                                ),
                                Text(
                                  "المشرف: ${session['supervisorName'] ?? 'غير محدد'}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Cairo',
                                    color: isDarkMode ? Colors.white54 : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _shareHolidayReportAsImage(
                    context,
                    studentName: studentName,
                    sessions: sessions,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  icon: const Icon(Icons.image_rounded, color: Colors.white),
                  label: const Text(
                    "مشاركة البطاقة كصورة إلكترونية 🖼️",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return OfflineWrapper(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: isDarkMode ? const Color(0xff0b1220) : const Color(0xffeef3f9),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          title: Text(
            "سجل العطل المسجلة 🌴",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : primaryColor,
              fontFamily: 'Cairo',
              fontSize: 16,
            ),
          ),
          iconTheme: IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [const Color(0xff090f1d), const Color(0xff162238), const Color(0xff0c1526)]
                      : [const Color(0xffe3ebf6), const Color(0xffd2e2f5), const Color(0xffeaf1fb)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            SafeArea(
              child: StreamBuilder<QuerySnapshot>(
                stream: cycleId.isNotEmpty
                    ? FirebaseFirestore.instance
                        .collection('students')
                        .where('cycleId', isEqualTo: cycleId)
                        .snapshots()
                    : FirebaseFirestore.instance.collection('students').snapshots(),
                builder: (context, studentsSnap) {
                  final Map<String, String> phonesByStudentId = {};
                  if (studentsSnap.hasData) {
                    for (var doc in studentsSnap.data!.docs) {
                      final d = doc.data() as Map<String, dynamic>;
                      phonesByStudentId[doc.id] =
                          (d['parentPhone'] ?? d['phone'] ?? '').toString();
                    }
                  }

                  return StreamBuilder<QuerySnapshot>(
                    stream: cycleId.isNotEmpty
                        ? FirebaseFirestore.instance
                            .collection('sessions')
                            .where('cycleId', isEqualTo: cycleId)
                            .snapshots()
                        : FirebaseFirestore.instance.collection('sessions').snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                      final holidaySessions = snapshot.data!.docs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return _isHolidaySession(data);
                      }).toList();

                      if (holidaySessions.isEmpty) {
                        return Center(
                          child: Text(
                            "لا توجد أي عطل مسجلة حتى الآن 🌴",
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white70 : primaryColor,
                              fontSize: 15,
                            ),
                          ),
                        );
                      }

                      Map<String, Map<String, dynamic>> studentHolidayMap = {};

                      for (var doc in holidaySessions) {
                        var data = doc.data() as Map<String, dynamic>;
                        String studentId = data['studentId'] ?? '';
                        String studentName = data['studentName'] ?? 'طالب';

                        if (studentId.isEmpty) continue;

                        if (!studentHolidayMap.containsKey(studentId)) {
                          studentHolidayMap[studentId] = {
                            'studentId': studentId,
                            'studentName': studentName,
                            'sessions': [data],
                          };
                        } else {
                          (studentHolidayMap[studentId]!['sessions'] as List).add(data);
                        }
                      }

                      List<Map<String, dynamic>> sortedHolidayList =
                          studentHolidayMap.values.toList();
                      sortedHolidayList.sort((a, b) =>
                          (b['sessions'] as List).length.compareTo((a['sessions'] as List).length));

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: const EdgeInsets.all(20),
                        itemCount: sortedHolidayList.length,
                        itemBuilder: (context, index) {
                          final item = sortedHolidayList[index];
                          final String studentId = item['studentId'];
                          final String studentName = item['studentName'];
                          final List<dynamic> studentSessions = item['sessions'];
                          final int totalHolidays = studentSessions.length;
                          final String lastSupervisorName =
                              studentSessions.last['supervisorName'] ?? 'غير محدد';
                          final String parentPhone = phonesByStudentId[studentId] ?? '';

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(24),
                                onTap: () => _showStudentHolidayDetails(
                                    context, studentName, studentSessions, isDarkMode),
                                child: _buildLiquidGlassContainer(
                                  isDarkMode: isDarkMode,
                                  padding: const EdgeInsets.all(15),
                                  radius: 24,
                                  tintColor: accentGold,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                Icon(Icons.beach_access_rounded,
                                                    color: accentGold, size: 22),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    studentName,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 14,
                                                      fontFamily: 'Cairo',
                                                      color: isDarkMode ? Colors.white : primaryColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xffb8860b),
                                              borderRadius: BorderRadius.circular(12),
                                              boxShadow: [
                                                BoxShadow(
                                                    color: accentGold.withOpacity(0.35),
                                                    blurRadius: 6)
                                              ],
                                            ),
                                            child: Text(
                                              "$totalHolidays عطل",
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'Cairo',
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "المشرف (آخر عطلة): $lastSupervisorName",
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontFamily: 'Cairo',
                                          color: isDarkMode ? Colors.white60 : Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          if (parentPhone.isNotEmpty)
                                            TextButton.icon(
                                              style: TextButton.styleFrom(
                                                backgroundColor: Colors.green.withOpacity(0.15),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                              ),
                                              onPressed: () => _makePhoneCall(parentPhone),
                                              icon: const Icon(Icons.phone,
                                                  size: 15, color: Colors.green),
                                              label: const Text(
                                                "اتصال بولي الأمر",
                                                style: TextStyle(
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: 'Cairo',
                                                  fontSize: 11,
                                                ),
                                              ),
                                            )
                                          else
                                            const SizedBox.shrink(),
                                          Text(
                                            "اضغط للتفاصيل والمشاركة 👆",
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: isDarkMode
                                                  ? Colors.amber
                                                  : Colors.amber.shade700,
                                              fontFamily: 'Cairo',
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UnrecitedSessionsPage extends StatelessWidget {
  final String cycleId;
  const UnrecitedSessionsPage({super.key, required this.cycleId});

  final Color primaryColor = const Color(0xff425c75);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return OfflineWrapper(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: isDarkMode ? const Color(0xff0b1220) : const Color(0xffeef3f9),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          title: Text(
            "جلسات حضور بدون تسميع 📝",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : primaryColor,
              fontFamily: 'Cairo',
              fontSize: 16,
            ),
          ),
          iconTheme: IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [const Color(0xff090f1d), const Color(0xff162238), const Color(0xff0c1526)]
                      : [const Color(0xffe3ebf6), const Color(0xffd2e2f5), const Color(0xffeaf1fb)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            SafeArea(
              child: StreamBuilder<QuerySnapshot>(
                stream: cycleId.isNotEmpty
                    ? FirebaseFirestore.instance
                        .collection('sessions')
                        .where('cycleId', isEqualTo: cycleId)
                        .where('absent', isEqualTo: false)
                        .snapshots()
                    : FirebaseFirestore.instance
                        .collection('sessions')
                        .where('absent', isEqualTo: false)
                        .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                  final unrecitedDocs = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    if (_isHolidaySession(data)) return false;
                    return !_hasRecitation(data);
                  }).toList();

                  if (unrecitedDocs.isEmpty) {
                    return Center(
                      child: Text(
                        "جميع الجلسات مسجلة بتسميع ممتاز 🎉",
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white70 : primaryColor,
                          fontSize: 15,
                        ),
                      ),
                    );
                  }

                  unrecitedDocs.sort((a, b) {
                    var dataA = a.data() as Map<String, dynamic>;
                    var dataB = b.data() as Map<String, dynamic>;
                    dynamic dateA = dataA['date'] ?? dataA['createdAt'] ?? dataA['timestamp'];
                    dynamic dateB = dataB['date'] ?? dataB['createdAt'] ?? dataB['timestamp'];
                    return _getDateTime(dateB).compareTo(_getDateTime(dateA));
                  });

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.all(20),
                    itemCount: unrecitedDocs.length,
                    itemBuilder: (context, index) {
                      final doc = unrecitedDocs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final String studentName = data['studentName'] ?? 'طالب';
                      final String supervisorName = data['supervisorName'] ?? 'غير محدد';
                      dynamic rawDate = data['date'] ?? data['createdAt'] ?? data['timestamp'];
                      String dateStr = _formatDateWithDay(rawDate);

                      return _buildLiquidGlassContainer(
                        isDarkMode: isDarkMode,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(15),
                        radius: 22,
                        tintColor: Colors.purpleAccent,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.purple.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.history_edu_rounded,
                                  color: Colors.purpleAccent, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    studentName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      fontFamily: 'Cairo',
                                      color: isDarkMode ? Colors.white : primaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "التاريخ: $dateStr",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Cairo',
                                      color: isDarkMode ? Colors.white70 : Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    "المشرف المسؤول: $supervisorName",
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontFamily: 'Cairo',
                                      color: isDarkMode ? Colors.white54 : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UnassignedStudentsPage extends StatelessWidget {
  final String cycleId;
  const UnassignedStudentsPage({super.key, required this.cycleId});

  final Color primaryColor = const Color(0xff425c75);
  final Color accentGold = const Color(0xffd4af37);

  Future<void> _makePhoneCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) return;
    try {
      await Share.share("رقم هاتف ولي الأمر للمتابعة: $phoneNumber");
    } catch (e) {
      debugPrint("Error sharing phone number: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return OfflineWrapper(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: isDarkMode ? const Color(0xff0b1220) : const Color(0xffeef3f9),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          title: Text(
            "الطلاب غير الموزعين ⚠",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : primaryColor,
              fontFamily: 'Cairo',
              fontSize: 16,
            ),
          ),
          iconTheme: IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [const Color(0xff090f1d), const Color(0xff162238), const Color(0xff0c1526)]
                      : [const Color(0xffe3ebf6), const Color(0xffd2e2f5), const Color(0xffeaf1fb)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            SafeArea(
              child: StreamBuilder<QuerySnapshot>(
                stream: cycleId.isNotEmpty
                    ? FirebaseFirestore.instance
                        .collection('students')
                        .where('cycleId', isEqualTo: cycleId)
                        .snapshots()
                    : FirebaseFirestore.instance.collection('students').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                  final unassignedDocs = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    bool isArchived = data['archived'] == true || data['isArchived'] == true;
                    bool isStopped = data['isStopped'] == true;
                    String status = data['status']?.toString().toLowerCase() ?? '';
                    if (isArchived || isStopped || status == 'stopped' || status == 'archived') {
                      return false;
                    }

                    final supId = data['supervisorId'];
                    return supId == null || supId.toString().trim().isEmpty;
                  }).toList();

                  if (unassignedDocs.isEmpty) {
                    return Center(
                      child: Text(
                        "جميع الطلاب موزعين على مشرفين بنجاح 🎉",
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white70 : primaryColor,
                          fontSize: 15,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.all(20),
                    itemCount: unassignedDocs.length,
                    itemBuilder: (context, index) {
                      final doc = unassignedDocs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final String studentName = data['name'] ?? 'طالب بدون اسم';
                      final String serialNumber = data['serial']?.toString() ?? '---';
                      final String parentPhone = data['parentPhone'] ?? data['phone'] ?? '';

                      return _buildLiquidGlassContainer(
                        isDarkMode: isDarkMode,
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(15),
                        radius: 22,
                        tintColor: Colors.orange,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      const Icon(Icons.person_search_rounded,
                                          color: Colors.orange, size: 22),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          studentName,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            fontFamily: 'Cairo',
                                            color: isDarkMode ? Colors.white : primaryColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.orange, width: 0.8),
                                  ),
                                  child: Text(
                                    "رقم: $serialNumber",
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                      color: Colors.orange,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (parentPhone.isNotEmpty)
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.green.withOpacity(0.15),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: () => _makePhoneCall(parentPhone),
                                    icon: const Icon(Icons.phone, size: 15, color: Colors.green),
                                    label: const Text(
                                      "اتصال بولي الأمر",
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Cairo',
                                        fontSize: 11,
                                      ),
                                    ),
                                  )
                                else
                                  const SizedBox.shrink(),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    backgroundColor:
                                        (isDarkMode ? accentGold : primaryColor).withOpacity(0.15),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => EditStudentPage(student: doc),
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    Icons.edit_note_rounded,
                                    size: 16,
                                    color: isDarkMode ? accentGold : primaryColor,
                                  ),
                                  label: Text(
                                    "تعيين مشرف",
                                    style: TextStyle(
                                      color: isDarkMode ? accentGold : primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}