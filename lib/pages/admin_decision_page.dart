import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/theme_provider.dart';

class AdminDecisionPage extends StatefulWidget {
  const AdminDecisionPage({super.key});

  @override
  State<AdminDecisionPage> createState() => _AdminDecisionPageState();
}

class _AdminDecisionPageState extends State<AdminDecisionPage> {
  final Color primaryNavy = const Color(0xff1b365d);
  final Color accentGold = const Color(0xffc59b27);

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return "$y/$m/$d";
  }

  void _openDecisionEditor({
    DocumentSnapshot? existingDoc,
    String initialTemplateType = 'decision',
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _DecisionEditorPage(
          existingDoc: existingDoc,
          initialTemplateType: initialTemplateType,
        ),
      ),
    );
  }

  void _showNewTemplatePickerSheet() {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDarkMode;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xff1e293b) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: accentGold.withOpacity(0.4)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 45,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "اختر نوع القالب المطلوب إنشاؤه",
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : primaryNavy,
                  ),
                ),
                const SizedBox(height: 14),
                _buildTemplateOptionTile(
                  isDark: isDark,
                  icon: Icons.gavel_rounded,
                  color: primaryNavy,
                  title: "قرار إداري رسمي",
                  subtitle: "القالب الرسمي المعتمد للقرارات والتعاميم الإدارية",
                  onTap: () {
                    Navigator.pop(ctx);
                    _openDecisionEditor(initialTemplateType: 'decision');
                  },
                ),
                const SizedBox(height: 10),
                _buildTemplateOptionTile(
                  isDark: isDark,
                  icon: Icons.campaign_rounded,
                  color: const Color(0xff0f766e),
                  title: "إعلان بدء دورة قرآنية",
                  subtitle: "بوستر متكامل (الفئة، المواعيد، ميزات الدورة، والتواصل)",
                  onTap: () {
                    Navigator.pop(ctx);
                    _openDecisionEditor(initialTemplateType: 'course_start');
                  },
                ),
                const SizedBox(height: 10),
                _buildTemplateOptionTile(
                  isDark: isDark,
                  icon: Icons.celebration_rounded,
                  color: const Color(0xff155e75),
                  title: "إعلان / دعوة ختام دورة",
                  subtitle: "بوستر حفل ختام الدورة مع بطاقة الموعد وشريط التنويه",
                  onTap: () {
                    Navigator.pop(ctx);
                    _openDecisionEditor(initialTemplateType: 'course_end');
                  },
                ),
                const SizedBox(height: 10),
                _buildTemplateOptionTile(
                  isDark: isDark,
                  icon: Icons.workspace_premium_rounded,
                  color: const Color(0xff7f1d1d),
                  title: "دعوة تكريم (3 تصاميم)",
                  subtitle: "بطاقات دعوة لحفلات ختم القرآن الكريم أو الإجازة",
                  onTap: () {
                    Navigator.pop(ctx);
                    _openDecisionEditor(initialTemplateType: 'honor');
                  },
                ),
                const SizedBox(height: 10),
                _buildTemplateOptionTile(
                  isDark: isDark,
                  icon: Icons.auto_awesome_rounded,
                  color: const Color(0xff065f46),
                  title: "بطاقة تهنئة ومباركة (3 تصاميم)",
                  subtitle: "تهاني الأعياد وشهر رمضان المبارك والمناسبات السعيدة",
                  onTap: () {
                    Navigator.pop(ctx);
                    _openDecisionEditor(initialTemplateType: 'congrats');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateOptionTile({
    required bool isDark,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accentGold.withOpacity(0.45)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : primaryNavy,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: isDark ? accentGold : color,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(String docId, String title) async {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDarkMode;
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: isDark ? const Color(0xff1e293b) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            "حذف البطاقة المحفوظة",
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isDark ? Colors.white : primaryNavy,
            ),
          ),
          content: Text(
            "هل أنت متأكد من حذف ($title) نهائياً من السجل؟",
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13.5,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                "إلغاء",
                style: TextStyle(fontFamily: 'Cairo', color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                await FirebaseFirestore.instance
                    .collection('admin_decisions')
                    .doc(docId)
                    .delete();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.redAccent,
                    content: Text(
                      "تم الحذف بنجاح",
                      style: TextStyle(fontFamily: 'Cairo'),
                    ),
                  ),
                );
              },
              child: const Text(
                "حذف",
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openPreviewAndShareSheet(Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (ctx) => _SavedDecisionPreviewDialog(data: data),
    );
  }

  Map<String, dynamic> _templateBadgeInfo(String templateType) {
    switch (templateType) {
      case 'course_start':
      case 'course':
        return {
          'label': 'بدء دورة',
          'icon': Icons.campaign_rounded,
          'color': const Color(0xff0f766e),
        };
      case 'course_end':
        return {
          'label': 'ختام دورة',
          'icon': Icons.celebration_rounded,
          'color': const Color(0xff155e75),
        };
      case 'honor':
        return {
          'label': 'دعوة تكريم',
          'icon': Icons.workspace_premium_rounded,
          'color': const Color(0xff7f1d1d),
        };
      case 'congrats':
        return {
          'label': 'بطاقة تهنئة',
          'icon': Icons.auto_awesome_rounded,
          'color': const Color(0xff065f46),
        };
      default:
        return {
          'label': 'قرار إداري',
          'icon': Icons.gavel_rounded,
          'color': primaryNavy,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor:
            isDark ? const Color(0xff0b1120) : const Color(0xfff1f5f9),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          centerTitle: true,
          iconTheme: IconThemeData(color: isDark ? Colors.white : primaryNavy),
          title: Text(
            "القرارات والإعلانات والتهاني 📜",
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: isDark ? Colors.white : primaryNavy,
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: isDark ? accentGold : primaryNavy,
          foregroundColor: isDark ? Colors.black : Colors.white,
          onPressed: _showNewTemplatePickerSheet,
          icon: const Icon(Icons.add_circle_outline_rounded),
          label: const Text(
            "إنشاء بطاقة جديدة",
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
            ),
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('admin_decisions')
              .orderBy('issueDate', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  "حدث خطأ أثناء تحميل السجل",
                  style: TextStyle(fontFamily: 'Cairo'),
                ),
              );
            }

            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: accentGold.withOpacity(0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.gavel_rounded,
                          size: 54,
                          color: isDark ? accentGold : primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "لا توجد بطاقات محفوظة بعد",
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "اضغط على زر (إنشاء بطاقة جديدة) بالأسفل لاختيار قالب قرار إداري أو بدء دورة أو ختام دورة أو تكريم أو تهنئة.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12.5,
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 95),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data() as Map<String, dynamic>;

                String templateType =
                    (data['templateType'] ?? 'decision').toString();
                if (templateType == 'course') templateType = 'course_start';

                final badge = _templateBadgeInfo(templateType);
                final Color badgeColor = data['themeColor'] is int
                    ? Color(data['themeColor'])
                    : (badge['color'] as Color);

                final String title = data['title'] ?? 'قرار إداري';
                final String decNum = (data['decisionNumber'] ?? '').toString();
                final String cleanBody = (data['body'] ?? '')
                    .toString()
                    .replaceAll('[', '')
                    .replaceAll(']', '');
                final String managerName = data['managerName'] ?? '';
                final String hijriDate = (data['hijriDate'] ?? '').toString();
                final bool isRange = data['isDateRange'] == true;

                final DateTime issueDate = data['issueDate'] is Timestamp
                    ? (data['issueDate'] as Timestamp).toDate()
                    : DateTime.now();
                final DateTime? fromDate = data['fromDate'] is Timestamp
                    ? (data['fromDate'] as Timestamp).toDate()
                    : null;
                final DateTime? toDate = data['toDate'] is Timestamp
                    ? (data['toDate'] as Timestamp).toDate()
                    : null;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xff1e293b) : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: accentGold.withOpacity(0.38),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    badge['icon'] as IconData,
                                    color: isDark ? accentGold : badgeColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              decNum.isNotEmpty &&
                                                      templateType == 'decision'
                                                  ? "$title (رقم $decNum)"
                                                  : title,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontWeight: FontWeight.w800,
                                                fontSize: 15,
                                                color: isDark
                                                    ? Colors.white
                                                    : primaryNavy,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color:
                                                  badgeColor.withOpacity(0.14),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              badge['label'] as String,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold,
                                                color: isDark
                                                    ? accentGold
                                                    : badgeColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "${_arabicDayName(issueDate)} • ${_formatDate(issueDate)} م${hijriDate.isNotEmpty ? ' | $hijriDate' : ''}",
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: isDark
                                              ? accentGold
                                              : Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (isRange && fromDate != null && toDate != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: accentGold.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "المدة: من ${_formatDate(fromDate)} إلى ${_formatDate(toDate)}",
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? accentGold : primaryNavy,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Text(
                              cleanBody,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12.5,
                                height: 1.6,
                                color:
                                    isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                            if (managerName.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                "مدير المعهد: $managerName",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      isDark ? Colors.white54 : Colors.black54,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.black.withOpacity(0.2)
                              : const Color(0xfff8fafc),
                          borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(21)),
                          border: Border(
                            top: BorderSide(
                              color: isDark
                                  ? Colors.white.withOpacity(0.08)
                                  : Colors.grey.shade200,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildCardActionBtn(
                                icon: Icons.share_rounded,
                                label: "معاينة / واتساب",
                                color: const Color(0xff10b981),
                                onTap: () => _openPreviewAndShareSheet(data),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildCardActionBtn(
                              icon: Icons.edit_rounded,
                              label: "تعديل",
                              color: isDark ? accentGold : primaryNavy,
                              onTap: () => _openDecisionEditor(
                                existingDoc: doc,
                                initialTemplateType: templateType,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildCardActionBtn(
                              icon: Icons.delete_outline_rounded,
                              label: "حذف",
                              color: Colors.redAccent,
                              onTap: () => _confirmDelete(doc.id, title),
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
    );
  }

  Widget _buildCardActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// دوال مساعدة لحساب اليوم والتاريخ الهجري وتصيير الصورة (طولي أو عرضي بدقة 4K)
// ============================================================================
String _arabicDayName(DateTime date) {
  const days = {
    DateTime.saturday: "السبت",
    DateTime.sunday: "الأحد",
    DateTime.monday: "الإثنين",
    DateTime.tuesday: "الثلاثاء",
    DateTime.wednesday: "الأربعاء",
    DateTime.thursday: "الخميس",
    DateTime.friday: "الجمعة",
  };
  return days[date.weekday] ?? "";
}

String _toApproximateHijriString(DateTime date) {
  int y = date.year;
  int m = date.month;
  int d = date.day;

  int jd;
  if ((y > 1582) ||
      ((y == 1582) && (m > 10)) ||
      ((y == 1582) && (m == 10) && (d > 14))) {
    jd = ((1461 * (y + 4800 + ((m - 14) ~/ 12))) ~/ 4) +
        ((367 * (m - 2 - 12 * ((m - 14) ~/ 12))) ~/ 12) -
        ((3 * ((y + 4900 + ((m - 14) ~/ 12)) ~/ 100)) ~/ 4) +
        d -
        32075;
  } else {
    jd = 367 * y -
        ((7 * (y + 5001 + ((m - 9) ~/ 7))) ~/ 4) +
        ((275 * m) ~/ 9) +
        d +
        1729777;
  }

  int l = jd - 1948440 + 10632;
  int n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  int j = (((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719)) +
      ((l ~/ 5670) * ((43 * l) ~/ 15238));
  l = l -
      (((30 - j) ~/ 15) * ((17719 * j) ~/ 50)) -
      ((j ~/ 16) * ((15238 * j) ~/ 43)) +
      29;
  int hMonth = (24 * l) ~/ 709;
  int hDay = l - ((709 * hMonth) ~/ 24);
  int hYear = 30 * n + j - 30;

  const hijriMonths = [
    "",
    "محرم",
    "صفر",
    "ربيع الأول",
    "ربيع الآخر",
    "جمادى الأولى",
    "جمادى الآخرة",
    "رجب",
    "شعبان",
    "رمضان",
    "شوال",
    "ذو القعدة",
    "ذو الحجة",
  ];

  final monthName = (hMonth >= 1 && hMonth <= 12) ? hijriMonths[hMonth] : "";
  return "$hDay $monthName $hYear هـ";
}

Color _defaultThemeColorForType(String templateType) {
  switch (templateType) {
    case 'course_start':
    case 'course':
      return const Color(0xff0f766e);
    case 'course_end':
      return const Color(0xff155e75);
    case 'honor':
      return const Color(0xff7f1d1d);
    case 'congrats':
      return const Color(0xff065f46);
    default:
      return const Color(0xff1b365d);
  }
}

String _defaultFooterRightTextForType(String templateType) {
  switch (templateType) {
    case 'course_start':
    case 'course':
      return "بادر بالتسجيل والمشاركة ✨";
    case 'course_end':
      return "بحضوركم تكتمل فرحتنا 🤍";
    case 'honor':
      return "بحضوركم تكتمل فرحتنا 🤍";
    case 'congrats':
      return "كل عام وأنتم بخير 🌙";
    default:
      return "والله وليّ التوفيق";
  }
}

Future<Uint8List?> _renderTrue4KPosterBytes(
  BuildContext context,
  Widget posterWidget, {
  bool isLandscape = false,
}) async {
  OverlayEntry? entry;
  try {
    final GlobalKey offscreenKey = GlobalKey();
    final OverlayState overlayState = Overlay.of(context, rootOverlay: true);
    final double logicalWidth = isLandscape ? 760.0 : 460.0;

    entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -10000,
        top: 0,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(1080, 1920),
            devicePixelRatio: 3.0,
          ),
          child: Material(
            color: Colors.transparent,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SizedBox(
                width: logicalWidth,
                child: RepaintBoundary(
                  key: offscreenKey,
                  child: posterWidget,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlayState.insert(entry);
    await Future.delayed(const Duration(milliseconds: 250));
    await WidgetsBinding.instance.endOfFrame;

    final RenderObject? renderObj =
        offscreenKey.currentContext?.findRenderObject();
    if (renderObj is! RenderRepaintBoundary) {
      entry.remove();
      return null;
    }

    final ui.Image image = await renderObj.toImage(pixelRatio: 3.0);
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);

    entry.remove();
    entry = null;
    return byteData?.buffer.asUint8List();
  } catch (e) {
    entry?.remove();
    debugPrint("خطأ في تصيير صورة 4K: $e");
    return null;
  }
}

/// بناء البوستر المناسب تلقائياً حسب نوع القالب وإعدادات الإظهار/الإخفاء
Widget _buildPosterByTemplateType({
  required String templateType,
  required int designVariant,
  required Color themeColor,
  required String footerRightText,
  required String title,
  required String decisionNumber,
  required String hijriDate,
  required String body,
  required bool isPlaceholderBody,
  required String managerName,
  required DateTime issueDate,
  required bool isDateRange,
  required DateTime fromDate,
  required DateTime toDate,
  required Color bodyColor,
  required Color highlightColor,
  required double bodyFontSize,
  required bool isLandscape,
  String subtitleTag = '',
  String eventDetail1 = '',
  String eventDetail2 = '',
  String honoreeName = '',
  String hadithText = '',
  String ageGroupText = '',
  String featuresListText = '',
  String contactPhone = '',
  String contactSocial = '',
  String contactAddress = '',
  String bottomBannerText = '',
  bool showHadithBox = true,
  bool showScheduleBox = true,
  bool showFeaturesBox = true,
  bool showContactFooter = true,
  bool showBottomBanner = true,
  bool showSignatureRow = true,
}) {
  if (templateType == 'course_start' || templateType == 'course') {
    return CourseStartPoster(
      themeColor: themeColor,
      footerRightText: footerRightText,
      title: title,
      courseBadge: subtitleTag,
      hadithText: hadithText,
      ageGroupText: ageGroupText,
      hijriDate: hijriDate,
      body: body,
      isPlaceholderBody: isPlaceholderBody,
      managerName: managerName,
      issueDate: issueDate,
      isDateRange: isDateRange,
      fromDate: fromDate,
      toDate: toDate,
      scheduleDaysInfo: eventDetail1,
      scheduleTimeInfo: eventDetail2,
      featuresListText: featuresListText,
      contactPhone: contactPhone,
      contactSocial: contactSocial,
      contactAddress: contactAddress,
      showHadithBox: showHadithBox,
      showScheduleBox: showScheduleBox,
      showFeaturesBox: showFeaturesBox,
      showContactFooter: showContactFooter,
      showSignatureRow: showSignatureRow,
      bodyColor: bodyColor,
      highlightColor: highlightColor,
      bodyFontSize: bodyFontSize,
      isLandscape: isLandscape,
    );
  } else if (templateType == 'course_end') {
    return CourseEndPoster(
      themeColor: themeColor,
      footerRightText: footerRightText,
      title: title,
      courseBadge: subtitleTag,
      hijriDate: hijriDate,
      body: body,
      isPlaceholderBody: isPlaceholderBody,
      managerName: managerName,
      issueDate: issueDate,
      ceremonyDateText: eventDetail1,
      ceremonyTimeText: eventDetail2,
      bottomBannerText: bottomBannerText,
      showScheduleBox: showScheduleBox,
      showBottomBanner: showBottomBanner,
      showSignatureRow: showSignatureRow,
      bodyColor: bodyColor,
      highlightColor: highlightColor,
      bodyFontSize: bodyFontSize,
      isLandscape: isLandscape,
    );
  } else if (templateType == 'honor') {
    return HonorInvitationPoster(
      designVariant: designVariant,
      themeColor: themeColor,
      footerRightText: footerRightText,
      title: title,
      honorBadge: subtitleTag,
      honoreeName: honoreeName,
      hijriDate: hijriDate,
      body: body,
      isPlaceholderBody: isPlaceholderBody,
      managerName: managerName,
      issueDate: issueDate,
      eventTimeInfo: eventDetail1,
      eventPlaceInfo: eventDetail2,
      bodyColor: bodyColor,
      highlightColor: highlightColor,
      bodyFontSize: bodyFontSize,
      isLandscape: isLandscape,
    );
  } else if (templateType == 'congrats') {
    return CongratulationPoster(
      designVariant: designVariant,
      themeColor: themeColor,
      footerRightText: footerRightText,
      title: title,
      occasionBadge: subtitleTag,
      recipientName: honoreeName,
      hijriDate: hijriDate,
      body: body,
      isPlaceholderBody: isPlaceholderBody,
      managerName: managerName,
      issueDate: issueDate,
      bodyColor: bodyColor,
      highlightColor: highlightColor,
      bodyFontSize: bodyFontSize,
      isLandscape: isLandscape,

    );
  }

  return OfficialDecisionPoster(
    title: title,
    decisionNumber: decisionNumber,
    hijriDate: hijriDate,
    body: body,
    isPlaceholderBody: isPlaceholderBody,
    managerName: managerName,
    issueDate: issueDate,
    isDateRange: isDateRange,
    fromDate: fromDate,
    toDate: toDate,
    footerRightText: footerRightText,
    bodyColor: bodyColor,
    highlightColor: highlightColor,
    bodyFontSize: bodyFontSize,
    isLandscape: isLandscape,
  );
}

// ============================================================================
// صفحة إنشاء أو تعديل البطاقة
// ============================================================================
class _DecisionEditorPage extends StatefulWidget {
  final DocumentSnapshot? existingDoc;
  final String initialTemplateType;

  const _DecisionEditorPage({
    this.existingDoc,
    this.initialTemplateType = 'decision',
  });

  @override
  State<_DecisionEditorPage> createState() => _DecisionEditorPageState();
}

class _DecisionEditorPageState extends State<_DecisionEditorPage> {
  final GlobalKey _posterKey = GlobalKey();

  // 'decision' | 'course_start' | 'course_end' | 'honor' | 'congrats'
  late String _templateType;
  int _designVariant = 0;

  late final TextEditingController _titleController;
  late final TextEditingController _decisionNumberController;
  late final TextEditingController _hijriDateController;
  late final TextEditingController _bodyController;
  late final TextEditingController _managerNameController;
  late final TextEditingController _footerRightTextController;

  late final TextEditingController _subtitleTagController;
  late final TextEditingController _honoreeNameController;
  late final TextEditingController _eventDetail1Controller;
  late final TextEditingController _eventDetail2Controller;

  // حقول خاصة بقالب بدء الدورة وختام الدورة
  late final TextEditingController _hadithController;
  late final TextEditingController _ageGroupController;
  late final TextEditingController _featuresController;
  late final TextEditingController _contactPhoneController;
  late final TextEditingController _contactSocialController;
  late final TextEditingController _contactAddressController;
  late final TextEditingController _bottomBannerController;

  // أزرار الإظهار / الإخفاء (تطفئة العناصر غير المطلوبة)
  bool _showHadithBox = true;
  bool _showScheduleBox = true;
  bool _showFeaturesBox = true;
  bool _showContactFooter = true;
  bool _showBottomBanner = true;
  bool _showSignatureRow = true;

  late DateTime _issueDate;
  late bool _isDateRange;
  late DateTime _fromDate;
  late DateTime _toDate;

  bool _isLandscape = false;

  late int _themeColorValue;
  int _bodyColorValue = 0xff1b365d;
  int _highlightColorValue = 0xffb91c1c;
  double _bodyFontSize = 15.0;

  bool _isSaving = false;
  bool _isExporting = false;

  final Color primaryNavy = const Color(0xff1b365d);
  final Color accentGold = const Color(0xffc59b27);

  final List<Map<String, dynamic>> _cardThemeColors = const [
    {"name": "تركوازي", "value": 0xff0f766e},
    {"name": "كحلي ملكي", "value": 0xff1b365d},
    {"name": "أزرق بترولي", "value": 0xff155e75},
    {"name": "زمردي", "value": 0xff065f46},
    {"name": "عنابي", "value": 0xff7f1d1d},
    {"name": "ذهبي داكن", "value": 0xff854d0e},
    {"name": "بنفسجي", "value": 0xff4c1d95},
  ];

  final List<Map<String, dynamic>> _textColors = const [
    {"name": "كحلي ملكي", "value": 0xff1b365d},
    {"name": "أخضر زمردي", "value": 0xff065f46},
    {"name": "تركوازي", "value": 0xff0f766e},
    {"name": "عنابي", "value": 0xff881337},
    {"name": "أسود فحمي", "value": 0xff1f2937},
  ];

  final List<Map<String, dynamic>> _highlightColors = const [
    {"name": "أحمر بارز", "value": 0xffb91c1c},
    {"name": "ذهبي ملكي", "value": 0xffb47b12},
    {"name": "أخضر زمردي", "value": 0xff047857},
    {"name": "أزرق ساطع", "value": 0xff1d4ed8},
    {"name": "بنفسجي", "value": 0xff6d28d9},
  ];

  bool get _isEditing => widget.existingDoc != null;

  @override
  void initState() {
    super.initState();
    final data = widget.existingDoc?.data() as Map<String, dynamic>?;

    String rawType =
        (data?['templateType'] ?? widget.initialTemplateType).toString();
    if (rawType == 'course') rawType = 'course_start';
    _templateType = rawType;

    _designVariant =
        data?['designVariant'] is int ? (data!['designVariant'] as int) : 0;

    _issueDate = data?['issueDate'] is Timestamp
        ? (data!['issueDate'] as Timestamp).toDate()
        : DateTime.now();

    String defaultTitle = "قرار إداري";
    String defaultBody = "";
    if (_templateType == 'course_start') {
      defaultTitle = "دورة القرآن الكريم";
      defaultBody =
          "تُعلن إدارة معهد الشيخ سعيد العبدالله عن بدء التسجيل وانطلاق الدورة القرآنية لتحفيظ القرآن الكريم وتجويده وتلاوته.";
    } else if (_templateType == 'course_end') {
      defaultTitle = "ختام الدورة القرآنية";
      defaultBody =
          "تتشرف إدارة معهد الشيخ سعيد العبدالله بدعوتكم لحضور حفل [ختام الدورة القرآنية] وتكريم الطلاب المتميزين.";
    } else if (_templateType == 'honor') {
      defaultTitle = "دعوة حفل تكريم";
    } else if (_templateType == 'congrats') {
      defaultTitle = "تهنئة ومباركة";
    }

    _titleController =
        TextEditingController(text: data?['title'] ?? defaultTitle);
    _decisionNumberController = TextEditingController(
        text: (data?['decisionNumber'] ?? '').toString());
    _hijriDateController = TextEditingController(
      text: (data?['hijriDate'] ?? '').toString().trim().isNotEmpty
          ? data!['hijriDate']
          : _toApproximateHijriString(_issueDate),
    );
    _bodyController = TextEditingController(
      text: (data?['body'] ?? '').toString().isNotEmpty
          ? data!['body']
          : defaultBody,
    );
    _managerNameController =
        TextEditingController(text: data?['managerName'] ?? '');

    final String savedFooterRight =
        (data?['footerRightText'] ?? '').toString().trim();
    _footerRightTextController = TextEditingController(
      text: savedFooterRight.isNotEmpty
          ? savedFooterRight
          : _defaultFooterRightTextForType(_templateType),
    );

    String defaultSub = '';
    String defaultDet1 = '';
    String defaultDet2 = '';
    if (_templateType == 'course_start') {
      defaultSub = 'الدورة القرآنية المباركة';
      defaultDet1 = 'السبت - الإثنين - الأربعاء';
      defaultDet2 = 'من صلاة العصر حتى المغرب';
    } else if (_templateType == 'course_end') {
      defaultSub = 'حفل تكريم وختام';
      defaultDet1 = '${_arabicDayName(_issueDate)} ${_formatDate(_issueDate)} م';
      defaultDet2 = 'بعد صلاة العصر مباشرة';
    } else if (_templateType == 'honor') {
      defaultSub = 'ختم القرآن الكريم كاملاً';
    } else if (_templateType == 'congrats') {
      defaultSub = 'أطيب التهاني والتبريكات';
    }

    _subtitleTagController = TextEditingController(
      text: (data?['subtitleTag'] ?? defaultSub).toString(),
    );
    _honoreeNameController =
        TextEditingController(text: (data?['honoreeName'] ?? '').toString());
    _eventDetail1Controller = TextEditingController(
      text: (data?['eventDetail1'] ?? defaultDet1).toString(),
    );
    _eventDetail2Controller = TextEditingController(
      text: (data?['eventDetail2'] ?? defaultDet2).toString(),
    );

    _hadithController = TextEditingController(
      text: (data?['hadithText'] ??
              'قال رسول الله ﷺ: «خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ»')
          .toString(),
    );
    _ageGroupController = TextEditingController(
      text: (data?['ageGroupText'] ?? 'لكافة المراحل العمرية والدراسية')
          .toString(),
    );
    _featuresController = TextEditingController(
      text: (data?['featuresListText'] ??
              'متابعة الطالب بشكل مستمر | نظام مكثف وبرنامج منتظم | دروس ومحاضرات دينية | تواصل دائم مع الأهل | رحلات وأنشطة ترفيهية | مكافآت وهدايا قيمة')
          .toString(),
    );
    _contactPhoneController = TextEditingController(
      text: (data?['contactPhone'] ?? '').toString(),
    );
    _contactSocialController = TextEditingController(
      text: (data?['contactSocial'] ?? 'معهد الشيخ سعيد العبدالله').toString(),
    );
    _contactAddressController = TextEditingController(
      text: (data?['contactAddress'] ?? 'حماة - حي البرناوي').toString(),
    );
    _bottomBannerController = TextEditingController(
      text: (data?['bottomBannerText'] ?? 'يوجد مكان مخصص للنساء').toString(),
    );

    _showHadithBox = data?['showHadithBox'] ?? true;
    _showScheduleBox = data?['showScheduleBox'] ?? true;
    _showFeaturesBox = data?['showFeaturesBox'] ?? true;
    _showContactFooter = data?['showContactFooter'] ?? true;
    _showBottomBanner = data?['showBottomBanner'] ?? true;
    _showSignatureRow = data?['showSignatureRow'] ?? true;

    _isDateRange = data?['isDateRange'] == true;
    _isLandscape = data?['isLandscape'] == true;
    _fromDate = data?['fromDate'] is Timestamp
        ? (data!['fromDate'] as Timestamp).toDate()
        : DateTime.now();
    _toDate = data?['toDate'] is Timestamp
        ? (data!['toDate'] as Timestamp).toDate()
        : DateTime.now().add(const Duration(days: 1));

    _themeColorValue = data?['themeColor'] is int
        ? (data!['themeColor'] as int)
        : _defaultThemeColorForType(_templateType).value;

    if (data?['bodyColor'] is int) {
      _bodyColorValue = data!['bodyColor'];
    } else {
      _bodyColorValue = _themeColorValue;
    }

    if (data?['highlightColor'] is int) {
      _highlightColorValue = data!['highlightColor'];
    }
    if (data?['bodyFontSize'] is num) {
      _bodyFontSize = (data!['bodyFontSize'] as num).toDouble();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _decisionNumberController.dispose();
    _hijriDateController.dispose();
    _bodyController.dispose();
    _managerNameController.dispose();
    _footerRightTextController.dispose();
    _subtitleTagController.dispose();
    _honoreeNameController.dispose();
    _eventDetail1Controller.dispose();
    _eventDetail2Controller.dispose();
    _hadithController.dispose();
    _ageGroupController.dispose();
    _featuresController.dispose();
    _contactPhoneController.dispose();
    _contactSocialController.dispose();
    _contactAddressController.dispose();
    _bottomBannerController.dispose();
    super.dispose();
  }

  void _switchTemplateType(String newType) {
    if (_templateType == newType) return;
    setState(() {
      _templateType = newType;
      _designVariant = 0;
      _themeColorValue = _defaultThemeColorForType(newType).value;
      _bodyColorValue = _themeColorValue;
      _footerRightTextController.text = _defaultFooterRightTextForType(newType);

      if (newType == 'decision') {
        _titleController.text = "قرار إداري";
      } else if (newType == 'course_start') {
        _titleController.text = "دورة القرآن الكريم";
        _subtitleTagController.text = "الدورة القرآنية المباركة";
        _eventDetail1Controller.text = "السبت - الإثنين - الأربعاء";
        _eventDetail2Controller.text = "من صلاة العصر حتى المغرب";
        _bodyController.text =
            "تُعلن إدارة معهد الشيخ سعيد العبدالله عن بدء التسجيل وانطلاق الدورة القرآنية لتحفيظ القرآن الكريم وتجويده وتلاوته.";
      } else if (newType == 'course_end') {
        _titleController.text = "ختام الدورة القرآنية";
        _subtitleTagController.text = "حفل تكريم وختام";
        _eventDetail1Controller.text =
            "${_arabicDayName(_issueDate)} ${_formatDate(_issueDate)} م";
        _eventDetail2Controller.text = "بعد صلاة العصر مباشرة";
        _bodyController.text =
            "تتشرف إدارة معهد الشيخ سعيد العبدالله بدعوتكم لحضور حفل [ختام الدورة القرآنية] وتكريم الطلاب المتميزين.";
      } else if (newType == 'honor') {
        _titleController.text = "دعوة حفل تكريم";
        _subtitleTagController.text = "ختم القرآن الكريم كاملاً";
      } else if (newType == 'congrats') {
        _titleController.text = "تهنئة ومباركة";
        _subtitleTagController.text = "أطيب التهاني والتبريكات";
      }
    });
  }

  void _applyHonorPreset({required bool isKhatmah}) {
    setState(() {
      _footerRightTextController.text = "بحضوركم تكتمل فرحتنا 🤍";
      if (isKhatmah) {
        _titleController.text = "دعوة تكريم حافظ لكتاب الله";
        _subtitleTagController.text = "ختم القرآن الكريم كاملاً 👑";
        _bodyController.text =
            "بكل فخر واعتزاز تتشرف إدارة معهد الشيخ سعيد العبدالله بدعوتكم لحضور حفل تكريم الطالب المكرَّم بمناسبة [ختمه للقرآن الكريم كاملاً غيباً]، نسأل الله أن يجعله شفيعاً له ولوالديه.";
      } else {
        _titleController.text = "دعوة تكريم مجاز بالسند المتصل";
        _subtitleTagController.text = "إتمام الإجازة في القرآن الكريم 📜";
        _bodyController.text =
            "بكل فخر واعتزاز تتشرف إدارة معهد الشيخ سعيد العبدالله بدعوتكم لحضور مجلس التكريم ومنح [الإجازة القرآنية بالسند المتصل إلى رسول الله ﷺ]، سائلين الله له دوام التوفيق والقبول.";
      }
      if (_eventDetail1Controller.text.trim().isEmpty) {
        _eventDetail1Controller.text = "بعد صلاة العصر مباشرة";
      }
      if (_eventDetail2Controller.text.trim().isEmpty) {
        _eventDetail2Controller.text = "مسجد الشيخ سعيد العبدالله";
      }
    });
  }

  void _applyCongratsPreset(String kind) {
    setState(() {
      if (kind == 'ramadan') {
        _titleController.text = "تهنئة بحلول شهر رمضان المبارك";
        _subtitleTagController.text = "شهر القرآن والرحمة والغفران 🌙";
        _footerRightTextController.text = "مبارك عليكم الشهر الفضيل 🌙";
        _bodyController.text =
            "تتقدم إدارة معهد الشيخ سعيد العبدالله بأسمى آيات التهاني والتبريكات بمناسبة [حلول شهر رمضان المبارك]، سائلين المولى عز وجل أن يعيننا وإياكم على صيامه وقيامه وتلاوة كتابه.";
      } else if (kind == 'eid') {
        _titleController.text = "تهنئة بمناسبة العيد السعيد";
        _subtitleTagController.text = "تقبّل الله طاعاتكم ✨";
        _footerRightTextController.text = "كل عام وأنتم إلى الله أقرب 🤍";
        _bodyController.text =
            "تتقدم إدارة معهد الشيخ سعيد العبدالله بأصدق التهاني وأطيب الأماني بمناسبة [حلول العيد المبارك]، أعاده الله علينا وعليكم بالخير واليُمن والبركات.";
      } else {
        _titleController.text = "تهنئة بالتميز والتفوق";
        _subtitleTagController.text = "فخر المعهد وطلابه 🌟";
        _footerRightTextController.text = "دمتم للقرآن أهلاً ورفعة 👑";
        _bodyController.text =
            "تُبارك إدارة معهد الشيخ سعيد العبدالله هذا [التميز والإنجاز المبارك]، راجين من الله تعالى دوام التوفيق والسداد والثبات على طريق العلم والقرآن.";
      }
    });
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return "$y/$m/$d";
  }

  void _highlightSelectedText() {
    final text = _bodyController.text;
    final selection = _bodyController.selection;

    if (!selection.isValid || selection.isCollapsed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            "ظلّل كلمة أو عبارة داخل النص أولاً ثم اضغط على زر التمييز",
            style: TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
      return;
    }

    final selected = text.substring(selection.start, selection.end);
    final String replacement =
        (selected.startsWith('[') && selected.endsWith(']') && selected.length > 2)
            ? selected.substring(1, selected.length - 1)
            : "[$selected]";

    final newText = text.replaceRange(selection.start, selection.end, replacement);
    setState(() {
      _bodyController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(
          offset: selection.start + replacement.length,
        ),
      );
    });
  }

  Future<void> _pickDate({
    required DateTime initial,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryNavy,
              onPrimary: Colors.white,
              secondary: accentGold,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => onSelected(picked));
    }
  }

  Future<bool> _saveDecisionToFirestore({bool closeAfterSave = true}) async {
    if (_bodyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            "يرجى كتابة نص البطاقة أولاً",
            style: TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
      return false;
    }

    setState(() => _isSaving = true);
    try {
      final payload = <String, dynamic>{
        'templateType': _templateType,
        'designVariant': _designVariant,
        'themeColor': _themeColorValue,
        'footerRightText': _footerRightTextController.text.trim(),
        'title': _titleController.text.trim().isEmpty
            ? "قرار إداري"
            : _titleController.text.trim(),
        'decisionNumber': _decisionNumberController.text.trim(),
        'subtitleTag': _subtitleTagController.text.trim(),
        'honoreeName': _honoreeNameController.text.trim(),
        'eventDetail1': _eventDetail1Controller.text.trim(),
        'eventDetail2': _eventDetail2Controller.text.trim(),
        'hadithText': _hadithController.text.trim(),
        'ageGroupText': _ageGroupController.text.trim(),
        'featuresListText': _featuresController.text.trim(),
        'contactPhone': _contactPhoneController.text.trim(),
        'contactSocial': _contactSocialController.text.trim(),
        'contactAddress': _contactAddressController.text.trim(),
        'bottomBannerText': _bottomBannerController.text.trim(),
        'showHadithBox': _showHadithBox,
        'showScheduleBox': _showScheduleBox,
        'showFeaturesBox': _showFeaturesBox,
        'showContactFooter': _showContactFooter,
        'showBottomBanner': _showBottomBanner,
        'showSignatureRow': _showSignatureRow,
        'hijriDate': _hijriDateController.text.trim(),
        'body': _bodyController.text.trim(),
        'managerName': _managerNameController.text.trim(),
        'issueDate': Timestamp.fromDate(_issueDate),
        'isDateRange': _isDateRange,
        'isLandscape': _isLandscape,
        'fromDate': _isDateRange ? Timestamp.fromDate(_fromDate) : null,
        'toDate': _isDateRange ? Timestamp.fromDate(_toDate) : null,
        'bodyColor': _bodyColorValue,
        'highlightColor': _highlightColorValue,
        'bodyFontSize': _bodyFontSize,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (_isEditing) {
        await FirebaseFirestore.instance
            .collection('admin_decisions')
            .doc(widget.existingDoc!.id)
            .update(payload);
      } else {
        payload['createdAt'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance
            .collection('admin_decisions')
            .add(payload);
      }

      if (!mounted) return true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            _isEditing
                ? "تم تحديث البطاقة وحفظها في السجل ✅"
                : "تم حفظ البطاقة في السجل بنجاح ✅",
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );

      if (closeAfterSave && mounted) {
        Navigator.pop(context);
      }
      return true;
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            "حدث خطأ أثناء الحفظ: $e",
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
      return false;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildCurrentPosterWidget() {
    String placeholderBody =
        "سيظهر نص القرار الإداري وشرحه الكامل هنا بشكل منسق، ويمكنك [تمييز الكلمات المهمة] بلون مختلف...";
    if (_templateType == 'course_start') {
      placeholderBody =
          "تُعلن إدارة معهد الشيخ سعيد العبدالله عن [بدء التسجيل في الدورة القرآنية] وفق المواعيد الموضحة أدناه...";
    } else if (_templateType == 'course_end') {
      placeholderBody =
          "تتشرف إدارة معهد الشيخ سعيد العبدالله بدعوتكم لحضور حفل [ختام الدورة القرآنية] وتكريم الطلاب...";
    } else if (_templateType == 'honor') {
      placeholderBody =
          "تتشرف إدارة المعهد بدعوتكم لحضور حفل تكريم الطالب المكرَّم بمناسبة [إتمامه لحفظ كتاب الله تعالى]...";
    } else if (_templateType == 'congrats') {
      placeholderBody =
          "تتقدم إدارة معهد الشيخ سعيد العبدالله بأصدق التهاني والتبريكات بمناسبة [هذه المناسبة المباركة]...";
    }

    return _buildPosterByTemplateType(
      templateType: _templateType,
      designVariant: _designVariant,
      themeColor: Color(_themeColorValue),
      footerRightText: _footerRightTextController.text.trim(),
      title: _titleController.text.trim().isEmpty
          ? "قرار إداري"
          : _titleController.text.trim(),
      decisionNumber: _decisionNumberController.text.trim(),
      subtitleTag: _subtitleTagController.text.trim(),
      honoreeName: _honoreeNameController.text.trim(),
      eventDetail1: _eventDetail1Controller.text.trim(),
      eventDetail2: _eventDetail2Controller.text.trim(),
      hadithText: _hadithController.text.trim(),
      ageGroupText: _ageGroupController.text.trim(),
      featuresListText: _featuresController.text.trim(),
      contactPhone: _contactPhoneController.text.trim(),
      contactSocial: _contactSocialController.text.trim(),
      contactAddress: _contactAddressController.text.trim(),
      bottomBannerText: _bottomBannerController.text.trim(),
      showHadithBox: _showHadithBox,
      showScheduleBox: _showScheduleBox,
      showFeaturesBox: _showFeaturesBox,
      showContactFooter: _showContactFooter,
      showBottomBanner: _showBottomBanner,
      showSignatureRow: _showSignatureRow,
      hijriDate: _hijriDateController.text.trim(),
      body: _bodyController.text.trim().isEmpty
          ? placeholderBody
          : _bodyController.text.trim(),
      isPlaceholderBody: _bodyController.text.trim().isEmpty,
      managerName: _managerNameController.text.trim().isEmpty
          ? "إدارة المعهد"
          : _managerNameController.text.trim(),
      issueDate: _issueDate,
      isDateRange: _isDateRange,
      fromDate: _fromDate,
      toDate: _toDate,
      bodyColor: Color(_bodyColorValue),
      highlightColor: Color(_highlightColorValue),
      bodyFontSize: _bodyFontSize,
      isLandscape: _isLandscape,
    );
  }

  Future<Uint8List?> _capturePosterBytesHD() async {
    return await _renderTrue4KPosterBytes(
      context,
      _buildCurrentPosterWidget(),
      isLandscape: _isLandscape,
    );
  }

  Future<void> _saveAndSharePoster() async {
    if (_bodyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            "يرجى كتابة نص البطاقة أولاً",
            style: TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
      return;
    }

    setState(() => _isExporting = true);
    try {
      await _saveDecisionToFirestore(closeAfterSave: false);

      final bytes = await _capturePosterBytesHD();
      if (bytes == null) return;

      final dir = await getTemporaryDirectory();
      final orientationTag = _isLandscape ? "عرضي" : "طولي";
      final fileName =
          "بطاقة_معهد_${orientationTag}_${DateTime.now().millisecondsSinceEpoch}.png";
      final file = File("${dir.path}/$fileName");
      await file.writeAsBytes(bytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: "${_titleController.text.trim()} - معهد الشيخ سعيد العبدالله",
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            "تعذر مشاركة الصورة: $e",
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showFullPreviewDialog() async {
    final bytes = await _capturePosterBytesHD();
    if (bytes == null || !mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: accentGold, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "معاينة البطاقة (${_isLandscape ? 'عرضي' : 'طولي'} - دقة عالية)",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: primaryNavy,
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: Icon(Icons.close_rounded, color: primaryNavy),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: InteractiveViewer(
                      minScale: 0.8,
                      maxScale: 4.0,
                      child: Image.memory(
                        bytes,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff10b981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _saveAndSharePoster();
                    },
                    icon: const Icon(Icons.share_rounded),
                    label: Text(
                      "حفظ ومشاركة (${_isLandscape ? 'عرضي' : 'طولي'} HD)",
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateSwitcher(bool isDark) {
    final items = [
      {'id': 'decision', 'label': 'قرار', 'icon': Icons.gavel_rounded},
      {'id': 'course_start', 'label': 'بدء دورة', 'icon': Icons.campaign_rounded},
      {'id': 'course_end', 'label': 'ختام دورة', 'icon': Icons.celebration_rounded},
      {'id': 'honor', 'label': 'تكريم', 'icon': Icons.workspace_premium_rounded},
      {'id': 'congrats', 'label': 'تهنئة', 'icon': Icons.auto_awesome_rounded},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : const Color(0xfff8fafc),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accentGold.withOpacity(0.4)),
        ),
        child: Row(
          children: items.map((item) {
            final bool active = _templateType == item['id'];
            return GestureDetector(
              onTap: () => _switchTemplateType(item['id'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(left: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: active
                      ? (isDark ? accentGold : primaryNavy)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      size: 14,
                      color: active
                          ? (isDark ? Colors.black : Colors.white)
                          : (isDark ? Colors.white60 : primaryNavy),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item['label'] as String,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: active
                            ? (isDark ? Colors.black : Colors.white)
                            : (isDark ? Colors.white60 : primaryNavy),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDesignVariantAndColorBar(bool isDark) {
    final bool showVariants =
        _templateType == 'honor' || _templateType == 'congrats';
    final variants = ["تصميم 1 (ملكي)", "تصميم 2 (تاج)", "تصميم 3 (محراب)"];

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.04)
            : const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentGold.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showVariants) ...[
            Text(
              "اختر شكل القالب:",
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: isDark ? accentGold : primaryNavy,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(variants.length, (idx) {
                final bool selected = _designVariant == idx;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _designVariant = idx),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      margin: EdgeInsets.only(left: idx < 2 ? 6 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: selected
                            ? Color(_themeColorValue)
                            : (isDark
                                ? Colors.white.withOpacity(0.06)
                                : Colors.white),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? accentGold
                              : Colors.grey.withOpacity(0.35),
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        variants[idx],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: selected
                              ? Colors.white
                              : (isDark ? Colors.white70 : primaryNavy),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Text(
                "لون التصميم العام:",
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : primaryNavy,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _cardThemeColors.map((c) {
                      final int val = c['value'] as int;
                      final bool selected = _themeColorValue == val;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _themeColorValue = val;
                          _bodyColorValue = val;
                        }),
                        child: Container(
                          margin: const EdgeInsets.only(left: 8),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: Color(val),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected ? accentGold : Colors.white,
                              width: selected ? 2.8 : 1.5,
                            ),
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color: Color(val).withOpacity(0.45),
                                      blurRadius: 6,
                                    )
                                  ]
                                : null,
                          ),
                          child: selected
                              ? const Icon(Icons.check,
                                  size: 14, color: Colors.white)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// شريط أزرار إظهار / إخفاء العناصر في قوالب الدورة (تطفئة وتشغيل)
  Widget _buildVisibilityTogglesPanel(bool isDark) {
    Widget chipToggle(String label, bool value, ValueChanged<bool> onChanged) {
      return FilterChip(
        selected: value,
        onSelected: onChanged,
        showCheckmark: true,
        checkmarkColor: Colors.white,
        selectedColor: Color(_themeColorValue),
        backgroundColor:
            isDark ? Colors.white.withOpacity(0.06) : Colors.grey.shade200,
        label: Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: value
                ? Colors.white
                : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.04)
            : const Color(0xfffaf6ec),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentGold.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune_rounded,
                  size: 16, color: isDark ? accentGold : primaryNavy),
              const SizedBox(width: 6),
              Text(
                "إظهار / إخفاء عناصر التصميم (اضغط لإخفاء أي قسم):",
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: isDark ? accentGold : primaryNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (_templateType == 'course_start') ...[
                chipToggle("الحديث الشريف", _showHadithBox,
                    (v) => setState(() => _showHadithBox = v)),
                chipToggle("بطاقة الدوام والتوقيت", _showScheduleBox,
                    (v) => setState(() => _showScheduleBox = v)),
                chipToggle("ميزات الدورة", _showFeaturesBox,
                    (v) => setState(() => _showFeaturesBox = v)),
                chipToggle("شريط التواصل السفلي", _showContactFooter,
                    (v) => setState(() => _showContactFooter = v)),
                chipToggle("الختم والتوقيع", _showSignatureRow,
                    (v) => setState(() => _showSignatureRow = v)),
              ] else if (_templateType == 'course_end') ...[
                chipToggle("بطاقة موعد الحفل", _showScheduleBox,
                    (v) => setState(() => _showScheduleBox = v)),
                chipToggle("شريط الملاحظة السفلي", _showBottomBanner,
                    (v) => setState(() => _showBottomBanner = v)),
                chipToggle("الختم والتوقيع", _showSignatureRow,
                    (v) => setState(() => _showSignatureRow = v)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrientationSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accentGold.withOpacity(0.35),
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              "مقاس الصورة:",
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white70 : primaryNavy,
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isLandscape = false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: !_isLandscape
                      ? (isDark ? accentGold : primaryNavy)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.stay_current_portrait_rounded,
                      size: 16,
                      color: !_isLandscape
                          ? (isDark ? Colors.black : Colors.white)
                          : (isDark ? Colors.white60 : primaryNavy),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "طولي (عمودي)",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: !_isLandscape
                            ? (isDark ? Colors.black : Colors.white)
                            : (isDark ? Colors.white60 : primaryNavy),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isLandscape = true),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _isLandscape
                      ? (isDark ? accentGold : primaryNavy)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.stay_current_landscape_rounded,
                      size: 16,
                      color: _isLandscape
                          ? (isDark ? Colors.black : Colors.white)
                          : (isDark ? Colors.white60 : primaryNavy),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "عرضي (أفقي)",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _isLandscape
                            ? (isDark ? Colors.black : Colors.white)
                            : (isDark ? Colors.white60 : primaryNavy),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    String appBarTitle = _isEditing ? "تعديل البطاقة ✏️" : "إنشاء قرار إداري 📜";
    if (!_isEditing) {
      if (_templateType == 'course_start') appBarTitle = "إعلان بدء دورة 📢";
      if (_templateType == 'course_end') appBarTitle = "إعلان ختام دورة 🎓";
      if (_templateType == 'honor') appBarTitle = "دعوة حفل تكريم 👑";
      if (_templateType == 'congrats') appBarTitle = "بطاقة تهنئة ومباركة 🌙";
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor:
            isDark ? const Color(0xff0b1120) : const Color(0xfff1f5f9),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          centerTitle: true,
          iconTheme: IconThemeData(color: isDark ? Colors.white : primaryNavy),
          title: Text(
            appBarTitle,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: isDark ? Colors.white : primaryNavy,
            ),
          ),
          actions: [
            IconButton(
              tooltip: "معاينة HD",
              onPressed: _showFullPreviewDialog,
              icon: Icon(
                Icons.visibility_rounded,
                color: isDark ? accentGold : primaryNavy,
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ================= بطاقة الإدخال =================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xff1e293b) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: accentGold.withOpacity(0.35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "اختر نوع القالب والمقاس",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: isDark ? accentGold : primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildTemplateSwitcher(isDark),

                    if (_templateType != 'decision') ...[
                      const SizedBox(height: 10),
                      _buildDesignVariantAndColorBar(isDark),
                    ],

                    if (_templateType == 'course_start' ||
                        _templateType == 'course_end') ...[
                      const SizedBox(height: 10),
                      _buildVisibilityTogglesPanel(isDark),
                    ],

                    const SizedBox(height: 10),
                    _buildOrientationSelector(isDark),
                    const SizedBox(height: 12),

                    // قوالب سريعة للتكريم والتهنئة
                    if (_templateType == 'honor') ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xff7f1d1d),
                                side:
                                    const BorderSide(color: Color(0xff7f1d1d)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () =>
                                  _applyHonorPreset(isKhatmah: true),
                              icon: const Icon(Icons.auto_awesome_rounded,
                                  size: 16),
                              label: const Text(
                                "نموذج ختم قرآن 👑",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryNavy,
                                side: BorderSide(color: primaryNavy),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () =>
                                  _applyHonorPreset(isKhatmah: false),
                              icon: const Icon(Icons.workspace_premium_rounded,
                                  size: 16),
                              label: const Text(
                                "نموذج إجازة قرآنية 📜",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ] else if (_templateType == 'congrats') ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xff0f766e),
                                side:
                                    const BorderSide(color: Color(0xff0f766e)),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => _applyCongratsPreset('ramadan'),
                              child: const Text(
                                "رمضان 🌙",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xff065f46),
                                side:
                                    const BorderSide(color: Color(0xff065f46)),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => _applyCongratsPreset('eid'),
                              child: const Text(
                                "عيد مبارك ✨",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xff854d0e),
                                side:
                                    const BorderSide(color: Color(0xff854d0e)),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => _applyCongratsPreset('success'),
                              child: const Text(
                                "تفوق 🌟",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],

                    // الحقول الرئيسية حسب النوع
                    if (_templateType == 'decision') ...[
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildTextField(
                              controller: _titleController,
                              label: "عنوان القرار",
                              hint: "مثال: قرار إداري / بلاغ عطلة",
                              icon: Icons.title_rounded,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 1,
                            child: _buildTextField(
                              controller: _decisionNumberController,
                              label: "رقم القرار (اختياري)",
                              hint: "مثال: 14",
                              icon: Icons.tag_rounded,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                    ] else if (_templateType == 'course_start') ...[
                      _buildTextField(
                        controller: _titleController,
                        label: "العنوان الكبير للدورة",
                        hint: "مثال: دورة القرآن الكريم الصيفية",
                        icon: Icons.campaign_rounded,
                        isDark: isDark,
                      ),
                      if (_showHadithBox) ...[
                        const SizedBox(height: 10),
                        _buildTextField(
                          controller: _hadithController,
                          label: "الحديث الشريف / الشعار العلوي",
                          hint: "خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ",
                          icon: Icons.menu_book_rounded,
                          isDark: isDark,
                        ),
                      ],
                      if (_showScheduleBox) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _subtitleTagController,
                                label: "عنوان البطاقة",
                                hint: "مثال: الدورة القرآنية",
                                icon: Icons.bookmark_rounded,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildTextField(
                                controller: _ageGroupController,
                                label: "الفئة المستهدفة",
                                hint: "مثال: لكافة المراحل العمرية",
                                icon: Icons.groups_rounded,
                                isDark: isDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _eventDetail1Controller,
                                label: "أيام الدوام",
                                hint: "السبت - الإثنين - الأربعاء",
                                icon: Icons.date_range_rounded,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildTextField(
                                controller: _eventDetail2Controller,
                                label: "التوقيت",
                                hint: "من صلاة العصر للمغرب",
                                icon: Icons.access_time_filled_rounded,
                                isDark: isDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_showFeaturesBox) ...[
                        const SizedBox(height: 10),
                        _buildTextField(
                          controller: _featuresController,
                          label: "ميزات الدورة (افصل بينها بعلامة | )",
                          hint:
                              "متابعة مستمرة | نظام مكثف | دروس دينية | رحلات وأنشطة | مكافآت وهدايا",
                          icon: Icons.stars_rounded,
                          isDark: isDark,
                        ),
                      ],
                      if (_showContactFooter) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _contactPhoneController,
                                label: "رقم الهاتف (اختياري)",
                                hint: "مثال: 09XXXXXXXX",
                                icon: Icons.phone_rounded,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildTextField(
                                controller: _contactSocialController,
                                label: "صفحة المعهد",
                                hint: "معهد الشيخ سعيد العبدالله",
                                icon: Icons.facebook_rounded,
                                isDark: isDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildTextField(
                          controller: _contactAddressController,
                          label: "العنوان",
                          hint: "مثال: حماة - حي البرناوي - مسجد الشيخ سعيد العبدالله",
                          icon: Icons.location_on_rounded,
                          isDark: isDark,
                        ),
                      ],
                    ] else if (_templateType == 'course_end') ...[
                      _buildTextField(
                        controller: _titleController,
                        label: "عنوان الحفل / الختام",
                        hint: "مثال: ختام الدورة الصيفية",
                        icon: Icons.celebration_rounded,
                        isDark: isDark,
                      ),
                      if (_showScheduleBox) ...[
                        const SizedBox(height: 10),
                        _buildTextField(
                          controller: _subtitleTagController,
                          label: "عنوان بطاقة الموعد",
                          hint: "مثال: موعد الحفل الختامي",
                          icon: Icons.bookmark_rounded,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _eventDetail1Controller,
                                label: "اليوم والتاريخ",
                                hint: "مثال: الجمعة 2026/09/04 م",
                                icon: Icons.event_available_rounded,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildTextField(
                                controller: _eventDetail2Controller,
                                label: "وقت الحفل",
                                hint: "مثال: من صلاة المغرب وحتى العشاء",
                                icon: Icons.access_time_filled_rounded,
                                isDark: isDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_showBottomBanner) ...[
                        const SizedBox(height: 10),
                        _buildTextField(
                          controller: _bottomBannerController,
                          label: "شريط التنويه السفلي",
                          hint: "مثال: يوجد مكان مخصص للنساء",
                          icon: Icons.info_outline_rounded,
                          isDark: isDark,
                        ),
                      ],
                    ] else if (_templateType == 'honor') ...[
                      _buildTextField(
                        controller: _titleController,
                        label: "عنوان الدعوة",
                        hint: "مثال: دعوة لحضور حفل تكريم",
                        icon: Icons.celebration_rounded,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _honoreeNameController,
                              label: "اسم الطالب المكرَّم",
                              hint: "اكتب الاسم الثلاثي للمكرَّم",
                              icon: Icons.person_pin_rounded,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              controller: _subtitleTagController,
                              label: "مناسبة التكريم",
                              hint: "ختم القرآن / إجازة برواية حفص",
                              icon: Icons.workspace_premium_rounded,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _eventDetail1Controller,
                              label: "موعد ووقت الحفل",
                              hint: "مثال: يوم الجمعة بعد صلاة العصر",
                              icon: Icons.schedule_rounded,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              controller: _eventDetail2Controller,
                              label: "مكان إقامة الحفل",
                              hint: "مثال: مسجد الشيخ سعيد العبدالله",
                              icon: Icons.mosque_rounded,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                    ] else if (_templateType == 'congrats') ...[
                      _buildTextField(
                        controller: _titleController,
                        label: "عنوان التهنئة",
                        hint: "مثال: تهنئة بحلول شهر رمضان المبارك",
                        icon: Icons.auto_awesome_rounded,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _subtitleTagController,
                              label: "الشارة العلوية / المناسبة",
                              hint: "مثال: تقبّل الله طاعاتكم",
                              icon: Icons.stars_rounded,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              controller: _honoreeNameController,
                              label: "المُهنَّأ (اختياري)",
                              hint: "مثال: لطلابنا الكرام / اسم شخص",
                              icon: Icons.person_outline_rounded,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDateTile(
                            label:
                                "التاريخ الميلادي (${_arabicDayName(_issueDate)})",
                            value: _formatDate(_issueDate),
                            isDark: isDark,
                            onTap: () => _pickDate(
                              initial: _issueDate,
                              onSelected: (d) {
                                _issueDate = d;
                                _hijriDateController.text =
                                    _toApproximateHijriString(d);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildTextField(
                            controller: _hijriDateController,
                            label: "التاريخ الهجري",
                            hint: "مثال: 15 جمادى الآخرة 1448 هـ",
                            icon: Icons.nights_stay_rounded,
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),

                    if (_templateType == 'decision' ||
                        _templateType == 'course_start') ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withOpacity(0.04)
                              : const Color(0xfff8fafc),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: accentGold.withOpacity(0.3),
                          ),
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          activeColor: accentGold,
                          title: Text(
                            _templateType == 'course_start'
                                ? "تحديد تاريخ بدء وانتهاء الدورة (من - إلى)"
                                : "تحديد مدة (من تاريخ - إلى تاريخ)",
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                              color: isDark ? Colors.white : primaryNavy,
                            ),
                          ),
                          value: _isDateRange,
                          onChanged: (val) =>
                              setState(() => _isDateRange = val),
                        ),
                      ),
                      if (_isDateRange) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateTile(
                                label: "من تاريخ",
                                value: _formatDate(_fromDate),
                                isDark: isDark,
                                onTap: () => _pickDate(
                                  initial: _fromDate,
                                  onSelected: (d) {
                                    _fromDate = d;
                                    if (_toDate.isBefore(_fromDate)) {
                                      _toDate = _fromDate;
                                    }
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildDateTile(
                                label: "إلى تاريخ",
                                value: _formatDate(_toDate),
                                isDark: isDark,
                                onTap: () => _pickDate(
                                  initial: _toDate,
                                  onSelected: (d) => _toDate = d,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],

                    const SizedBox(height: 12),

                    // ===== شريط أدوات تلوين النص والكلمات المحددة =====
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.04)
                            : const Color(0xfffaf6ec),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accentGold.withOpacity(0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "لون النص:",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white70 : primaryNavy,
                                ),
                              ),
                              const SizedBox(width: 6),
                              ..._textColors.map((c) {
                                final int val = c['value'] as int;
                                final bool selected = _bodyColorValue == val;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _bodyColorValue = val),
                                  child: Container(
                                    margin: const EdgeInsets.only(left: 6),
                                    width: 23,
                                    height: 23,
                                    decoration: BoxDecoration(
                                      color: Color(val),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? accentGold
                                            : Colors.white,
                                        width: selected ? 2.6 : 1.5,
                                      ),
                                    ),
                                    child: selected
                                        ? const Icon(Icons.check,
                                            size: 13, color: Colors.white)
                                        : null,
                                  ),
                                );
                              }),
                              const Spacer(),
                              InkWell(
                                onTap: () => setState(() {
                                  if (_bodyFontSize > 12.0) _bodyFontSize -= 0.5;
                                }),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: accentGold.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(Icons.text_decrease_rounded,
                                      size: 16,
                                      color: isDark ? accentGold : primaryNavy),
                                ),
                              ),
                              const SizedBox(width: 5),
                              InkWell(
                                onTap: () => setState(() {
                                  if (_bodyFontSize < 20.0) _bodyFontSize += 0.5;
                                }),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: accentGold.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(Icons.text_increase_rounded,
                                      size: 16,
                                      color: isDark ? accentGold : primaryNavy),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                "التمييز:",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white70 : primaryNavy,
                                ),
                              ),
                              const SizedBox(width: 6),
                              ..._highlightColors.map((c) {
                                final int val = c['value'] as int;
                                final bool selected =
                                    _highlightColorValue == val;
                                return GestureDetector(
                                  onTap: () => setState(
                                      () => _highlightColorValue = val),
                                  child: Container(
                                    margin: const EdgeInsets.only(left: 6),
                                    width: 21,
                                    height: 21,
                                    decoration: BoxDecoration(
                                      color: Color(val),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? accentGold
                                            : Colors.white,
                                        width: selected ? 2.6 : 1.5,
                                      ),
                                    ),
                                    child: selected
                                        ? const Icon(Icons.check,
                                            size: 12, color: Colors.white)
                                        : null,
                                  ),
                                );
                              }),
                              const Spacer(),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Color(_highlightColorValue),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: _highlightSelectedText,
                                icon: const Icon(Icons.format_color_text_rounded,
                                    size: 14),
                                label: const Text(
                                  "تمييز المحدد",
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _bodyController,
                      label: "نص البطاقة (ظلّل أي كلمة لتمييزها بلون)",
                      hint:
                          "اكتب النص هنا... يمكنك وضع الكلمة المميزة بين [قوسين]",
                      icon: Icons.description_rounded,
                      isDark: isDark,
                      maxLines: 4,
                    ),

                    if (_showSignatureRow ||
                        (_templateType != 'course_start' &&
                            _templateType != 'course_end')) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _footerRightTextController,
                              label: "العبارة الختامية (يمين)",
                              hint: "مثال: بحضوركم تكتمل فرحتنا 🤍",
                              icon: Icons.short_text_rounded,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              controller: _managerNameController,
                              label: "اسم مدير المعهد",
                              hint: "اكتب اسم المدير للتوقيع",
                              icon: Icons.verified_user_rounded,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ================= عنوان قسم المعاينة =================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "معاينة البطاقة (${_isLandscape ? 'عرضي' : 'طولي'} - دقة عالية)",
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: isDark ? Colors.white : primaryNavy,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _showFullPreviewDialog,
                    icon: Icon(Icons.fullscreen_rounded,
                        color: isDark ? accentGold : primaryNavy, size: 19),
                    label: Text(
                      "معاينة كاملة",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: isDark ? accentGold : primaryNavy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // ================= البوستر =================
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: _isLandscape ? 640 : 460,
                  ),
                  child: RepaintBoundary(
                    key: _posterKey,
                    child: _buildCurrentPosterWidget(),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ================= أزرار الحفظ والمعاينة والمشاركة =================
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? accentGold : primaryNavy,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _isSaving
                      ? null
                      : () => _saveDecisionToFirestore(closeAfterSave: true),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _isEditing
                        ? "حفظ التعديلات في السجل"
                        : "حفظ البطاقة في السجل",
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? accentGold : primaryNavy,
                        side: BorderSide(
                          color: isDark ? accentGold : primaryNavy,
                          width: 1.4,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _showFullPreviewDialog,
                      icon: const Icon(Icons.preview_rounded),
                      label: const Text(
                        "معاينة",
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff10b981),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isExporting ? null : _saveAndSharePoster,
                      icon: _isExporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.share_rounded),
                      label: Text(
                        _isExporting
                            ? "جاري التجهيز..."
                            : "مشاركة (${_isLandscape ? 'عرضي' : 'طولي'} HD)",
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool isDark,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: (_) => setState(() {}),
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 13,
        color: isDark ? Colors.white : primaryNavy,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: maxLines > 1,
        labelStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12,
          color: isDark ? accentGold : primaryNavy,
        ),
        hintStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 11.5,
          color: isDark ? Colors.white38 : Colors.black38,
        ),
        prefixIcon: maxLines == 1
            ? Icon(icon, size: 19, color: isDark ? accentGold : primaryNavy)
            : null,
        filled: true,
        fillColor: isDark
            ? Colors.white.withOpacity(0.05)
            : const Color(0xfff8fafc),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentGold.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.12)
                : Colors.grey.shade300,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentGold, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDateTile({
    required String label,
    required String value,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : const Color(0xfff8fafc),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.12)
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.event_rounded,
                size: 18, color: isDark ? accentGold : primaryNavy),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : primaryNavy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// نافذة معاينة ومشاركة بطاقة محفوظة
// ============================================================================
class _SavedDecisionPreviewDialog extends StatefulWidget {
  final Map<String, dynamic> data;

  const _SavedDecisionPreviewDialog({required this.data});

  @override
  State<_SavedDecisionPreviewDialog> createState() =>
      _SavedDecisionPreviewDialogState();
}

class _SavedDecisionPreviewDialogState
    extends State<_SavedDecisionPreviewDialog> {
  final GlobalKey _savedPosterKey = GlobalKey();
  bool _isSharing = false;
  late bool _isLandscape;

  @override
  void initState() {
    super.initState();
    _isLandscape = widget.data['isLandscape'] == true;
  }

  Widget _buildSavedPosterWidget() {
    final data = widget.data;
    String templateType = (data['templateType'] ?? 'decision').toString();
    if (templateType == 'course') templateType = 'course_start';

    final int designVariant =
        data['designVariant'] is int ? (data['designVariant'] as int) : 0;
    final Color themeColor = data['themeColor'] is int
        ? Color(data['themeColor'])
        : _defaultThemeColorForType(templateType);
    final String footerRightText = (data['footerRightText'] ?? '').toString();

    final DateTime issueDate = data['issueDate'] is Timestamp
        ? (data['issueDate'] as Timestamp).toDate()
        : DateTime.now();
    final DateTime fromDate = data['fromDate'] is Timestamp
        ? (data['fromDate'] as Timestamp).toDate()
        : DateTime.now();
    final DateTime toDate = data['toDate'] is Timestamp
        ? (data['toDate'] as Timestamp).toDate()
        : DateTime.now();

    final String hijri = (data['hijriDate'] ?? '').toString().trim().isNotEmpty
        ? data['hijriDate']
        : _toApproximateHijriString(issueDate);

    final Color bodyColor = data['bodyColor'] is int
        ? Color(data['bodyColor'])
        : const Color(0xff1b365d);
    final Color highlightColor = data['highlightColor'] is int
        ? Color(data['highlightColor'])
        : const Color(0xffb91c1c);
    final double fontSize = data['bodyFontSize'] is num
        ? (data['bodyFontSize'] as num).toDouble()
        : 15.0;

    return _buildPosterByTemplateType(
      templateType: templateType,
      designVariant: designVariant,
      themeColor: themeColor,
      footerRightText: footerRightText,
      title: data['title'] ?? 'قرار إداري',
      decisionNumber: (data['decisionNumber'] ?? '').toString(),
      subtitleTag: (data['subtitleTag'] ?? '').toString(),
      honoreeName: (data['honoreeName'] ?? '').toString(),
      eventDetail1: (data['eventDetail1'] ?? '').toString(),
      eventDetail2: (data['eventDetail2'] ?? '').toString(),
      hadithText: (data['hadithText'] ?? '').toString(),
      ageGroupText: (data['ageGroupText'] ?? '').toString(),
      featuresListText: (data['featuresListText'] ?? '').toString(),
      contactPhone: (data['contactPhone'] ?? '').toString(),
      contactSocial: (data['contactSocial'] ?? '').toString(),
      contactAddress: (data['contactAddress'] ?? '').toString(),
      bottomBannerText: (data['bottomBannerText'] ?? '').toString(),
      showHadithBox: data['showHadithBox'] ?? true,
      showScheduleBox: data['showScheduleBox'] ?? true,
      showFeaturesBox: data['showFeaturesBox'] ?? true,
      showContactFooter: data['showContactFooter'] ?? true,
      showBottomBanner: data['showBottomBanner'] ?? true,
      showSignatureRow: data['showSignatureRow'] ?? true,
      hijriDate: hijri,
      body: data['body'] ?? '',
      isPlaceholderBody: false,
      managerName: (data['managerName'] ?? '').toString().trim().isEmpty
          ? "إدارة المعهد"
          : data['managerName'],
      issueDate: issueDate,
      isDateRange: data['isDateRange'] == true,
      fromDate: fromDate,
      toDate: toDate,
      bodyColor: bodyColor,
      highlightColor: highlightColor,
      bodyFontSize: fontSize,
      isLandscape: _isLandscape,
    );
  }

  Future<void> _shareSavedPoster() async {
    setState(() => _isSharing = true);
    try {
      final bytes = await _renderTrue4KPosterBytes(
        context,
        _buildSavedPosterWidget(),
        isLandscape: _isLandscape,
      );
      if (bytes == null) return;

      final dir = await getTemporaryDirectory();
      final orientationTag = _isLandscape ? "عرضي" : "طولي";
      final fileName =
          "بطاقة_معهد_${orientationTag}_${DateTime.now().millisecondsSinceEpoch}.png";
      final file = File("${dir.path}/$fileName");
      await file.writeAsBytes(bytes);

      final String title = widget.data['title'] ?? 'قرار إداري';
      await Share.shareXFiles(
        [XFile(file.path)],
        text: "$title - معهد الشيخ سعيد العبدالله",
      );
    } catch (e) {
      debugPrint("خطأ في مشاركة البطاقة المحفوظة: $e");
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryNavy = Color(0xff1b365d);
    const Color warmGold = Color(0xffc59b27);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: warmGold,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "معاينة ومشاركة البطاقة",
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      color: primaryNavy,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: primaryNavy),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(4),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: const Color(0xfff1f5f9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: warmGold.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isLandscape = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: !_isLandscape
                                ? primaryNavy
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.stay_current_portrait_rounded,
                                size: 15,
                                color:
                                    !_isLandscape ? Colors.white : primaryNavy,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                "طولي",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: !_isLandscape
                                      ? Colors.white
                                      : primaryNavy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isLandscape = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color:
                                _isLandscape ? primaryNavy : Colors.transparent,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.stay_current_landscape_rounded,
                                size: 15,
                                color:
                                    _isLandscape ? Colors.white : primaryNavy,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                "عرضي",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      _isLandscape ? Colors.white : primaryNavy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: _isLandscape ? 640 : 460,
                    ),
                    child: RepaintBoundary(
                      key: _savedPosterKey,
                      child: _buildSavedPosterWidget(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff10b981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isSharing ? null : _shareSavedPoster,
                  icon: _isSharing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.share_rounded),
                  label: Text(
                    _isSharing
                        ? "جاري تجهيز الصورة..."
                        : "مشاركة (${_isLandscape ? 'عرضي' : 'طولي'} HD)",
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

List<InlineSpan> _buildStyledRichSpans({
  required String text,
  required bool isPlaceholder,
  required Color baseColor,
  required Color highlightColor,
  required double fontSize,
}) {
  final Color effectiveBase = isPlaceholder ? Colors.black38 : baseColor;
  final Color effectiveAccent =
      isPlaceholder ? const Color(0xffc59b27) : highlightColor;

  final RegExp regex = RegExp(r'\[([^\]]+)\]');
  final List<InlineSpan> spans = [];
  int lastIndex = 0;

  for (final Match match in regex.allMatches(text)) {
    if (match.start > lastIndex) {
      spans.add(
        TextSpan(
          text: text.substring(lastIndex, match.start),
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: fontSize,
            height: 1.85,
            fontWeight: FontWeight.w700,
            color: effectiveBase,
          ),
        ),
      );
    }
    spans.add(
      TextSpan(
        text: match.group(1),
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: fontSize + 0.5,
          height: 1.85,
          fontWeight: FontWeight.w900,
          color: effectiveAccent,
        ),
      ),
    );
    lastIndex = match.end;
  }

  if (lastIndex < text.length) {
    spans.add(
      TextSpan(
        text: text.substring(lastIndex),
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: fontSize,
          height: 1.85,
          fontWeight: FontWeight.w700,
          color: effectiveBase,
        ),
      ),
    );
  }

  return spans;
}

// ============================================================================
// القالب 1: القرار الإداري (محفوظ كما هو تماماً دون أي تغيير)
// ============================================================================
class OfficialDecisionPoster extends StatelessWidget {
  final String title;
  final String decisionNumber;
  final String hijriDate;
  final String body;
  final bool isPlaceholderBody;
  final String managerName;
  final DateTime issueDate;
  final bool isDateRange;
  final DateTime fromDate;
  final DateTime toDate;
  final String footerRightText;
  final Color bodyColor;
  final Color highlightColor;
  final double bodyFontSize;
  final bool isLandscape;

  const OfficialDecisionPoster({
    super.key,
    required this.title,
    required this.decisionNumber,
    required this.hijriDate,
    required this.body,
    required this.isPlaceholderBody,
    required this.managerName,
    required this.issueDate,
    required this.isDateRange,
    required this.fromDate,
    required this.toDate,
    this.footerRightText = "والله وليّ التوفيق",
    this.bodyColor = const Color(0xff1b365d),
    this.highlightColor = const Color(0xffb91c1c),
    this.bodyFontSize = 15.5,
    this.isLandscape = false,
  });

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return "$y/$m/$d";
  }

  @override
  Widget build(BuildContext context) {
    const Color royalBlueText = Color(0xff1b365d);
    const Color warmGold = Color(0xffc59b27);
    const Color softGold = Color(0xffe3c46b);
    const Color pearlWhite = Color(0xffffffff);
    const Color creamPaper = Color(0xfffdfaf3);

    return Container(
      decoration: BoxDecoration(
        color: pearlWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: warmGold, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: warmGold.withOpacity(0.16),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21.5),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [pearlWhite, creamPaper, pearlWhite],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _IslamicSoftGridPainter(
                    color: warmGold.withOpacity(0.065),
                  ),
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: Opacity(
                    opacity: 0.04,
                    child: Image.asset(
                      'assets/logo500.png',
                      width: 220,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      isAntiAlias: true,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: CustomPaint(
                      painter: _LightOrnateFramePainter(
                        goldColor: warmGold.withOpacity(0.6),
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 8,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [softGold, warmGold, softGold],
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      isLandscape ? 14 : 20,
                      20,
                      isLandscape ? 12 : 16,
                    ),
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 1.1,
                        colors: [
                          const Color(0xfffef9ec),
                          Colors.white.withOpacity(0.92),
                        ],
                      ),
                      border: Border(
                        bottom: BorderSide(
                          color: warmGold.withOpacity(0.4),
                          width: 1.4,
                        ),
                      ),
                    ),
                    child: isLandscape
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 68,
                                height: 68,
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xffffffff),
                                      Color(0xfffbf3dc),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: warmGold.withOpacity(0.75),
                                    width: 1.8,
                                  ),
                                ),
                                child: Image.asset(
                                  'assets/logo500.png',
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                  isAntiAlias: true,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "معهد الشيخ سعيد العبدالله",
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        color: royalBlueText,
                                        height: 1.25,
                                      ),
                                    ),
                                    Text(
                                      "لتحفيظ القرآن الكريم والعلوم الشرعية",
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: royalBlueText.withOpacity(0.72),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              Container(
                                width: 86,
                                height: 86,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xffffffff),
                                      Color(0xfffbf3dc),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  border: Border.all(
                                    color: warmGold.withOpacity(0.75),
                                    width: 1.8,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: warmGold.withOpacity(0.2),
                                      blurRadius: 14,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  'assets/logo500.png',
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                  isAntiAlias: true,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "معهد الشيخ سعيد العبدالله",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                  color: royalBlueText,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "لتحفيظ القرآن الكريم والعلوم الشرعية",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: royalBlueText.withOpacity(0.72),
                                ),
                              ),
                            ],
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xfffaf3e0).withOpacity(0.75),
                      border: Border(
                        bottom: BorderSide(
                          color: warmGold.withOpacity(0.32),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today_rounded,
                                      size: 13, color: warmGold),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      "اليوم: ${_arabicDayName(issueDate)}  |  ${_formatDate(issueDate)} م",
                                      style: const TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: royalBlueText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (hijriDate.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Padding(
                                  padding: const EdgeInsets.only(right: 19),
                                  child: Text(
                                    "الموافق: $hijriDate",
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xff8c6910),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (decisionNumber.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 11, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: warmGold, width: 1.2),
                            ),
                            child: Text(
                              "رقم: $decisionNumber",
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: royalBlueText,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      top: isLandscape ? 10 : 14,
                      bottom: 2,
                    ),
                    child: Text(
                      "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: royalBlueText.withOpacity(0.85),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1.5,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.transparent, warmGold],
                              ),
                            ),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xfffdf6e2),
                                Color(0xfff8ecc7),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: warmGold, width: 1.6),
                            boxShadow: [
                              BoxShadow(
                                color: warmGold.withOpacity(0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16.5,
                              fontWeight: FontWeight.w900,
                              color: royalBlueText,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1.5,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [warmGold, Colors.transparent],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isDateRange)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xfffef7e0),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: warmGold, width: 1.2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.date_range_rounded,
                                size: 16, color: Color(0xff9a7412)),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                "اعتباراً من: ${_formatDate(fromDate)}   وحتى: ${_formatDate(toDate)}",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: royalBlueText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                    child: Container(
                      constraints: BoxConstraints(
                        minHeight: isLandscape ? 115 : 185,
                      ),
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: isLandscape ? 16 : 24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.94),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: warmGold.withOpacity(0.48),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: warmGold.withOpacity(0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: _buildStyledRichSpans(
                            text: body,
                            isPlaceholder: isPlaceholderBody,
                            baseColor: bodyColor,
                            highlightColor: highlightColor,
                            fontSize: bodyFontSize,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      22,
                      2,
                      22,
                      isLandscape ? 14 : 20,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            footerRightText.isEmpty
                                ? "والله وليّ التوفيق"
                                : footerRightText,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: royalBlueText.withOpacity(0.85),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Transform.rotate(
                              angle: -0.12,
                              child: Opacity(
                                opacity: 0.9,
                                child: Image.asset(
                                  'assets/logo10000.png',
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                  isAntiAlias: true,
                                  color: const Color(0xff1e40af),
                                  colorBlendMode: BlendMode.srcIn,
                                  errorBuilder: (_, __, ___) =>
                                      const SizedBox.shrink(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: warmGold.withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    "مدير المعهد",
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: royalBlueText,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                          color: warmGold, width: 1.8),
                                    ),
                                  ),
                                  child: Text(
                                    managerName,
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w900,
                                      color: royalBlueText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 8,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [softGold, warmGold, softGold],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// القالب 2: بوستر بدء دورة قرآنية (مستوحى من التصميم الأول + شعار معهدنا + دورة واحدة + تطفئة العناصر)
// ============================================================================
class CourseStartPoster extends StatelessWidget {
  final Color themeColor;
  final String footerRightText;
  final String title;
  final String courseBadge;
  final String hadithText;
  final String ageGroupText;
  final String hijriDate;
  final String body;
  final bool isPlaceholderBody;
  final String managerName;
  final DateTime issueDate;
  final bool isDateRange;
  final DateTime fromDate;
  final DateTime toDate;
  final String scheduleDaysInfo;
  final String scheduleTimeInfo;
  final String featuresListText;
  final String contactPhone;
  final String contactSocial;
  final String contactAddress;
  final bool showHadithBox;
  final bool showScheduleBox;
  final bool showFeaturesBox;
  final bool showContactFooter;
  final bool showSignatureRow;
  final Color bodyColor;
  final Color highlightColor;
  final double bodyFontSize;
  final bool isLandscape;

  const CourseStartPoster({
    super.key,
    this.themeColor = const Color(0xff0f766e),
    this.footerRightText = "بادر بالتسجيل والمشاركة ✨",
    required this.title,
    required this.courseBadge,
    required this.hadithText,
    required this.ageGroupText,
    required this.hijriDate,
    required this.body,
    required this.isPlaceholderBody,
    required this.managerName,
    required this.issueDate,
    required this.isDateRange,
    required this.fromDate,
    required this.toDate,
    required this.scheduleDaysInfo,
    required this.scheduleTimeInfo,
    required this.featuresListText,
    required this.contactPhone,
    required this.contactSocial,
    required this.contactAddress,
    this.showHadithBox = true,
    this.showScheduleBox = true,
    this.showFeaturesBox = true,
    this.showContactFooter = true,
    this.showSignatureRow = true,
    this.bodyColor = const Color(0xff0f766e),
    this.highlightColor = const Color(0xffb91c1c),
    this.bodyFontSize = 15.0,
    this.isLandscape = false,
  });

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return "$y/$m/$d";
  }

  IconData _featureIconForIndex(int index) {
    const icons = [
      Icons.trending_up_rounded,
      Icons.fact_check_rounded,
      Icons.mosque_rounded,
      Icons.family_restroom_rounded,
      Icons.park_rounded,
      Icons.card_giftcard_rounded,
    ];
    return icons[index % icons.length];
  }

  @override
  Widget build(BuildContext context) {
    const Color warmGold = Color(0xffc59b27);
    final Color darkerTheme = Color.lerp(themeColor, Colors.black, 0.25)!;
    final Color creamBg = Color.lerp(Colors.white, warmGold, 0.08)!;

    final List<String> features = featuresListText
        .split('|')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: warmGold, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.18),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21.5),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [creamBg, Colors.white, creamBg],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _IslamicSoftGridPainter(
                    color: themeColor.withOpacity(0.055),
                  ),
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: Opacity(
                    opacity: 0.04,
                    child: Image.asset(
                      'assets/logo500.png',
                      width: 230,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ===== ترويسة معهد الشيخ سعيد العبدالله =====
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      18,
                      isLandscape ? 12 : 16,
                      18,
                      isLandscape ? 10 : 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      border: Border(
                        bottom: BorderSide(
                          color: warmGold.withOpacity(0.45),
                          width: 1.4,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: isLandscape ? 60 : 68,
                          height: isLandscape ? 60 : 68,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: warmGold, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: warmGold.withOpacity(0.22),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/logo500.png',
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "معهد الشيخ سعيد العبدالله",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: isLandscape ? 18.5 : 17.5,
                                  fontWeight: FontWeight.w900,
                                  color: darkerTheme,
                                  height: 1.2,
                                ),
                              ),
                              Text(
                                "لتحفيظ القرآن الكريم والعلوم الشرعية",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: themeColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "${_formatDate(issueDate)} م",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: darkerTheme,
                              ),
                            ),
                            if (hijriDate.isNotEmpty)
                              Text(
                                hijriDate,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xff926c15),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ===== البسملة + شريط الحديث الشريف (قابل للإخفاء) =====
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
                    child: Column(
                      children: [
                        Text(
                          "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: darkerTheme,
                          ),
                        ),
                        if (showHadithBox && hadithText.trim().isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [darkerTheme, themeColor, darkerTheme],
                              ),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: warmGold, width: 1.5),
                            ),
                            child: Text(
                              hadithText.trim(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // ===== عنوان الدورة الكبير =====
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
                    child: Column(
                      children: [
                        Text(
                          "تُعلن إدارة معهد الشيخ سعيد العبدالله عن بدء",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: darkerTheme.withOpacity(0.85),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: isLandscape ? 23 : 22,
                            fontWeight: FontWeight.w900,
                            color: themeColor,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ===== النص التوضيحي =====
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        children: _buildStyledRichSpans(
                          text: body,
                          isPlaceholder: isPlaceholderBody,
                          baseColor: bodyColor,
                          highlightColor: highlightColor,
                          fontSize: bodyFontSize,
                        ),
                      ),
                    ),
                  ),

                  // ===== مدة الدورة من - إلى (إن وُجدت) =====
                  if (isDateRange)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xfffef3c7),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: warmGold, width: 1.2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.date_range_rounded,
                                size: 16, color: themeColor),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                "من تاريخ: ${_formatDate(fromDate)}   إلى تاريخ: ${_formatDate(toDate)}",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: darkerTheme,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ===== بطاقة الدورة الموحدة (دورة واحدة - بدون شباب/براعم - قابلة للإخفاء) =====
                  if (showScheduleBox)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 2, 18, 10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.96),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: themeColor, width: 1.6),
                          boxShadow: [
                            BoxShadow(
                              color: themeColor.withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 7),
                              decoration: BoxDecoration(
                                color: themeColor,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.menu_book_rounded,
                                      size: 17, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      courseBadge.trim().isEmpty
                                          ? "تفاصيل الدوام والتسجيل"
                                          : courseBadge.trim(),
                                      style: const TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: [
                                  if (ageGroupText.trim().isNotEmpty) ...[
                                    Text(
                                      ageGroupText.trim(),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                        color: darkerTheme,
                                      ),
                                    ),
                                    Divider(
                                      color: warmGold.withOpacity(0.45),
                                      height: 14,
                                    ),
                                  ],
                                  if (scheduleDaysInfo.trim().isNotEmpty)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.calendar_month_rounded,
                                            size: 16, color: warmGold),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            "أيام الدوام: ${scheduleDaysInfo.trim()}",
                                            style: TextStyle(
                                              fontFamily: 'Cairo',
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: darkerTheme,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  if (scheduleTimeInfo.trim().isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.access_time_filled_rounded,
                                            size: 16, color: warmGold),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            "التوقيت: ${scheduleTimeInfo.trim()}",
                                            style: TextStyle(
                                              fontFamily: 'Cairo',
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: darkerTheme,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ===== قسم ميزات الدورة (قابل للإخفاء) =====
                  if (showFeaturesBox && features.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 2, 18, 10),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.fromLTRB(10, 20, 10, 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.95),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: themeColor.withOpacity(0.55),
                                  width: 1.4),
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: List.generate(features.length, (idx) {
                                return Container(
                                  width: isLandscape ? 110 : 122,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: themeColor.withOpacity(0.06),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: warmGold.withOpacity(0.45),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _featureIconForIndex(idx),
                                        size: 20,
                                        color: themeColor,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        features[idx],
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: darkerTheme,
                                          height: 1.25,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 3),
                            decoration: BoxDecoration(
                              color: themeColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: warmGold, width: 1.2),
                            ),
                            child: const Text(
                              "ميزات الدورة",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // ===== الختم والتوقيع (قابل للإخفاء) =====
                  if (showSignatureRow)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              footerRightText.isEmpty
                                  ? "بادر بالتسجيل والمشاركة ✨"
                                  : footerRightText,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: darkerTheme,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Transform.rotate(
                                angle: -0.12,
                                child: Opacity(
                                  opacity: 0.88,
                                  child: Image.asset(
                                    'assets/logo10000.png',
                                    width: 66,
                                    height: 66,
                                    fit: BoxFit.contain,
                                    color: themeColor,
                                    colorBlendMode: BlendMode.srcIn,
                                    errorBuilder: (_, __, ___) =>
                                        const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                children: [
                                  Text(
                                    "إدارة المعهد",
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: themeColor,
                                    ),
                                  ),
                                  Text(
                                    managerName,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w900,
                                      color: darkerTheme,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  // ===== شريط التواصل السفلي الداكن (قابل للإخفاء) =====
                  if (showContactFooter)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [darkerTheme, themeColor],
                        ),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceAround,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          if (contactAddress.trim().isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.location_on_rounded,
                                    size: 14, color: Color(0xfffde68a)),
                                const SizedBox(width: 4),
                                Text(
                                  contactAddress.trim(),
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          if (contactSocial.trim().isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.public_rounded,
                                    size: 14, color: Color(0xfffde68a)),
                                const SizedBox(width: 4),
                                Text(
                                  contactSocial.trim(),
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          if (contactPhone.trim().isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.phone_in_talk_rounded,
                                    size: 14, color: Color(0xfffde68a)),
                                const SizedBox(width: 4),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    contactPhone.trim(),
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// القالب 3: بوستر ختام / انتهاء دورة (مستوحى من التصميم الثاني + شعار معهدنا + بطاقة واحدة + تطفئة العناصر)
// ============================================================================
class CourseEndPoster extends StatelessWidget {
  final Color themeColor;
  final String footerRightText;
  final String title;
  final String courseBadge;
  final String hijriDate;
  final String body;
  final bool isPlaceholderBody;
  final String managerName;
  final DateTime issueDate;
  final String ceremonyDateText;
  final String ceremonyTimeText;
  final String bottomBannerText;
  final bool showScheduleBox;
  final bool showBottomBanner;
  final bool showSignatureRow;
  final Color bodyColor;
  final Color highlightColor;
  final double bodyFontSize;
  final bool isLandscape;

  const CourseEndPoster({
    super.key,
    this.themeColor = const Color(0xff155e75),
    this.footerRightText = "بحضوركم تكتمل فرحتنا 🤍",
    required this.title,
    required this.courseBadge,
    required this.hijriDate,
    required this.body,
    required this.isPlaceholderBody,
    required this.managerName,
    required this.issueDate,
    required this.ceremonyDateText,
    required this.ceremonyTimeText,
    required this.bottomBannerText,
    this.showScheduleBox = true,
    this.showBottomBanner = true,
    this.showSignatureRow = true,
    this.bodyColor = const Color(0xff155e75),
    this.highlightColor = const Color(0xffb47b12),
    this.bodyFontSize = 15.0,
    this.isLandscape = false,
  });

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return "$y/$m/$d";
  }

  @override
  Widget build(BuildContext context) {
    const Color warmGold = Color(0xffc59b27);
    final Color darkerTheme = Color.lerp(themeColor, Colors.black, 0.25)!;
    final Color creamBg = Color.lerp(Colors.white, warmGold, 0.08)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: warmGold, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.18),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21.5),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [creamBg, Colors.white, creamBg],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              // زخرفة زاوية علوية هندسية مستوحاة من التصميم المرفق
              Positioned(
                top: 0,
                left: 0,
                child: Container(
                  width: 95,
                  height: 95,
                  decoration: BoxDecoration(
                    color: themeColor,
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(95),
                    ),
                    border: const Border(
                      right: BorderSide(color: warmGold, width: 3),
                      bottom: BorderSide(color: warmGold, width: 3),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _IslamicSoftGridPainter(
                    color: warmGold.withOpacity(0.065),
                  ),
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: Opacity(
                    opacity: 0.045,
                    child: Image.asset(
                      'assets/logo500.png',
                      width: 225,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ===== الشعار المركزي واسم معهد الشيخ سعيد العبدالله =====
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      isLandscape ? 14 : 22,
                      20,
                      isLandscape ? 8 : 12,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: isLandscape ? 74 : 88,
                          height: isLandscape ? 74 : 88,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: warmGold, width: 2.2),
                            boxShadow: [
                              BoxShadow(
                                color: warmGold.withOpacity(0.25),
                                blurRadius: 14,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/logo500.png',
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "معهد الشيخ سعيد العبدالله",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: darkerTheme,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6), // 👈 أضف هذا السطر هنا لإبعاد العبارتين عن بعضهما
                        const Text(
                          "بِـالـقُـرآنِ نَـحْـيَـا وَنَـسْـعَـد",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xff926c15),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ===== نص الدعوة والعنوان الذهبي الكبير =====
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            children: _buildStyledRichSpans(
                              text: body,
                              isPlaceholder: isPlaceholderBody,
                              baseColor: bodyColor,
                              highlightColor: highlightColor,
                              fontSize: bodyFontSize,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.auto_awesome_rounded,
                                color: warmGold, size: 22),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xff9a7412),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.auto_awesome_rounded,
                                color: warmGold, size: 22),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: themeColor.withOpacity(0.45),
                                thickness: 1.3,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(Icons.star_rounded,
                                  color: warmGold, size: 18),
                            ),
                            Expanded(
                              child: Divider(
                                color: themeColor.withOpacity(0.45),
                                thickness: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ===== بطاقة الموعد الموحدة (قابل للإخفاء) =====
                  if (showScheduleBox)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 6, 22, 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: themeColor, width: 1.6),
                          boxShadow: [
                            BoxShadow(
                              color: themeColor.withOpacity(0.08),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 5),
                              decoration: BoxDecoration(
                                color: themeColor,
                                borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(14)),
                              ),
                              child: Text(
                                courseBadge.trim().isEmpty
                                    ? "موعد الحفل الختامي"
                                    : courseBadge.trim(),
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: themeColor,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.calendar_month_rounded,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          ceremonyDateText.trim().isEmpty
                                              ? "${_arabicDayName(issueDate)} ${_formatDate(issueDate)} م"
                                              : ceremonyDateText.trim(),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: 'Cairo',
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w900,
                                            color: darkerTheme,
                                          ),
                                        ),
                                        if (hijriDate.isNotEmpty)
                                          Text(
                                            "الموافق: $hijriDate",
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontFamily: 'Cairo',
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xff926c15),
                                            ),
                                          ),
                                        if (ceremonyTimeText
                                            .trim()
                                            .isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          Text(
                                            ceremonyTimeText.trim(),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontFamily: 'Cairo',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              color: themeColor,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 56), // 👈 ضعه هنا بالضبط
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ===== شريط التنويه السفلي مثل (يوجد مكان مخصص للنساء) قابل للإخفاء =====
                  if (showBottomBanner && bottomBannerText.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(26, 2, 26, 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 9),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [darkerTheme, themeColor, darkerTheme],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: warmGold, width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.auto_awesome_rounded,
                                size: 16, color: Color(0xfffde68a)),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                bottomBannerText.trim(),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.auto_awesome_rounded,
                                size: 16, color: Color(0xfffde68a)),
                          ],
                        ),
                      ),
                    ),

                  // ===== الختم والتوقيع (قابل للإخفاء) =====
                  if (showSignatureRow)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 2, 22, 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              footerRightText.isEmpty
                                  ? "بحضوركم تكتمل فرحتنا 🤍"
                                  : footerRightText,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: darkerTheme,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Transform.rotate(
                                angle: -0.12,
                                child: Opacity(
                                  opacity: 0.88,
                                  child: Image.asset(
                                    'assets/logo10000.png',
                                    width: 68,
                                    height: 68,
                                    fit: BoxFit.contain,
                                    color: themeColor,
                                    colorBlendMode: BlendMode.srcIn,
                                    errorBuilder: (_, __, ___) =>
                                        const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                children: [
                                  Text(
                                    "إدارة المعهد",
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: themeColor,
                                    ),
                                  ),
                                  Text(
                                    managerName,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: darkerTheme,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [darkerTheme, warmGold, darkerTheme],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// القوالب 4 و 5: دعوة التكريم والتهنئة (بـ 3 تصاميم وألوان مخصصة)
// ============================================================================
class _DynamicPosterShell extends StatelessWidget {
  final int designVariant;
  final Color themeColor;
  final bool isLandscape;
  final DateTime issueDate;
  final String hijriDate;
  final String footerRightText;
  final String managerRoleLabel;
  final String managerName;
  final List<Widget> contentChildren;

  const _DynamicPosterShell({
    required this.designVariant,
    required this.themeColor,
    required this.isLandscape,
    required this.issueDate,
    required this.hijriDate,
    required this.footerRightText,
    required this.managerRoleLabel,
    required this.managerName,
    required this.contentChildren,
  });

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return "$y/$m/$d";
  }

  @override
  Widget build(BuildContext context) {
    const Color warmGold = Color(0xffd4af37);
    final Color lightTint = Color.lerp(Colors.white, themeColor, 0.06)!;
    final Color darkerTheme = Color.lerp(themeColor, Colors.black, 0.25)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: designVariant == 1 ? themeColor : warmGold,
          width: designVariant == 1 ? 3.0 : 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.18),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21.2),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, lightTint, Colors.white],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _IslamicSoftGridPainter(
                    color: themeColor.withOpacity(0.055),
                  ),
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: Opacity(
                    opacity: 0.045,
                    child: Image.asset(
                      'assets/logo500.png',
                      width: 220,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              if (designVariant == 2) ...[
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 8,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [darkerTheme, themeColor, warmGold],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 8,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [darkerTheme, themeColor, warmGold],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
              ],
              Positioned.fill(
                child: IgnorePointer(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: designVariant == 2 ? 13 : 7,
                      vertical: 7,
                    ),
                    child: CustomPaint(
                      painter: _LightOrnateFramePainter(
                        goldColor: (designVariant == 1 ? themeColor : warmGold)
                            .withOpacity(0.68),
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(darkerTheme, warmGold, lightTint),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: designVariant == 2 ? 22 : 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: themeColor.withOpacity(0.07),
                      border: Border(
                        bottom: BorderSide(
                          color: warmGold.withOpacity(0.45),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.calendar_month_rounded,
                                size: 14, color: themeColor),
                            const SizedBox(width: 6),
                            Text(
                              "${_arabicDayName(issueDate)} • ${_formatDate(issueDate)} م",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: darkerTheme,
                              ),
                            ),
                          ],
                        ),
                        if (hijriDate.isNotEmpty)
                          Flexible(
                            child: Text(
                              hijriDate,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xff926c15),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  ...contentChildren,
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      designVariant == 2 ? 24 : 22,
                      2,
                      designVariant == 2 ? 24 : 22,
                      isLandscape ? 14 : 18,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            footerRightText,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: darkerTheme,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.rotate(
                              angle: -0.12,
                              child: Opacity(
                                opacity: 0.88,
                                child: Image.asset(
                                  'assets/logo10000.png',
                                  width: 74,
                                  height: 74,
                                  fit: BoxFit.contain,
                                  color: themeColor,
                                  colorBlendMode: BlendMode.srcIn,
                                  errorBuilder: (_, __, ___) =>
                                      const SizedBox.shrink(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: themeColor.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    managerRoleLabel,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: darkerTheme,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 3),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                          color: warmGold, width: 1.8),
                                    ),
                                  ),
                                  child: Text(
                                    managerName,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: darkerTheme,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [darkerTheme, warmGold, darkerTheme],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color darkerTheme, Color warmGold, Color lightTint) {
    if (designVariant == 1) {
      return Column(
        children: [
          Container(
            height: 12,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [darkerTheme, themeColor, darkerTheme],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              20,
              isLandscape ? 12 : 16,
              20,
              isLandscape ? 10 : 14,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              border: Border(
                bottom:
                    BorderSide(color: themeColor.withOpacity(0.3), width: 1.4),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 78,
                  height: 78,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: lightTint,
                    border: Border.all(color: themeColor, width: 2.4),
                  ),
                  child: Image.asset('assets/logo500.png', fit: BoxFit.contain),
                ),
                const SizedBox(height: 8),
                Text(
                  "معهد الشيخ سعيد العبدالله",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: darkerTheme,
                    height: 1.25,
                  ),
                ),
                Text(
                  "لتحفيظ القرآن الكريم والعلوم الشرعية",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: themeColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (designVariant == 2) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: isLandscape ? 10 : 14,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [darkerTheme, themeColor],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: warmGold, width: 1.8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: isLandscape ? 58 : 66,
              height: isLandscape ? 58 : 66,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: warmGold, width: 2),
              ),
              child: Image.asset('assets/logo500.png', fit: BoxFit.contain),
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "معهد الشيخ سعيد العبدالله",
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                  Text(
                    "لتحفيظ القرآن الكريم والعلوم الشرعية",
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xfffde68a),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        isLandscape ? 14 : 20,
        20,
        isLandscape ? 14 : 18,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [darkerTheme, themeColor, darkerTheme],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border(
          bottom: BorderSide(color: warmGold, width: 2.2),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: warmGold, width: 2.2),
            ),
            child: Image.asset('assets/logo500.png', fit: BoxFit.contain),
          ),
          const SizedBox(height: 8),
          const Text(
            "معهد الشيخ سعيد العبدالله",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.25,
            ),
          ),
          const Text(
            "لتحفيظ القرآن الكريم والعلوم الشرعية",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Color(0xfffde68a),
            ),
          ),
        ],
      ),
    );
  }
}

class HonorInvitationPoster extends StatelessWidget {
  final int designVariant;
  final Color themeColor;
  final String footerRightText;
  final String title;
  final String honorBadge;
  final String honoreeName;
  final String hijriDate;
  final String body;
  final bool isPlaceholderBody;
  final String managerName;
  final DateTime issueDate;
  final String eventTimeInfo;
  final String eventPlaceInfo;
  final Color bodyColor;
  final Color highlightColor;
  final double bodyFontSize;
  final bool isLandscape;

  const HonorInvitationPoster({
    super.key,
    this.designVariant = 0,
    this.themeColor = const Color(0xff7f1d1d),
    this.footerRightText = "بحضوركم تكتمل فرحتنا 🤍",
    required this.title,
    required this.honorBadge,
    required this.honoreeName,
    required this.hijriDate,
    required this.body,
    required this.isPlaceholderBody,
    required this.managerName,
    required this.issueDate,
    required this.eventTimeInfo,
    required this.eventPlaceInfo,
    this.bodyColor = const Color(0xff881337),
    this.highlightColor = const Color(0xffb47b12),
    this.bodyFontSize = 15.5,
    this.isLandscape = false,
  });

  @override
  Widget build(BuildContext context) {
    const Color warmGold = Color(0xffd4af37);
    final Color darkerTheme = Color.lerp(themeColor, Colors.black, 0.25)!;

    return _DynamicPosterShell(
      designVariant: designVariant,
      themeColor: themeColor,
      isLandscape: isLandscape,
      issueDate: issueDate,
      hijriDate: hijriDate,
      footerRightText: footerRightText.isEmpty
          ? "بحضوركم تكتمل فرحتنا 🤍"
          : footerRightText,
      managerRoleLabel: "مدير المعهد",
      managerName: managerName,
      contentChildren: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            isLandscape ? 12 : 16,
            20,
            8,
          ),
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: darkerTheme,
                ),
              ),
              if (honorBadge.trim().isNotEmpty) ...[
                const SizedBox(height: 5),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xfffef3c7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: warmGold, width: 1.3),
                  ),
                  child: Text(
                    honorBadge.trim(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xff92400e),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 26, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xfffffbeb),
                      Color(0xfffef3c7),
                      Color(0xfffffbeb),
                    ],
                  ),
                  borderRadius:
                      BorderRadius.circular(designVariant == 1 ? 30 : 18),
                  border: Border.all(color: warmGold, width: 2),
                ),
                child: Column(
                  children: [
                    const Text(
                      "تكريم الطالب الفاضل",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xff926c15),
                      ),
                    ),
                    Text(
                      honoreeName.trim().isEmpty
                          ? "اسم الطالب المكرَّم"
                          : honoreeName.trim(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 18.5,
                        fontWeight: FontWeight.w900,
                        color: darkerTheme,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
          child: Container(
            constraints: BoxConstraints(
              minHeight: isLandscape ? 95 : 140,
            ),
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(
              horizontal: 18,
              vertical: isLandscape ? 12 : 18,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: warmGold.withOpacity(0.55),
                width: 1.3,
              ),
            ),
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: _buildStyledRichSpans(
                  text: body,
                  isPlaceholder: isPlaceholderBody,
                  baseColor: bodyColor,
                  highlightColor: highlightColor,
                  fontSize: bodyFontSize,
                ),
              ),
            ),
          ),
        ),
        if (eventTimeInfo.trim().isNotEmpty || eventPlaceInfo.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                if (eventTimeInfo.trim().isNotEmpty)
                  Expanded(
                    child: _buildHonorChip(
                      icon: Icons.schedule_rounded,
                      label: "موعد الحفل",
                      value: eventTimeInfo.trim(),
                      themeColor: themeColor,
                      darkerTheme: darkerTheme,
                    ),
                  ),
                if (eventTimeInfo.trim().isNotEmpty &&
                    eventPlaceInfo.trim().isNotEmpty)
                  const SizedBox(width: 10),
                if (eventPlaceInfo.trim().isNotEmpty)
                  Expanded(
                    child: _buildHonorChip(
                      icon: Icons.mosque_rounded,
                      label: "مكان الحفل",
                      value: eventPlaceInfo.trim(),
                      themeColor: themeColor,
                      darkerTheme: darkerTheme,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildHonorChip({
    required IconData icon,
    required String label,
    required String value,
    required Color themeColor,
    required Color darkerTheme,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: themeColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xffd4af37).withOpacity(0.7),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: themeColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff926c15),
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: darkerTheme,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CongratulationPoster extends StatelessWidget {
  final int designVariant;
  final Color themeColor;
  final String footerRightText;
  final String title;
  final String occasionBadge;
  final String recipientName;
  final String hijriDate;
  final String body;
  final bool isPlaceholderBody;
  final String managerName;
  final DateTime issueDate;
  final Color bodyColor;
  final Color highlightColor;
  final double bodyFontSize;
  final bool isLandscape;

  const CongratulationPoster({
    super.key,
    this.designVariant = 0,
    this.themeColor = const Color(0xff065f46),
    this.footerRightText = "كل عام وأنتم بخير 🌙",
    required this.title,
    required this.occasionBadge,
    required this.recipientName,
    required this.hijriDate,
    required this.body,
    required this.isPlaceholderBody,
    required this.managerName,
    required this.issueDate,
    this.bodyColor = const Color(0xff065f46),
    this.highlightColor = const Color(0xffb47b12),
    this.bodyFontSize = 15.5,
    this.isLandscape = false,
  });

  @override
  Widget build(BuildContext context) {
    const Color warmGold = Color(0xffd4af37);
    final Color darkerTheme = Color.lerp(themeColor, Colors.black, 0.25)!;

    return _DynamicPosterShell(
      designVariant: designVariant,
      themeColor: themeColor,
      isLandscape: isLandscape,
      issueDate: issueDate,
      hijriDate: hijriDate,
      footerRightText: footerRightText.isEmpty
          ? "كل عام وأنتم بخير 🌙"
          : footerRightText,
      managerRoleLabel: "إدارة المعهد",
      managerName: managerName,
      contentChildren: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            isLandscape ? 12 : 16,
            20,
            8,
          ),
          child: Column(
            children: [
              if (occasionBadge.trim().isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xfffef3c7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: warmGold, width: 1.3),
                  ),
                  child: Text(
                    occasionBadge.trim(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xff92400e),
                    ),
                  ),
                ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 26, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [darkerTheme, themeColor],
                  ),
                  borderRadius:
                      BorderRadius.circular(designVariant == 2 ? 14 : 30),
                  border: Border.all(color: warmGold, width: 1.8),
                ),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              if (recipientName.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 5),
                  decoration: BoxDecoration(
                    color: themeColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: warmGold, width: 1.4),
                  ),
                  child: Text(
                    recipientName.trim(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: darkerTheme,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Container(
            constraints: BoxConstraints(
              minHeight: isLandscape ? 110 : 165,
            ),
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: isLandscape ? 14 : 22,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: warmGold.withOpacity(0.55),
                width: 1.3,
              ),
            ),
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: _buildStyledRichSpans(
                  text: body,
                  isPlaceholder: isPlaceholderBody,
                  baseColor: bodyColor,
                  highlightColor: highlightColor,
                  fontSize: bodyFontSize,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// رسام الزوايا الزخرفية والإطار الداخلي المشرق
// ============================================================================
class _LightOrnateFramePainter extends CustomPainter {
  final Color goldColor;

  _LightOrnateFramePainter({required this.goldColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(15),
    );
    canvas.drawRRect(rrect, paint);

    final cornerPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    const double len = 20;
    const double pad = 4;

    canvas.drawLine(
        const Offset(pad, pad + len), const Offset(pad, pad), cornerPaint);
    canvas.drawLine(
        const Offset(pad, pad), const Offset(pad + len, pad), cornerPaint);

    canvas.drawLine(Offset(size.width - pad, pad + len),
        Offset(size.width - pad, pad), cornerPaint);
    canvas.drawLine(Offset(size.width - pad, pad),
        Offset(size.width - pad - len, pad), cornerPaint);

    canvas.drawLine(Offset(pad, size.height - pad - len),
        Offset(pad, size.height - pad), cornerPaint);
    canvas.drawLine(Offset(pad, size.height - pad),
        Offset(pad + len, size.height - pad), cornerPaint);

    canvas.drawLine(Offset(size.width - pad, size.height - pad - len),
        Offset(size.width - pad, size.height - pad), cornerPaint);
    canvas.drawLine(Offset(size.width - pad, size.height - pad),
        Offset(size.width - pad - len, size.height - pad), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// رسام الخلفية الهندسية الإسلامية الناعمة
// ============================================================================
class _IslamicSoftGridPainter extends CustomPainter {
  final Color color;

  _IslamicSoftGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    const double step = 38;
    for (double x = 0; x < size.width + step; x += step) {
      for (double y = 0; y < size.height + step; y += step) {
        final center = Offset(x, y);
        final path = Path()
          ..moveTo(center.dx, center.dy - step / 2)
          ..lineTo(center.dx + step / 2, center.dy)
          ..lineTo(center.dx, center.dy + step / 2)
          ..lineTo(center.dx - step / 2, center.dy)
          ..close();
        canvas.drawPath(path, paint);

        canvas.drawCircle(center, 2.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}