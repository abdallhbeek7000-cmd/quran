import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' as excel_lib;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/cycle_model.dart';
import 'add_student_page.dart';
import 'edit_student_page.dart';
import 'add_session_page.dart';
import 'student_sessions_page.dart';
import '../services/theme_provider.dart';
import '../services/notification_service.dart';
import '../widgets/glass_toast.dart';
import '../widgets/offline_wrapper.dart';

class StudentsPage extends StatefulWidget {
  final CycleModel cycle;
  final String role;
  final String uid;
  final bool isArchivedFromHistory;

  const StudentsPage({
    super.key,
    required this.cycle,
    required this.role,
    required this.uid,
    this.isArchivedFromHistory = false,
  });

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  final ValueNotifier<String> searchNotifier = ValueNotifier<String>('');
  final ValueNotifier<String> supervisorNotifier = ValueNotifier<String>('');

  final Color primaryColor = const Color(0xff425c75);
  final Color accentGold = const Color(0xffd4af37);

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  double _savedScrollOffset = 0.0;

  late final Stream<QuerySnapshot> _cycleStream;
  late final Stream<QuerySnapshot> _supervisorsStream;
  String? _cachedQueryKey;
  Stream<QuerySnapshot>? _studentsStream;
  String? _cachedAlertCycleId;
  Stream<QuerySnapshot>? _absentAlertStream;

  final Map<String, String> _flags = {
    'فلسطيني': '🇵🇸', 'أردني': '🇯🇴', 'لبناني': '🇱🇧', 'عراقي': '🇮🇶',
    'مصري': '🇪🇬', 'سعودي': '🇸🇦', 'يمني': '🇾🇪', 'سوداني': '🇸🇩',
    'تركي': '🇹🇷', 'جنسية أخرى': '🌍',
  };

  @override
  void initState() {
    super.initState();
    _cycleStream = FirebaseFirestore.instance
        .collection('cycles')
        .where('active', isEqualTo: true)
        .where('archived', isEqualTo: false)
        .limit(1)
        .snapshots();
    _supervisorsStream =
        FirebaseFirestore.instance.collection('supervisors').snapshots();
  }

  Stream<QuerySnapshot> _getStudentsStream(String activeCycleId) {
    final key =
        '${activeCycleId}_${widget.isArchivedFromHistory}_${widget.role}_${widget.uid}';
    if (_studentsStream == null || _cachedQueryKey != key) {
      _cachedQueryKey = key;
      Query query = FirebaseFirestore.instance
          .collection('students')
          .where('cycleId', isEqualTo: activeCycleId);

      if (!widget.isArchivedFromHistory) {
        query = query.where('archived', isEqualTo: false);
      }

      if (widget.role == "supervisor") {
        query = query.where('supervisorId', isEqualTo: widget.uid);
      }
      _studentsStream = query.snapshots();
    }
    return _studentsStream!;
  }

  Stream<QuerySnapshot> _getAbsentAlertStream(String cycleId) {
    if (_absentAlertStream == null || _cachedAlertCycleId != cycleId) {
      _cachedAlertCycleId = cycleId;
      _absentAlertStream = FirebaseFirestore.instance
          .collection('students')
          .where('cycleId', isEqualTo: cycleId)
          .where('archived', isEqualTo: false)
          .where('consecutiveAbsences', isGreaterThanOrEqualTo: 3)
          .snapshots();
    }
    return _absentAlertStream!;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    searchNotifier.dispose();
    supervisorNotifier.dispose();
    super.dispose();
  }

