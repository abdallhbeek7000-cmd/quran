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

  void _openDecisionEditor({DocumentSnapshot? existingDoc}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _DecisionEditorPage(existingDoc: existingDoc),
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
            "حذف القرار الإداري",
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
                      "تم حذف القرار بنجاح",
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
            "القرارات الإدارية 📜",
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
          onPressed: () => _openDecisionEditor(),
          icon: const Icon(Icons.add_circle_outline_rounded),
          label: const Text(
            "إنشاء قرار جديد",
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
                  "حدث خطأ أثناء تحميل القرارات",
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
                          color: accentGold.withValues(alpha: 0.14),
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
                        "لا توجد قرارات إدارية محفوظة بعد",
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "اضغط على زر (إنشاء قرار جديد) بالأسفل لإصدار قرار رسمي وحفظه ومشاركته.",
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
                      color: accentGold.withValues(alpha: 0.38),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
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
                                    color: accentGold.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.gavel_rounded,
                                    color: isDark ? accentGold : primaryNavy,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        decNum.isNotEmpty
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
                                  color: accentGold.withValues(alpha: 0.12),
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
                              ? Colors.black.withValues(alpha: 0.2)
                              : const Color(0xfff8fafc),
                          borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(21)),
                          border: Border(
                            top: BorderSide(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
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
                              onTap: () =>
                                  _openDecisionEditor(existingDoc: doc),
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
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: color.withValues(alpha: 0.3)),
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

Future<Uint8List?> _renderTrue4KPosterBytes(
  BuildContext context,
  Widget posterWidget, {
  bool isLandscape = false,
}) async {
  try {
    final GlobalKey offscreenKey = GlobalKey();
    final OverlayState overlayState = Overlay.of(context);

    // الطولي: عرض 460px -> ينتج 1380 × ~1950 بكسل (طولي 100% مثل المعاينة)
    // العرضي: عرض 760px -> ينتج 2280 × ~1550 بكسل (عرضي أفقي)
    final double logicalWidth = isLandscape ? 760.0 : 460.0;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -10000,
        top: 0,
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
    );

    overlayState.insert(entry);
    await Future.delayed(const Duration(milliseconds: 220));
    await WidgetsBinding.instance.endOfFrame;

    final boundary = offscreenKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) {
      entry.remove();
      return null;
    }

    // pixelRatio: 3.0 يحافظ على نفس تناسب الخطوط والأبعاد مع دقة فائقة الوضوح
    final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);

    entry.remove();
    return byteData?.buffer.asUint8List();
  } catch (e) {
    debugPrint("خطأ في تصيير صورة 4K: $e");
    return null;
  }
}

// ============================================================================
// صفحة إنشاء أو تعديل القرار الإداري مع خيار الاتجاه (طولي / عرضي)
// ============================================================================
class _DecisionEditorPage extends StatefulWidget {
  final DocumentSnapshot? existingDoc;

  const _DecisionEditorPage({this.existingDoc});

  @override
  State<_DecisionEditorPage> createState() => _DecisionEditorPageState();
}

class _DecisionEditorPageState extends State<_DecisionEditorPage> {
  final GlobalKey _posterKey = GlobalKey();

  late final TextEditingController _titleController;
  late final TextEditingController _decisionNumberController;
  late final TextEditingController _hijriDateController;
  late final TextEditingController _bodyController;
  late final TextEditingController _managerNameController;

  late DateTime _issueDate;
  late bool _isDateRange;
  late DateTime _fromDate;
  late DateTime _toDate;

  // اتجاه الصورة: false = طولي (عمودي) | true = عرضي (أفقي)
  bool _isLandscape = false;

  // خيارات تنسيق الخط والألوان
  int _bodyColorValue = 0xff1b365d;
  int _highlightColorValue = 0xffb91c1c;
  double _bodyFontSize = 15.5;

  bool _isSaving = false;
  bool _isExporting = false;

  final Color primaryNavy = const Color(0xff1b365d);
  final Color accentGold = const Color(0xffc59b27);