  static String _normalizeArabicText(String text) {
    return text
        .replaceAll(RegExp(r'[أإآA-Z]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll(RegExp(r'[\u064B-\u0652]'), '')
        .trim()
        .toLowerCase();
  }

  void _updateStudentLiveStatus(
      String studentId, String newStatus, String studentName) async {
    final Map<String, dynamic> updateData = {
      'livePulse': newStatus,
    };

    if (newStatus == 'green' || newStatus == 'blue') {
      updateData['consecutiveAbsences'] = 0;
    }

    await FirebaseFirestore.instance
        .collection('students')
        .doc(studentId)
        .update(updateData);

    String statusText = "";
    switch (newStatus) {
      case 'green':
        statusText = "🟢 جاري التسميع الآن";
        break;
      case 'yellow':
        statusText = "🟡 يراجع بانتظار التسميع";
        break;
      case 'blue':
        statusText = "🔵 أتم التسميع بانتظار الانصراف";
        break;
      default:
        return;
    }

    if (mounted) {
      NotificationService.sendAndSaveNotification(
        studentId: studentId,
        title: "تحديث مباشر: $studentName",
        body: "حالة الطالب اللحظية في المعهد: $statusText",
        type: "live_status",
        context: context,
      ).catchError((e) => debugPrint("فشل إرسال إشعار النبض: $e"));

      GlassToast.show(
        context,
        title: "تحديث مباشر",
        message: 'تم تحديث حالة ($studentName) اللحظية بنجاح 🟢',
        icon: Icons.wifi_tethering_rounded,
        color: Colors.greenAccent.shade400,
      );
    }
  }

  void _showArchiveDialog(
      BuildContext context, String studentId, String studentName, bool isDarkMode) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: isDarkMode ? const Color(0xff1e293b) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Row(
            children: [
              const Icon(Icons.pause_circle_filled_rounded,
                  color: Colors.orangeAccent, size: 28),
              const SizedBox(width: 10),
              Text("إيقاف الطالب مؤقتاً",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      color: isDarkMode ? Colors.white : Colors.black87)),
            ],
          ),
          content: Text(
            "هل تريد نقل الطالب ($studentName) إلى الأرشيف (قائمة الانتظار)؟\n\nلن تظهر بياناته في القائمة الأساسية حتى تقوم باسترجاعه.",
            style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                height: 1.4,
                color: isDarkMode ? Colors.white70 : Colors.black87),
          ),
          actions: [
            TextButton(
              child: const Text("إلغاء",
                  style: TextStyle(
                      color: Colors.grey,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold)),
              onPressed: () => Navigator.pop(dialogContext),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
              onPressed: () async {
                Navigator.pop(dialogContext);
                await FirebaseFirestore.instance
                    .collection('students')
                    .doc(studentId)
                    .set({'archived': true, 'isArchived': true},
                        SetOptions(merge: true));
                if (context.mounted) {
                  GlassToast.show(
                    context,
                    title: "تم الأرشفة",
                    message: "تم نقل الطالب ($studentName) إلى الأرشيف بنجاح",
                    icon: Icons.archive_outlined,
                    color: Colors.orangeAccent,
                  );
                }
              },
              child: const Text("نقل للأرشيف",
                  style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteStudentDialog(
      BuildContext context, String studentId, String studentName, bool isDarkMode) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: isDarkMode ? const Color(0xff1e293b) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: Colors.redAccent, size: 28),
              const SizedBox(width: 10),
              Text("حذف ملف الطالب",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      color: isDarkMode ? Colors.white : Colors.black87)),
            ],
          ),
          content: Text(
            "هل أنت متأكد من حذف الطالب ($studentName) نهائياً من هذه الدورة؟\n\n🚨 تنبيه: سيتم مسح بيانات الطالب وسجل التسميع الخاص به تماماً ولا يمكن التراجع عن هذا الإجراء.",
            style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                height: 1.4,
                color: isDarkMode ? Colors.white70 : Colors.black87),
          ),
          actions: [
            TextButton(
              child: const Text("إلغاء",
                  style: TextStyle(
                      color: Colors.grey,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold)),
              onPressed: () => Navigator.pop(dialogContext),
            ),
            TextButton(
              child: const Text("حذف نهائي",
                  style: TextStyle(
                      color: Colors.redAccent,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold)),
              onPressed: () async {
                Navigator.pop(dialogContext);
                await FirebaseFirestore.instance
                    .collection('students')
                    .doc(studentId)
                    .delete();
                if (context.mounted) {
                  GlassToast.show(
                    context,
                    title: "تم الحذف",
                    message: "تم حذف ملف الطالب ($studentName) بنجاح نهائياً",
                    icon: Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> exportToExcel(String cycleId, String cycleName) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("جاري تجهيز ملف الإكسل المنسق...",
                style: TextStyle(fontFamily: 'Cairo'))),
      );

      final snapshot = await FirebaseFirestore.instance
          .collection('students')
          .where('cycleId', isEqualTo: cycleId)
          .get();

      if (snapshot.docs.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("لا يوجد طلاب لتصديرهم",
                  style: TextStyle(fontFamily: 'Cairo'))),
        );
        return;
      }

      List<QueryDocumentSnapshot> docs = snapshot.docs.toList();
      docs.sort((a, b) {
        var aData = a.data() as Map<String, dynamic>;
        var bData = b.data() as Map<String, dynamic>;

        int serialA = int.tryParse(aData['serial']?.toString() ?? '0') ?? 0;
        int serialB = int.tryParse(bData['serial']?.toString() ?? '0') ?? 0;
        return serialA.compareTo(serialB);
      });

      var excel = excel_lib.Excel.createExcel();
      excel_lib.Sheet sheetObject = excel['جدول الطلاب'];
      excel.delete('Sheet1');

      sheetObject.appendRow([
        excel_lib.TextCellValue('التسلسلي'),
        excel_lib.TextCellValue('اسم الطالب'),
        excel_lib.TextCellValue('الجنسية'),
        excel_lib.TextCellValue('الصف'),
        excel_lib.TextCellValue('اسم الأب'),
        excel_lib.TextCellValue('اسم الأم'),
        excel_lib.TextCellValue('المواليد'),
        excel_lib.TextCellValue('مكان السكن'),
        excel_lib.TextCellValue('رقم الهاتف'),
        excel_lib.TextCellValue('المشرف'),
      ]);

      for (var doc in docs) {
        var data = doc.data() as Map<String, dynamic>;

        String serialStr = data['serial']?.toString() ?? '---';
        String nameStr = data['name']?.toString() ?? '---';
        String nationalityStr = data['nationality']?.toString() ?? 'سوري';
        String gradeStr = data['schoolGrade'] ??
            data['grade'] ??
            data['classLevel'] ??
            data['studyLevel'] ??
            'غير مسجل';
        String fatherNameStr = data['fatherName']?.toString() ?? '---';
        String motherNameStr = data['motherName']?.toString() ?? '---';

        String birthDateRaw = data['birthDate']?.toString() ?? '---';
        String birthDateClean =
            birthDateRaw.contains(' ') ? birthDateRaw.split(' ')[0] : birthDateRaw;

        String addressStr = data['address']?.toString() ?? '---';
        String phoneStr = data['phone'] ?? data['parentPhone'] ?? '---';
        String supervisorNameStr =
            data['supervisorName']?.toString() ?? 'غير موزع';

        sheetObject.appendRow([
          excel_lib.TextCellValue(serialStr),
          excel_lib.TextCellValue(nameStr),
          excel_lib.TextCellValue(nationalityStr),
          excel_lib.TextCellValue(gradeStr),
          excel_lib.TextCellValue(fatherNameStr),
          excel_lib.TextCellValue(motherNameStr),
          excel_lib.TextCellValue(birthDateClean),
          excel_lib.TextCellValue(addressStr),
          excel_lib.TextCellValue(phoneStr),
          excel_lib.TextCellValue(supervisorNameStr),
        ]);
      }

      var fileBytes = excel.save();
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/جدول_طلاب_$cycleName.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(fileBytes!);

      await Share.shareXFiles([XFile(filePath)],
          text: 'جدول طلاب دورة: $cycleName');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("حدث خطأ أثناء التصدير: $e",
                style: const TextStyle(fontFamily: 'Cairo'))),
      );
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) return;
    try {
      await Share.share("رقم هاتف ولي الأمر للمتابعة: $phoneNumber");
    } catch (e) {
      debugPrint("Error opening dialer: $e");
    }
  }

  Widget _buildSyrianRevolutionFlag() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3.5),
      child: Container(
        width: 22,
        height: 15,
        decoration: BoxDecoration(
            border: Border.all(color: Colors.white54, width: 0.5)),
        child: Column(
          children: [
            Expanded(child: Container(color: const Color(0xff007A3D))),
            Expanded(
              child: Container(
                color: Colors.white,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Icon(Icons.star, color: Color(0xffCE1126), size: 4.5),
                    Icon(Icons.star, color: Color(0xffCE1126), size: 4.5),
                    Icon(Icons.star, color: Color(0xffCE1126), size: 4.5),
                  ],
                ),
              ),
            ),
            Expanded(child: Container(color: Colors.black)),
          ],
        ),
      ),
    );
  }

  Widget _getNationalityFlag(String? nationality) {
    String nat = nationality ?? 'سوري';
    if (nat == 'سوري') return _buildSyrianRevolutionFlag();
    return Text(_flags[nat] ?? '🌍', style: const TextStyle(fontSize: 15));
  }

  Future<void> _internalNav(Widget page) async {
    if (_scrollController.hasClients) {
      _savedScrollOffset = _scrollController.offset;
    }
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted && _scrollController.hasClients && _savedScrollOffset > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          final maxScroll = _scrollController.position.maxScrollExtent;
          _scrollController.jumpTo(_savedScrollOffset.clamp(0.0, maxScroll));
        }
      });
    }
  }

  Widget _buildLiquidBackground(bool isDarkMode) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? const [
                          Color(0xff090f1d),
                          Color(0xff131f33),
                          Color(0xff0b1324),
                        ]
                      : const [
                          Color(0xffe4ecf7),
                          Color(0xffd2e2f6),
                          Color(0xffeaf2fc),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Positioned(
              top: -70,
              left: -60,
              child: Container(
                width: 290,
                height: 290,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      primaryColor.withOpacity(isDarkMode ? 0.42 : 0.34),
                      primaryColor.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 165,
              right: -85,
              child: Container(
                width: 270,
                height: 270,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accentGold.withOpacity(isDarkMode ? 0.24 : 0.28),
                      accentGold.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -50,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xff38bdf8)
                          .withOpacity(isDarkMode ? 0.16 : 0.22),
                      const Color(0xff38bdf8).withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: const SizedBox.expand(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAbsentAlertSection(bool isDarkMode, String cycleId) {
    return StreamBuilder<QuerySnapshot>(
      stream: _getAbsentAlertStream(cycleId),
      builder: (context, snapshot) {
        if (snapshot.hasError ||
            !snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return const SizedBox();
        }

        final alertStudents = snapshot.data!.docs;

        return Padding(
          padding: const EdgeInsets.fromLTRB(15, 6, 15, 4),
          child: _LiquidGlassBox(
            isDarkMode: isDarkMode,
            radius: 18,
            tintColor: isDarkMode
                ? Colors.redAccent.withOpacity(0.14)
                : Colors.red.shade50.withOpacity(0.75),
            borderColor: Colors.redAccent.withOpacity(0.38),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.gpp_maybe_rounded,
                      color: Colors.redAccent.shade200, size: 19),
                ),
                const SizedBox(width: 8),
                Text(
                  "المنقطعين (${alertStudents.length}):",
                  style: TextStyle(
                      color: isDarkMode
                          ? Colors.red.shade300
                          : Colors.red.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.5,
                      fontFamily: 'Cairo'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: alertStudents.length,
                      itemBuilder: (context, idx) {
                        final sData =
                            alertStudents[idx].data() as Map<String, dynamic>;
                        final String sName = sData['name'] ?? 'طالب';
                        final int count = sData['consecutiveAbsences'] ?? 0;
                        final String pPhone = sData['parentPhone'] ?? '';

                        return Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: isDarkMode
                                      ? const Color(0xff1e293b)
                                      : Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20)),
                                  title: Text("متابعة غياب: $sName ⚠️",
                                      style: const TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold)),
                                  content: Text(
                                      "الطالب متغيب عن الحلقة لـ $count أيام متتالية دون عذر مسجل.",
                                      style: const TextStyle(
                                          fontFamily: 'Cairo', fontSize: 13)),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text("إغلاق",
                                            style: TextStyle(
                                                fontFamily: 'Cairo',
                                                color: Colors.grey))),
                                    if (pPhone.isNotEmpty)
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green),
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          _makePhoneCall(pPhone);
                                        },
                                        icon: const Icon(Icons.phone, size: 16),
                                        label: const Text("اتصال بولي الأمر",
                                            style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontWeight: FontWeight.bold)),
                                      )
                                  ],
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: isDarkMode
                                    ? Colors.black38
                                    : Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: Colors.redAccent.withOpacity(0.35)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    sName.split(' ')[0],
                                    style: TextStyle(
                                        color: isDarkMode
                                            ? Colors.white
                                            : Colors.black87,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Cairo'),
                                  ),
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 1),
                                    decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(6)),
                                    child: Text("$countد",
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold)),
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return StreamBuilder<QuerySnapshot>(
      stream: _cycleStream,
      builder: (context, cycleSnap) {
        if (cycleSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        bool isCycleActive =
            cycleSnap.hasData && cycleSnap.data!.docs.isNotEmpty;
        final String activeCycleId =
            isCycleActive ? cycleSnap.data!.docs.first.id : widget.cycle.id;
        final String activeCycleName = isCycleActive
            ? ((cycleSnap.data!.docs.first.data()
                    as Map<String, dynamic>)['name'] ??
                'الدورة الحالية')
            : widget.cycle.name;

        if (!isCycleActive && !widget.isArchivedFromHistory) {
          return OfflineWrapper(
            child: Scaffold(
              extendBodyBehindAppBar: true,
              backgroundColor:
                  isDarkMode ? const Color(0xff090f1d) : const Color(0xffe4ecf7),
              appBar: AppBar(
                elevation: 0,
                backgroundColor: Colors.transparent,
                title: Text("قائمة الطلاب",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : primaryColor,
                        fontFamily: 'Cairo',
                        fontSize: 18)),
                centerTitle: true,
              ),
              body: Stack(
                children: [
                  _buildLiquidBackground(isDarkMode),
                  _buildClosedCycleState(isDarkMode),
                ],
              ),
            ),
          );
        }

        return OfflineWrapper(
          child: Scaffold(
            extendBodyBehindAppBar: true,
            backgroundColor:
                isDarkMode ? const Color(0xff090f1d) : const Color(0xffe4ecf7),
            appBar: AppBar(
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: Colors.transparent,
              title: Text(
                widget.isArchivedFromHistory
                    ? "أرشيف: $activeCycleName"
                    : "قائمة الطلاب",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : primaryColor,
                    fontFamily: 'Cairo',
                    fontSize: 18),
              ),
              iconTheme:
                  IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
              centerTitle: true,
              actions: [
                if (!widget.isArchivedFromHistory)
                  IconButton(
                    icon: Icon(Icons.archive_outlined,
                        color: isDarkMode ? accentGold : primaryColor),
                    tooltip: "الطلاب المتوقفين مؤقتاً",
                    onPressed: () => _internalNav(ArchivedStudentsPage(
                        cycle: widget.cycle,
                        role: widget.role,
                        uid: widget.uid)),
                  ),
                if (widget.role == "manager")
                  IconButton(
                    icon: Icon(Icons.file_download_rounded,
                        color: isDarkMode ? accentGold : primaryColor),
                    tooltip: "تصدير Excel",
                    onPressed: () =>
                        exportToExcel(activeCycleId, activeCycleName),
                  ),
              ],
            ),
            floatingActionButton: (widget.role == "manager" &&
                    !widget.isArchivedFromHistory)
                ? Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (isDarkMode ? accentGold : primaryColor)
                              .withOpacity(0.45),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        )
                      ],
                    ),
                    child: FloatingActionButton(
                      backgroundColor: isDarkMode ? accentGold : primaryColor,
                      elevation: 0,
                      onPressed: () =>
                          _internalNav(AddStudentPage(cycle: widget.cycle)),
                      child: Icon(Icons.person_add_alt_1_rounded,
                          color: isDarkMode ? Colors.black : Colors.white),
                    ),
                  )
                : null,
            body: Stack(
              children: [
                _buildLiquidBackground(isDarkMode),
                SafeArea(
                  child: Column(
                    children: [
                      if (widget.role == "manager" &&
                          !widget.isArchivedFromHistory)
                        _buildAbsentAlertSection(isDarkMode, activeCycleId),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(15, 6, 15, 6),
                        child: _LiquidGlassBox(
                          isDarkMode: isDarkMode,
                          radius: 22,
                          padding: const EdgeInsets.all(11),
                          child: Column(
                            children: [
                              ValueListenableBuilder<String>(
                                valueListenable: searchNotifier,
                                builder: (context, searchVal, _) {
                                  return TextField(
                                    controller: _searchController,
                                    style: TextStyle(
                                        color: isDarkMode
                                            ? Colors.white
                                            : Colors.black,
                                        fontFamily: 'Cairo',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.5),
                                    decoration: _glassInputDecoration(
                                        "ابحث عن اسم الطالب أو المشرف...",
                                        Icons.search_rounded,
                                        isDarkMode,
                                        hasText: searchVal.isNotEmpty),
                                    onChanged: (v) {
                                      searchNotifier.value =
                                          _normalizeArabicText(v);
                                    },
                                  );
                                },
                              ),
                              if (widget.role != "supervisor") ...[
                                const SizedBox(height: 9),
                                _buildSupervisorFilter(isDarkMode),
                              ],
                            ],
                          ),
                        ),
                      ),

                      Expanded(
                        child: StreamBuilder<QuerySnapshot>(
                          stream: _getStudentsStream(activeCycleId),
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return const Center(
                                  child: Text("حدث خطأ في تحميل البيانات",
                                      style: TextStyle(fontFamily: 'Cairo')));
                            }
                            if (!snapshot.hasData) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }

                            final allDocs = snapshot.data!.docs;

                            return ValueListenableBuilder<String>(
                              valueListenable: searchNotifier,
                              builder: (context, searchVal, _) {
                                return ValueListenableBuilder<String>(
                                  valueListenable: supervisorNotifier,
                                  builder: (context, supervisorVal, _) {
                                    var docs = allDocs.where((doc) {
                                      final data =
                                          doc.data() as Map<String, dynamic>;
                                      final studentNameNormalized =
                                          _normalizeArabicText(
                                              (data['name'] ?? '').toString());
                                      final studentSupNormalized =
                                          _normalizeArabicText(
                                              (data['supervisorName'] ??
                                                      data['supervisor'] ??
                                                      '')
                                                  .toString());
                                      final studentSerial =
                                          (data['serial'] ?? '').toString();

                                      // البحث النصي يطابق اسم الطالب أو اسم المشرف أو الرقم التسلسلي
                                      final textMatches = searchVal.isEmpty ||
                                          studentNameNormalized
                                              .contains(searchVal) ||
                                          studentSupNormalized
                                              .contains(searchVal) ||
                                          studentSerial.contains(searchVal);

                                      bool supervisorMatches = true;
                                      if (supervisorVal.isNotEmpty) {
                                        final selectedSupervisorClean =
                                            _normalizeArabicText(supervisorVal);
                                        supervisorMatches =
                                            (studentSupNormalized ==
                                                selectedSupervisorClean);
                                      }
                                      return textMatches && supervisorMatches;
                                    }).toList();

                                    docs.sort((a, b) {
                                      final aData =
                                          a.data() as Map<String, dynamic>;
                                      final bData =
                                          b.data() as Map<String, dynamic>;
                                      int sA = int.tryParse(
                                              aData['serial']?.toString() ??
                                                  '0') ??
                                          0;
                                      int sB = int.tryParse(
                                              bData['serial']?.toString() ??
                                                  '0') ??
                                          0;
                                      return sA.compareTo(sB);
                                    });

                                    if (docs.isEmpty) {
                                      return _buildEmptyState(isDarkMode);
                                    }

                                    return Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 20, vertical: 4),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "الطلاب المعروضون: ${docs.length}",
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.bold,
                                                  color: isDarkMode
                                                      ? Colors.white60
                                                      : primaryColor
                                                          .withOpacity(0.8),
                                                ),
                                              ),
                                              if (supervisorVal.isNotEmpty)
                                                InkWell(
                                                  onTap: () =>
                                                      supervisorNotifier.value =
                                                          '',
                                                  child: Row(
                                                    children: [
                                                      Text(
                                                        "المشرف: $supervisorVal",
                                                        style: TextStyle(
                                                          fontFamily: 'Cairo',
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: isDarkMode
                                                              ? accentGold
                                                              : primaryColor,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Icon(Icons.close_rounded,
                                                          size: 14,
                                                          color: isDarkMode
                                                              ? accentGold
                                                              : primaryColor),
                                                    ],
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: ListView.builder(
                                            key: PageStorageKey<String>(
                                                'students_list_$activeCycleId'),
                                            controller: _scrollController,
                                            physics:
                                                const BouncingScrollPhysics(
                                              parent:
                                                  AlwaysScrollableScrollPhysics(),
                                            ),
                                            cacheExtent: 500,
                                            padding: const EdgeInsets.only(
                                                left: 15,
                                                right: 15,
                                                top: 4,
                                                bottom: 85),
                                            itemCount: docs.length,
                                            itemBuilder: (context, index) {
                                              return _buildStudentCard(context,
                                                  docs[index], isDarkMode);
                                            },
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
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  InputDecoration _glassInputDecoration(
      String hint, IconData icon, bool isDarkMode,
      {bool hasText = false}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
          color: isDarkMode ? Colors.white54 : Colors.black45,
          fontFamily: 'Cairo',
          fontSize: 13),
      prefixIcon:
          Icon(icon, color: isDarkMode ? accentGold : primaryColor, size: 20),
      suffixIcon: hasText
          ? IconButton(
              icon: Icon(Icons.cancel_rounded,
                  color: isDarkMode ? accentGold : primaryColor, size: 20),
              onPressed: () {
                _searchController.clear();
                searchNotifier.value = '';
              },
            )
          : null,
      filled: true,
      fillColor: isDarkMode
          ? Colors.black.withOpacity(0.26)
          : Colors.white.withOpacity(0.65),
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.12)
                  : Colors.white.withOpacity(0.9),
              width: 1)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
              color: isDarkMode ? accentGold : primaryColor, width: 1.5)),
    );
  }

  Color _getPulseRingColor(String pulse, bool isDarkMode) {
    switch (pulse) {
      case 'green':
        return Colors.greenAccent.shade400;
      case 'yellow':
        return Colors.amber;
      case 'blue':
        return Colors.lightBlueAccent;
      default:
        return isDarkMode
            ? Colors.white.withOpacity(0.22)
            : primaryColor.withOpacity(0.25);
    }
  }

  Widget _buildStudentCard(
      BuildContext context, DocumentSnapshot doc, bool isDarkMode) {
    final data = doc.data() as Map<String, dynamic>;
    final String imageUrl = data['imageUrl'] ?? '';
    final String studentName = data['name'] ?? 'بدون اسم';
    final String serial = data['serial']?.toString() ?? '---';
    final String nationality = data['nationality'] ?? 'سوري';
    final String livePulse = data['livePulse'] ?? 'none';

    final String grade = data['grade'] ??
        data['schoolGrade'] ??
        data['classLevel'] ??
        data['studyLevel'] ??
        'غير مسجل';
    final String supervisorName =
        (data['supervisorName'] ?? '').toString().trim();
    final String firstLetter =
        studentName.isNotEmpty ? studentName.trim().substring(0, 1) : "?";
    final Color ringColor = _getPulseRingColor(livePulse, isDarkMode);

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _LiquidGlassBox(
          isDarkMode: isDarkMode,
          radius: 24,
          borderColor:
              livePulse != 'none' ? ringColor.withOpacity(0.55) : null,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onLongPress: () {
              if (!widget.isArchivedFromHistory) {
                _showArchiveDialog(context, doc.id, studentName, isDarkMode);
              }
            },
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 14, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (imageUrl.isNotEmpty) {
                            _internalNav(
                              Scaffold(
                                backgroundColor: Colors.black.withOpacity(0.92),
                                appBar: AppBar(
                                    backgroundColor: Colors.transparent,
                                    elevation: 0,
                                    iconTheme: const IconThemeData(
                                        color: Colors.white)),
                                body: Center(
                                  child: Hero(
                                    tag: 'avatar_${doc.id}',
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(18),
                                      child: CachedNetworkImage(
                                          imageUrl: imageUrl,
                                          width:
                                              MediaQuery.of(context).size.width,
                                          fit: BoxFit.contain),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                        child: Hero(
                          tag: 'avatar_${doc.id}',
                          child: Container(
                            width: 52,
                            height: 52,
                            padding: const EdgeInsets.all(2.3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  ringColor,
                                  ringColor.withOpacity(0.35),
                                ],
                              ),
                              boxShadow: livePulse != 'none'
                                  ? [
                                      BoxShadow(
                                        color: ringColor.withOpacity(0.35),
                                        blurRadius: 10,
                                      )
                                    ]
                                  : [],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                color: isDarkMode
                                    ? const Color(0xff162235)
                                    : Colors.white,
                                child: imageUrl.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: imageUrl,
                                        fit: BoxFit.cover,
                                        memCacheWidth: 140,
                                        memCacheHeight: 140,
                                        placeholder: (c, u) => Center(
                                          child: Text(
                                            firstLetter,
                                            style: TextStyle(
                                                color: isDarkMode
                                                    ? accentGold
                                                    : primaryColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                                fontFamily: 'Cairo'),
                                          ),
                                        ),
                                        errorWidget: (c, u, e) => Center(
                                          child: Text(
                                            firstLetter,
                                            style: TextStyle(
                                                color: isDarkMode
                                                    ? accentGold
                                                    : primaryColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                                fontFamily: 'Cairo'),
                                          ),
                                        ),
                                      )
                                    : Center(
                                        child: Text(
                                          firstLetter,
                                          style: TextStyle(
                                              color: isDarkMode
                                                  ? accentGold
                                                  : primaryColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                              fontFamily: 'Cairo'),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 11),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _getNationalityFlag(nationality),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    studentName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: isDarkMode
                                          ? Colors.white
                                          : primaryColor,
                                      fontFamily: 'Cairo',
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 5,
                              runSpacing: 5,
                              children: [
                                _buildGlassChip(
                                  icon: Icons.tag_rounded,
                                  text: "رقم: $serial",
                                  color: isDarkMode
                                      ? Colors.white70
                                      : Colors.grey.shade700,
                                  isDarkMode: isDarkMode,
                                ),
                                _buildGlassChip(
                                  icon: Icons.school_rounded,
                                  text: grade,
                                  color: isDarkMode
                                      ? Colors.lightBlueAccent
                                      : Colors.blue.shade700,
                                  isDarkMode: isDarkMode,
                                ),
                                _buildGlassChip(
                                  icon: Icons.person_outline_rounded,
                                  text: supervisorName.isEmpty
                                      ? "غير موزع"
                                      : supervisorName,
                                  color: supervisorName.isEmpty
                                      ? Colors.orangeAccent
                                      : (isDarkMode
                                          ? accentGold
                                          : primaryColor),
                                  isDarkMode: isDarkMode,
                                  isBold: true,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      if (widget.isArchivedFromHistory)
                        Icon(Icons.archive_outlined,
                            color: isDarkMode ? Colors.white54 : Colors.grey,
                            size: 22)
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPulseDot(
                                livePulse, doc.id, studentName, isDarkMode),
                            const SizedBox(width: 3),
                            _buildMiniGlassIconBtn(
                              icon: Icons.edit_note_rounded,
                              color: isDarkMode ? accentGold : primaryColor,
                              tooltip: "تعديل بيانات الطالب",
                              isDarkMode: isDarkMode,
                              onTap: () =>
                                  _internalNav(EditStudentPage(student: doc)),
                            ),
                            if (widget.role == "manager") ...[
                              const SizedBox(width: 4),
                              _buildMiniGlassIconBtn(
                                icon: Icons.delete_outline_rounded,
                                color: Colors.redAccent,
                                tooltip: "حذف الطالب",
                                isDarkMode: isDarkMode,
                                onTap: () => _showDeleteStudentDialog(
                                    context, doc.id, studentName, isDarkMode),
                              ),
                            ],
                          ],
                        ),
                    ],
                  ),
                ),

                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDarkMode
                          ? [
                              Colors.white.withOpacity(0.04),
                              Colors.black.withOpacity(0.18),
                            ]
                          : [
                              Colors.white.withOpacity(0.45),
                              primaryColor.withOpacity(0.04),
                            ],
                    ),
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(23)),
                    border: Border(
                      top: BorderSide(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.09)
                            : Colors.white.withOpacity(0.85),
                        width: 1,
                      ),
                    ),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  child: Row(
                    children: [
                      if (!widget.isArchivedFromHistory) ...[
                        Expanded(
                          child: _buildActionButton(
                            Icons.add_task_rounded,
                            "جلسة جديدة",
                            isDarkMode
                                ? Colors.greenAccent.shade400
                                : Colors.green.shade700,
                            isDarkMode,
                            () => _internalNav(
                              AddSessionPage(
                                  studentId: doc.id,
                                  studentName: data['name'] ?? ''),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: _buildActionButton(
                          widget.isArchivedFromHistory
                              ? Icons.folder_open_rounded
                              : Icons.history_rounded,
                          widget.isArchivedFromHistory
                              ? "استعراض السجل القديم"
                              : "السجل",
                          isDarkMode
                              ? Colors.lightBlueAccent
                              : Colors.blue.shade700,
                          isDarkMode,
                          () => _internalNav(
                            StudentSessionsPage(
                              studentId: doc.id,
                              studentName: data['name'] ?? '',
                              role: widget.isArchivedFromHistory
                                  ? "readonly"
                                  : widget.role,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniGlassIconBtn({
    required IconData icon,
    required Color color,
    required String tooltip,
    required bool isDarkMode,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withOpacity(isDarkMode ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, color: color, size: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassChip({
    required IconData icon,
    required String text,
    required Color color,
    required bool isDarkMode,
    bool isBold = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(isDarkMode ? 0.15 : 0.09),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withOpacity(0.28), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontFamily: 'Cairo',
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulseDot(String currentPulse, String studentId,
      String studentName, bool isDarkMode) {
    Color dotColor;
    switch (currentPulse) {
      case 'green':
        dotColor = Colors.greenAccent.shade400;
        break;
      case 'yellow':
        dotColor = Colors.amber;
        break;
      case 'blue':
        dotColor = Colors.lightBlueAccent;
        break;
      default:
        dotColor = isDarkMode ? Colors.white38 : Colors.black38;
    }

    return PopupMenuButton<String>(
      tooltip: 'تغيير الحالة المباشرة',
      color: isDarkMode ? const Color(0xff1e293b) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      offset: const Offset(0, 40),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: dotColor.withOpacity(0.18),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: dotColor.withOpacity(0.35), width: 0.8),
        ),
        child: Icon(Icons.circle, color: dotColor, size: 12),
      ),
      onSelected: (String newValue) {
        _updateStudentLiveStatus(studentId, newValue, studentName);
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
            value: 'green',
            child: _buildPulseOption(Icons.circle,
                Colors.greenAccent.shade400, "جاري التسميع الآن")),
        PopupMenuItem<String>(
            value: 'yellow',
            child: _buildPulseOption(
                Icons.circle, Colors.amber, "يراجع بانتظار التسميع")),
        PopupMenuItem<String>(
            value: 'blue',
            child: _buildPulseOption(Icons.circle, Colors.lightBlueAccent,
                "أتم التسميع (انصراف)")),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
            value: 'none',
            child: _buildPulseOption(
                Icons.cancel, Colors.grey, "غير متواجد / إطفاء الحالة")),
      ],
    );
  }

  Widget _buildPulseOption(IconData icon, Color color, String label) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color,
      bool isDarkMode, VoidCallback onTap) {
    return Material(
      color: color.withOpacity(isDarkMode ? 0.16 : 0.1),
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: color.withOpacity(0.28), width: 0.8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    fontFamily: 'Cairo'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupervisorFilter(bool isDarkMode) {
    return StreamBuilder<QuerySnapshot>(
      stream: _supervisorsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final supervisors = snapshot.data!.docs;
        if (supervisors.isEmpty) return const SizedBox();

        final List<String> supervisorNames = [];
        for (var sup in supervisors) {
          final supMap = sup.data() as Map<String, dynamic>;
          final String sName =
              (supMap['name'] ?? supMap['email'] ?? '').toString().trim();
          if (sName.isNotEmpty && !supervisorNames.contains(sName)) {
            supervisorNames.add(sName);
          }
        }

        return ValueListenableBuilder<String>(
          valueListenable: supervisorNotifier,
          builder: (context, currentSupervisor, _) {
            final String? validValue =
                supervisorNames.contains(currentSupervisor)
                    ? currentSupervisor
                    : null;

            return DropdownButtonFormField<String>(
              value: validValue,
              isExpanded: true,
              hint: Text("فلترة بحسب المشرف...",
                  style: TextStyle(
                      color: isDarkMode ? Colors.white60 : Colors.black54,
                      fontSize: 13,
                      fontFamily: 'Cairo')),
              dropdownColor:
                  isDarkMode ? const Color(0xff1e293b) : Colors.white,
              style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                  fontSize: 13),
              decoration:
                  _glassInputDecoration("", Icons.filter_list_rounded, isDarkMode),
              items: [
                const DropdownMenuItem<String>(
                    value: '',
                    child: Text("كل المشرفين",
                        style: TextStyle(fontFamily: 'Cairo'))),
                ...supervisorNames.map((sName) {
                  return DropdownMenuItem<String>(
                      value: sName,
                      child:
                          Text(sName, style: const TextStyle(fontFamily: 'Cairo')));
                }),
              ],
              onChanged: (v) => supervisorNotifier.value = v ?? '',
            );
          },
        );
      },
    );
  }

  Widget _buildClosedCycleState(bool isDarkMode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: _LiquidGlassBox(
          isDarkMode: isDarkMode,
          radius: 24,
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.event_busy_rounded,
                  size: 80,
                  color: isDarkMode
                      ? accentGold.withOpacity(0.6)
                      : primaryColor.withOpacity(0.4)),
              const SizedBox(height: 15),
              Text(
                "لا توجد دورة نشطة حالياً 🚫",
                style: TextStyle(
                    color: isDarkMode ? Colors.white : primaryColor,
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                "تم إغلاق الدورة السابقة، يرجى فتح دورة جديدة لفتح قائمة الطلاب وإدخال البيانات.",
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: isDarkMode ? Colors.white60 : Colors.grey[700],
                    fontFamily: 'Cairo',
                    fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: _LiquidGlassBox(
          isDarkMode: isDarkMode,
          radius: 24,
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_search_rounded,
                  size: 80,
                  color: isDarkMode
                      ? accentGold.withOpacity(0.6)
                      : primaryColor.withOpacity(0.4)),
              const SizedBox(height: 15),
              Text("لم نجد أي طلاب يطابقون بحثك",
                  style: TextStyle(
                      color: isDarkMode ? Colors.white60 : Colors.grey[700],
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassBox extends StatelessWidget {
  final Widget child;
  final bool isDarkMode;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? tintColor;
  final Color? borderColor;

  const _LiquidGlassBox({
    required this.child,
    required this.isDarkMode,
    this.radius = 22,
    this.padding = EdgeInsets.zero,
    this.tintColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color effectiveBorder = borderColor ??
        (isDarkMode
            ? Colors.white.withOpacity(0.18)
            : Colors.white.withOpacity(0.95));

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.0, 0.45, 1.0],
          colors: tintColor != null
              ? [tintColor!, tintColor!.withOpacity(0.75), tintColor!]
              : (isDarkMode
                  ? [
                      const Color(0xff23324a).withOpacity(0.76),
                      const Color(0xff172236).withOpacity(0.66),
                      const Color(0xff0f172a).withOpacity(0.74),
                    ]
                  : [
                      Colors.white.withOpacity(0.86),
                      Colors.white.withOpacity(0.62),
                      Colors.white.withOpacity(0.76),
                    ]),
        ),
        border: Border.all(color: effectiveBorder, width: 1.3),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.28)
                : const Color(0xff425c75).withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 16,
            right: 16,
            height: 1.4,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.0),
                      Colors.white.withOpacity(isDarkMode ? 0.32 : 0.95),
                      Colors.white.withOpacity(0.0),
                    ],
                  ),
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
    );
  }
}

class ArchivedStudentsPage extends StatelessWidget {
  final CycleModel cycle;
  final String role;
  final String uid;

  const ArchivedStudentsPage({
    super.key,
    required this.cycle,
    required this.role,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;
    final Color primaryColor = const Color(0xff425c75);
    final Color accentGold = const Color(0xffd4af37);

    Query query = FirebaseFirestore.instance
        .collection('students')
        .where('cycleId', isEqualTo: cycle.id)
        .where('archived', isEqualTo: true);

    if (role == "supervisor") {
      query = query.where('supervisorId', isEqualTo: uid);
    }

    return OfflineWrapper(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor:
            isDarkMode ? const Color(0xff090f1d) : const Color(0xffe4ecf7),
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
          title: StreamBuilder<QuerySnapshot>(
            stream: query.snapshots(),
            builder: (context, snapshot) {
              int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
              return Text(
                "الطلاب المتوقفين (الأرشيف) ($count)",
                style: TextStyle(
                  color: isDarkMode ? Colors.white : primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  fontFamily: 'Cairo',
                ),
              );
            },
          ),
          iconTheme:
              IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            IgnorePointer(
              child: RepaintBoundary(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDarkMode
                              ? const [
                                  Color(0xff090f1d),
                                  Color(0xff131f33),
                                  Color(0xff0b1324),
                                ]
                              : const [
                                  Color(0xffe4ecf7),
                                  Color(0xffd2e2f6),
                                  Color(0xffeaf2fc),
                                ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    Positioned(
                      top: -60,
                      left: -60,
                      child: Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              primaryColor.withOpacity(isDarkMode ? 0.35 : 0.28),
                              primaryColor.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 180,
                      right: -80,
                      child: Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              accentGold.withOpacity(isDarkMode ? 0.2 : 0.24),
                              accentGold.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: const SizedBox.expand(),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: StreamBuilder<QuerySnapshot>(
                stream: query.snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.archive_outlined,
                              size: 80,
                              color: isDarkMode
                                  ? Colors.white24
                                  : primaryColor.withOpacity(0.3)),
                          const SizedBox(height: 15),
                          Text(
                            "لا يوجد طلاب متوقفين حالياً",
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode
                                  ? Colors.white54
                                  : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final archivedStudents = snapshot.data!.docs;

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 10),
                    itemCount: archivedStudents.length,
                    itemBuilder: (context, index) {
                      final student = archivedStudents[index];
                      final data = student.data() as Map<String, dynamic>;
                      final String studentName = data['name'] ?? 'بدون اسم';
                      final String supervisorName =
                          data['supervisorName'] ?? data['supervisor'] ?? '';
                      final int studentNumber = index + 1;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _LiquidGlassBox(
                          isDarkMode: isDarkMode,
                          radius: 20,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            leading: IconButton(
                              icon: const Icon(
                                  Icons.settings_backup_restore_rounded,
                                  color: Colors.greenAccent),
                              tooltip: "استرجاع الطالب",
                              onPressed: () => _showRestoreDialog(
                                  context,
                                  student.id,
                                  studentName,
                                  isDarkMode,
                                  accentGold),
                            ),
                            title: Text(
                              studentName,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isDarkMode ? Colors.white : primaryColor,
                                fontFamily: 'Cairo',
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (supervisorName.isNotEmpty)
                                  Text(
                                    "المشرف: $supervisorName",
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDarkMode
                                          ? Colors.white60
                                          : Colors.black54,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                Text(
                                  "(ضغط مطول للاسترجاع)",
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDarkMode
                                        ? Colors.white38
                                        : Colors.black38,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ],
                            ),
                            trailing: Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.2),
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.orangeAccent, width: 1.5),
                              ),
                              child: Text(
                                "#$studentNumber",
                                style: const TextStyle(
                                  color: Colors.orangeAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ),
                            onLongPress: () => _showRestoreDialog(
                                context,
                                student.id,
                                studentName,
                                isDarkMode,
                                accentGold),
                          ),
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

  void _showRestoreDialog(BuildContext context, String studentId,
      String studentName, bool isDarkMode, Color accentGold) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xff1e293b) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.restore_rounded, color: Colors.green, size: 28),
            const SizedBox(width: 10),
            Text(
              "استرجاع الطالب",
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isDarkMode ? Colors.white : Colors.black87),
            ),
          ],
        ),
        content: Text(
          "هل تريد إرجاع الطالب ($studentName) إلى القائمة النشطة واستئناف دوامه؟",
          style: TextStyle(
              fontFamily: 'Cairo',
              color: isDarkMode ? Colors.white70 : Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("إلغاء",
                style: TextStyle(
                    color: Colors.grey,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              Navigator.pop(dialogContext);
              await FirebaseFirestore.instance
                  .collection('students')
                  .doc(studentId)
                  .set({'archived': false, 'isArchived': false},
                      SetOptions(merge: true));
              if (context.mounted) {
                GlassToast.show(
                  context,
                  title: "تم الاسترجاع",
                  message: "عاد الطالب للقائمة النشطة بنجاح",
                  icon: Icons.check_circle_outline_rounded,
                  color: Colors.greenAccent,
                );
              }
            },
            child: const Text("استرجاع",
                style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Colors.white,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}