  final List<Map<String, dynamic>> _textColors = const [
    {"name": "كحلي ملكي", "value": 0xff1b365d},
    {"name": "أخضر زمردي", "value": 0xff065f46},
    {"name": "ذهبي داكن", "value": 0xff926c15},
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

    _issueDate = data?['issueDate'] is Timestamp
        ? (data!['issueDate'] as Timestamp).toDate()
        : DateTime.now();

    _titleController =
        TextEditingController(text: data?['title'] ?? "قرار إداري");
    _decisionNumberController = TextEditingController(
        text: (data?['decisionNumber'] ?? '').toString());
    _hijriDateController = TextEditingController(
      text: (data?['hijriDate'] ?? '').toString().trim().isNotEmpty
          ? data!['hijriDate']
          : _toApproximateHijriString(_issueDate),
    );
    _bodyController = TextEditingController(text: data?['body'] ?? '');
    _managerNameController =
        TextEditingController(text: data?['managerName'] ?? '');

    _isDateRange = data?['isDateRange'] == true;
    _isLandscape = data?['isLandscape'] == true;
    _fromDate = data?['fromDate'] is Timestamp
        ? (data!['fromDate'] as Timestamp).toDate()
        : DateTime.now();
    _toDate = data?['toDate'] is Timestamp
        ? (data!['toDate'] as Timestamp).toDate()
        : DateTime.now().add(const Duration(days: 1));

    if (data?['bodyColor'] is int) _bodyColorValue = data!['bodyColor'];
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
    super.dispose();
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
            "ظلّل كلمة أو عبارة داخل نص القرار أولاً ثم اضغط على زر التمييز",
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
            "يرجى كتابة نص أو شرح القرار الإداري أولاً",
            style: TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
      return false;
    }

    setState(() => _isSaving = true);
    try {
      final payload = <String, dynamic>{
        'title': _titleController.text.trim().isEmpty
            ? "قرار إداري"
            : _titleController.text.trim(),
        'decisionNumber': _decisionNumberController.text.trim(),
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
                ? "تم تحديث القرار الإداري وحفظه ✅"
                : "تم حفظ القرار الإداري في السجل بنجاح ✅",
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

  Future<Uint8List?> _capturePosterBytesHD() async {
    final poster = OfficialDecisionPoster(
      title: _titleController.text.trim().isEmpty
          ? "قرار إداري"
          : _titleController.text.trim(),
      decisionNumber: _decisionNumberController.text.trim(),
      hijriDate: _hijriDateController.text.trim(),
      body: _bodyController.text.trim().isEmpty
          ? "سيظهر نص القرار الإداري وشرحه الكامل هنا بشكل منسق..."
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

    return await _renderTrue4KPosterBytes(
      context,
      poster,
      isLandscape: _isLandscape,
    );
  }

  Future<void> _saveAndSharePoster() async {
    if (_bodyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            "يرجى كتابة نص أو شرح القرار الإداري أولاً",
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
          "قرار_اداري_${orientationTag}_${DateTime.now().millisecondsSinceEpoch}.png";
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
                      "معاينة القرار (${_isLandscape ? 'عرضي' : 'طولي'} - دقة عالية)",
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

  Widget _buildOrientationSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accentGold.withValues(alpha: 0.35),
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
            _isEditing ? "تعديل القرار الإداري ✏️" : "إنشاء قرار إداري 📜",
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
                    color: accentGold.withValues(alpha: 0.35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "بيانات القرار الإداري",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: isDark ? accentGold : primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // اختيار مقاس واتجاه الصورة (طولي / عرضي)
                    _buildOrientationSelector(isDark),
                    const SizedBox(height: 12),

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
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : const Color(0xfff8fafc),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accentGold.withValues(alpha: 0.3),
                        ),
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        activeColor: accentGold,
                        title: Text(
                          "تحديد مدة (من تاريخ - إلى تاريخ)",
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            color: isDark ? Colors.white : primaryNavy,
                          ),
                        ),
                        subtitle: Text(
                          "مفيد لقرارات العطل أو الفعاليات الممتدة",
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 10.5,
                            color: isDark ? Colors.white54 : Colors.black54,
                          ),
                        ),
                        value: _isDateRange,
                        onChanged: (val) => setState(() => _isDateRange = val),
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
                    const SizedBox(height: 12),

                    // ===== شريط أدوات تلوين النص والكلمات المحددة =====
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : const Color(0xfffaf6ec),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accentGold.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "لون النص العام:",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white70 : primaryNavy,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ..._textColors.map((c) {
                                final int val = c['value'] as int;
                                final bool selected = _bodyColorValue == val;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _bodyColorValue = val),
                                  child: Container(
                                    margin: const EdgeInsets.only(left: 7),
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: Color(val),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? accentGold
                                            : Colors.white,
                                        width: selected ? 2.6 : 1.5,
                                      ),
                                      boxShadow: selected
                                          ? [
                                              BoxShadow(
                                                color: Color(val)
                                                    .withValues(alpha: 0.4),
                                                blurRadius: 5,
                                              )
                                            ]
                                          : null,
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
                                  if (_bodyFontSize > 12.5) _bodyFontSize -= 0.5;
                                }),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: accentGold.withValues(alpha: 0.15),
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
                                    color: accentGold.withValues(alpha: 0.15),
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
                                "لون التمييز:",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white70 : primaryNavy,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ..._highlightColors.map((c) {
                                final int val = c['value'] as int;
                                final bool selected =
                                    _highlightColorValue == val;
                                return GestureDetector(
                                  onTap: () => setState(
                                      () => _highlightColorValue = val),
                                  child: Container(
                                    margin: const EdgeInsets.only(left: 7),
                                    width: 22,
                                    height: 22,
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
                      label: "نص وشرح القرار (ظلّل أي كلمة لتمييزها بلون)",
                      hint:
                          "اكتب تفاصيل القرار هنا... يمكنك وضع الكلمة المميزة بين [قوسين] أو تظليلها والضغط على تمييز المحدد",
                      icon: Icons.description_rounded,
                      isDark: isDark,
                      maxLines: 5,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _managerNameController,
                      label: "اسم مدير المعهد",
                      hint: "اكتب اسم المدير للتوقيع أسفل القرار",
                      icon: Icons.verified_user_rounded,
                      isDark: isDark,
                    ),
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
                    child: OfficialDecisionPoster(
                      title: _titleController.text.trim().isEmpty
                          ? "قرار إداري"
                          : _titleController.text.trim(),
                      decisionNumber: _decisionNumberController.text.trim(),
                      hijriDate: _hijriDateController.text.trim(),
                      body: _bodyController.text.trim().isEmpty
                          ? "سيظهر نص القرار الإداري وشرحه الكامل هنا بشكل منسق، ويمكنك [تمييز الكلمات المهمة] بلون مختلف..."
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
                    ),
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
                        : "حفظ القرار في السجل",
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
            ? Colors.white.withValues(alpha: 0.05)
            : const Color(0xfff8fafc),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentGold.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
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
              ? Colors.white.withValues(alpha: 0.05)
              : const Color(0xfff8fafc),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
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
// نافذة معاينة ومشاركة قرار محفوظ مع إمكانية التبديل بين الطولي والعرضي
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

  Future<void> _shareSavedPoster() async {
    setState(() => _isSharing = true);
    try {
      final data = widget.data;
      final DateTime issueDate = data['issueDate'] is Timestamp
          ? (data['issueDate'] as Timestamp).toDate()
          : DateTime.now();
      final DateTime fromDate = data['fromDate'] is Timestamp
          ? (data['fromDate'] as Timestamp).toDate()
          : DateTime.now();
      final DateTime toDate = data['toDate'] is Timestamp
          ? (data['toDate'] as Timestamp).toDate()
          : DateTime.now();

      final String hijri =
          (data['hijriDate'] ?? '').toString().trim().isNotEmpty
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
          : 15.5;

      final poster = OfficialDecisionPoster(
        title: data['title'] ?? 'قرار إداري',
        decisionNumber: (data['decisionNumber'] ?? '').toString(),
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

      final bytes = await _renderTrue4KPosterBytes(
        context,
        poster,
        isLandscape: _isLandscape,
      );
      if (bytes == null) return;

      final dir = await getTemporaryDirectory();
      final orientationTag = _isLandscape ? "عرضي" : "طولي";
      final fileName =
          "قرار_اداري_${orientationTag}_${DateTime.now().millisecondsSinceEpoch}.png";
      final file = File("${dir.path}/$fileName");
      await file.writeAsBytes(bytes);

      final String title = data['title'] ?? 'قرار إداري';
      await Share.shareXFiles(
        [XFile(file.path)],
        text: "$title - معهد الشيخ سعيد العبدالله",
      );
    } catch (e) {
      debugPrint("خطأ في مشاركة القرار المحفوظ: $e");
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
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
        : 15.5;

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
                    "معاينة ومشاركة القرار",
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

              // شريط التبديل السريع بين طولي وعرضي
              Container(
                padding: const EdgeInsets.all(4),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: const Color(0xfff1f5f9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: warmGold.withValues(alpha: 0.4)),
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
                      child: OfficialDecisionPoster(
                        title: data['title'] ?? 'قرار إداري',
                        decisionNumber:
                            (data['decisionNumber'] ?? '').toString(),
                        hijriDate: hijri,
                        body: data['body'] ?? '',
                        isPlaceholderBody: false,
                        managerName:
                            (data['managerName'] ?? '').toString().trim().isEmpty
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
                      ),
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

// ============================================================================
// التصميم الرسمي المشرق والفاخر لبطاقة القرار الإداري (يدعم الطولي والعرضي)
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

  List<InlineSpan> _buildStyledBodySpans() {
    final Color baseColor = isPlaceholderBody ? Colors.black38 : bodyColor;
    final Color accentColor =
        isPlaceholderBody ? const Color(0xffc59b27) : highlightColor;

    final RegExp regex = RegExp(r'\[([^\]]+)\]');
    final List<InlineSpan> spans = [];
    int lastIndex = 0;

    for (final Match match in regex.allMatches(body)) {
      if (match.start > lastIndex) {
        spans.add(
          TextSpan(
            text: body.substring(lastIndex, match.start),
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: bodyFontSize,
              height: 1.9,
              fontWeight: FontWeight.w700,
              color: baseColor,
            ),
          ),
        );
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: bodyFontSize + 0.5,
            height: 1.9,
            fontWeight: FontWeight.w900,
            color: accentColor,
          ),
        ),
      );
      lastIndex = match.end;
    }

    if (lastIndex < body.length) {
      spans.add(
        TextSpan(
          text: body.substring(lastIndex),
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: bodyFontSize,
            height: 1.9,
            fontWeight: FontWeight.w700,
            color: baseColor,
          ),
        ),
      );
    }

    return spans;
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
            color: warmGold.withValues(alpha: 0.16),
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
              // 1. خلفية هندسية إسلامية ذهبية خفيفة جداً
              Positioned.fill(
                child: CustomPaint(
                  painter: _IslamicSoftGridPainter(
                    color: warmGold.withValues(alpha: 0.065),
                  ),
                ),
              ),

              // 2. علامة مائية شفافة للشعار في منتصف البطاقة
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

              // 3. إطار داخلي مزدوج وزوايا زخرفية
              Positioned.fill(
                child: IgnorePointer(
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: CustomPaint(
                      painter: _LightOrnateFramePainter(
                        goldColor: warmGold.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
              ),

              // 4. محتوى البطاقة
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // شريط علوي ذهبي ناعم
                  Container(
                    height: 8,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [softGold, warmGold, softGold],
                      ),
                    ),
                  ),

                  // ===== الترويسة المشرقة مع الشعار =====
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
                          Colors.white.withValues(alpha: 0.92),
                        ],
                      ),
                      border: Border(
                        bottom: BorderSide(
                          color: warmGold.withValues(alpha: 0.4),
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
                                    color: warmGold.withValues(alpha: 0.75),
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
                              Column(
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
                                      color:
                                          royalBlueText.withValues(alpha: 0.72),
                                    ),
                                  ),
                                ],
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
                                    color: warmGold.withValues(alpha: 0.75),
                                    width: 1.8,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: warmGold.withValues(alpha: 0.2),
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
                                  color: royalBlueText.withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ),
                  ),

                  // ===== شريط اليوم والتاريخ (هجري + ميلادي) ورقم القرار =====
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xfffaf3e0).withValues(alpha: 0.75),
                      border: Border(
                        bottom: BorderSide(
                          color: warmGold.withValues(alpha: 0.32),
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

                  // ===== البسملة =====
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
                        color: royalBlueText.withValues(alpha: 0.85),
                      ),
                    ),
                  ),

                  // ===== عنوان القرار بتصميم مشرق وذهبي =====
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
                                color: warmGold.withValues(alpha: 0.15),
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

                  // ===== شريط المدة الزمنية (من تاريخ - إلى تاريخ) =====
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

                  // ===== صندوق نص وشرح القرار =====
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
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: warmGold.withValues(alpha: 0.48),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: warmGold.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: _buildStyledBodySpans(),
                        ),
                      ),
                    ),
                  ),

                  // ===== التذييل + ختم المعهد + توقيع مدير المعهد =====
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
                        Text(
                          "والله وليّ التوفيق",
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: royalBlueText.withValues(alpha: 0.8),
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
                                    color: warmGold.withValues(alpha: 0.14),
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

                  // ===== شريط سفلي ذهبي ناعم =====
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
      const Offset(pad, pad + len),
      const Offset(pad, pad),
      cornerPaint,
    );
    canvas.drawLine(
      const Offset(pad, pad),
      const Offset(pad + len, pad),
      cornerPaint,
    );

    canvas.drawLine(
      Offset(size.width - pad, pad + len),
      Offset(size.width - pad, pad),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, pad),
      Offset(size.width - pad - len, pad),
      cornerPaint,
    );

    canvas.drawLine(
      Offset(pad, size.height - pad - len),
      Offset(pad, size.height - pad),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(pad, size.height - pad),
      Offset(pad + len, size.height - pad),
      cornerPaint,
    );

    canvas.drawLine(
      Offset(size.width - pad, size.height - pad - len),
      Offset(size.width - pad, size.height - pad),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, size.height - pad),
      Offset(size.width - pad - len, size.height - pad),
      cornerPaint,
    );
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