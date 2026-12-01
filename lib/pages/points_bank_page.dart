import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../services/theme_provider.dart';
import '../services/cycle_service.dart';
import '../services/notification_service.dart';
import '../services/cloudinary_helper.dart';
import '../models/cycle_model.dart';
import '../widgets/offline_wrapper.dart';

class PointsBankPage extends StatefulWidget {
  const PointsBankPage({super.key});

  @override
  State<PointsBankPage> createState() => _PointsBankPageState();
}

class _PointsBankPageState extends State<PointsBankPage>
    with SingleTickerProviderStateMixin {
  final Color primaryColor = const Color(0xff425c75);
  final Color accentGold = const Color(0xffd4af37);

  late TabController _tabController;
  CycleModel? currentCycle;
  bool isLoadingCycle = true;

  // 🔍 تحكم ومتابعة البحث
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  // 🎟️ فلتر حالة بطاقات QR: 'all' | 'unused' | 'used'
  String _qrFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadCycle();
  }

  Future<void> _loadCycle() async {
    final cycle = await CycleService().getCurrentCycle();
    if (mounted) {
      setState(() {
        currentCycle = cycle;
        isLoadingCycle = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // 🔮 إشعار السائل الزجاجي الانزلاقي العائم
  void _showTopPremiumToast({
    required String message,
    required IconData icon,
    required Color statusColor,
    required bool isDark,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 15,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: -100.0, end: 0.0),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, value),
                child: Opacity(
                  opacity: ((value + 100) / 100).clamp(0.0, 1.0),
                  child: child,
                ),
              );
            },
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xff1e293b).withOpacity(0.85)
                          : Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: statusColor.withOpacity(0.4), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color:
                              Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: statusColor, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            message,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: isDark ? Colors.white : primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 3), () {
      if (overlayEntry.mounted) overlayEntry.remove();
    });
  }

  // 🚀 1. نافذة إضافة النقاط للطالب
  void _showAddPointsDialog(String studentId, String studentName, bool isDark) {
    final TextEditingController pointsController = TextEditingController();
    final TextEditingController reasonController = TextEditingController();
    bool isAdding = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark
                  ? const Color(0xff1e293b).withOpacity(0.95)
                  : Colors.white.withOpacity(0.95),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                    color: isDark ? Colors.white24 : Colors.white, width: 1.5),
              ),
              title: Row(
                children: [
                  const Text("💎", style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "إضافة نقاط لـ $studentName",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: pointsController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      labelText: "عدد النقاط المكتسبة",
                      prefixIcon:
                          Icon(Icons.add_circle_outline, color: accentGold),
                      filled: true,
                      fillColor:
                          isDark ? Colors.black26 : Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: reasonController,
                    maxLines: 2,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      labelText: "سبب الحصول على النقاط",
                      hintText: "مثال: الإجابة على سؤال الدرس، الفوز بالمسابقة...",
                      filled: true,
                      fillColor:
                          isDark ? Colors.black26 : Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                if (isAdding)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "إلغاء",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentGold,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      int pts = int.tryParse(pointsController.text.trim()) ?? 0;
                      String reason = reasonController.text.trim();

                      if (pts <= 0 || reason.isEmpty) {
                        _showTopPremiumToast(
                          message: "يرجى إدخال عدد النقاط والسبب الفعلي!",
                          icon: Icons.warning_amber_rounded,
                          statusColor: Colors.orangeAccent,
                          isDark: isDark,
                        );
                        return;
                      }

                      setDialogState(() => isAdding = true);
                      try {
                        String currentUid =
                            FirebaseAuth.instance.currentUser?.uid ?? '';

                        await FirebaseFirestore.instance
                            .collection('students')
                            .doc(studentId)
                            .update({'points': FieldValue.increment(pts)});

                        await FirebaseFirestore.instance
                            .collection('points_history')
                            .add({
                          'studentId': studentId,
                          'pointsAdded': pts,
                          'reason': reason,
                          'cycleId': currentCycle?.id ?? '',
                          'timestamp': FieldValue.serverTimestamp(),
                          'addedBy': currentUid,
                        });

                        NotificationService.sendAndSaveNotification(
                          studentId: studentId,
                          title: "💎 كفو يا بطل! نقاط جديدة",
                          body:
                              "حصلت للتو على $pts نقطة إضافية. السبب: $reason",
                          type: "points_added",
                          context: context,
                        ).catchError((e) => debugPrint("فشل الإشعار: $e"));

                        if (!mounted) return;
                        Navigator.pop(context);

                        _showTopPremiumToast(
                          message:
                              "تمت إضافة النقاط بنجاح وإشعار المحفظة الرقمية للطالب 💎",
                          icon: Icons.check_circle_rounded,
                          statusColor: Colors.green.shade600,
                          isDark: isDark,
                        );
                      } catch (e) {
                        setDialogState(() => isAdding = false);
                        _showTopPremiumToast(
                          message: "حدث خطأ غير متوقع: $e",
                          icon: Icons.error_outline_rounded,
                          statusColor: Colors.redAccent,
                          isDark: isDark,
                        );
                      }
                    },
                    child: const Text(
                      "حفظ وإشعار الطالب",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ]
              ],
            );
          },
        );
      },
    );
  }

  // ⚠️ نافذة سحب / خصم نقاط من الطالب بسبب مخالفة أو شغب وإشعاره فوراً
  void _showDeductPointsDialog(
      String studentId, String studentName, int currentPoints, bool isDark) {
    final TextEditingController pointsController = TextEditingController();
    final TextEditingController reasonController = TextEditingController();
    bool isDeducting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark
                  ? const Color(0xff1e293b).withOpacity(0.95)
                  : Colors.white.withOpacity(0.95),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                    color: Colors.redAccent.withOpacity(0.45), width: 1.5),
              ),
              title: Row(
                children: [
                  const Icon(Icons.remove_circle_rounded,
                      color: Colors.redAccent, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "خصم نقاط من $studentName",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "الرصيد الحالي للطالب: $currentPoints نقطة",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white60 : Colors.grey.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: pointsController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      labelText: "عدد النقاط المسحوبة",
                      prefixIcon: const Icon(Icons.remove_circle_outline,
                          color: Colors.redAccent),
                      filled: true,
                      fillColor:
                          isDark ? Colors.black26 : Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: reasonController,
                    maxLines: 2,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      labelText: "سبب سحب النقاط",
                      hintText: "مثال: إثارة الفوضى، عدم الالتزام بالهدوء...",
                      filled: true,
                      fillColor:
                          isDark ? Colors.black26 : Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                if (isDeducting)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "إلغاء",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      int pts = int.tryParse(pointsController.text.trim()) ?? 0;
                      String reason = reasonController.text.trim();

                      if (pts <= 0 || reason.isEmpty) {
                        _showTopPremiumToast(
                          message: "يرجى إدخال عدد النقاط المسحوبة والسبب!",
                          icon: Icons.warning_amber_rounded,
                          statusColor: Colors.orangeAccent,
                          isDark: isDark,
                        );
                        return;
                      }

                      if (pts > currentPoints) {
                        _showTopPremiumToast(
                          message:
                              "لا يمكن سحب نقاط أكثر من رصيد الطالب ($currentPoints نقطة)!",
                          icon: Icons.block_rounded,
                          statusColor: Colors.redAccent,
                          isDark: isDark,
                        );
                        return;
                      }

                      setDialogState(() => isDeducting = true);
                      try {
                        String currentUid =
                            FirebaseAuth.instance.currentUser?.uid ?? '';

                        await FirebaseFirestore.instance
                            .collection('students')
                            .doc(studentId)
                            .update({'points': FieldValue.increment(-pts)});

                        await FirebaseFirestore.instance
                            .collection('points_history')
                            .add({
                          'studentId': studentId,
                          'pointsAdded': -pts,
                          'reason': 'خصم نقاط: $reason ⚠️',
                          'cycleId': currentCycle?.id ?? '',
                          'timestamp': FieldValue.serverTimestamp(),
                          'addedBy': currentUid,
                        });

                        NotificationService.sendAndSaveNotification(
                          studentId: studentId,
                          title: "⚠️ تنبيه: تم سحب نقاط من رصيدك",
                          body:
                              "تم خصم $pts نقطة من رصيدك. السبب: $reason. نأمل منك الالتزام يا بطل!",
                          type: "points_deducted",
                          context: context,
                        ).catchError((e) => debugPrint("فشل الإشعار: $e"));

                        if (!mounted) return;
                        Navigator.pop(context);

                        _showTopPremiumToast(
                          message:
                              "تم سحب $pts نقطة وإرسال تنبيه فوري للطالب ⚠️",
                          icon: Icons.check_circle_rounded,
                          statusColor: Colors.redAccent,
                          isDark: isDark,
                        );
                      } catch (e) {
                        setDialogState(() => isDeducting = false);
                        _showTopPremiumToast(
                          message: "حدث خطأ غير متوقع: $e",
                          icon: Icons.error_outline_rounded,
                          statusColor: Colors.redAccent,
                          isDark: isDark,
                        );
                      }
                    },
                    child: const Text(
                      "سحب وإشعار الطالب",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ]
              ],
            );
          },
        );
      },
    );
  }

  // 🚀 2. نافذة عرض سجل نقاط الطالب + إمكانية إزالة نقاط أُضيفت بالخطأ
  void _showPointsHistory(String studentId, String studentName, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.72,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xff1e293b).withOpacity(0.92)
                    : Colors.white.withOpacity(0.92),
                border: Border(
                  top: BorderSide(
                    color: isDark ? Colors.white24 : Colors.white,
                    width: 1.5,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    "📜 سجل نقاط: $studentName",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : primaryColor,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  Text(
                    "يمكنك حذف أي عملية إضافة تمت بالخطأ لتصحيح رصيد الطالب",
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white54 : Colors.grey.shade600,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const Divider(),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('points_history')
                          .where('studentId', isEqualTo: studentId)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Center(
                            child: Text(
                              "لا يوجد سجل نقاط حتى الآن",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                color: isDark ? Colors.white54 : Colors.grey,
                              ),
                            ),
                          );
                        }

                        var docs =
                            List<QueryDocumentSnapshot>.from(snapshot.data!.docs);
                        docs.sort((a, b) {
                          var tA = (a.data() as Map)['timestamp'] as Timestamp?;
                          var tB = (b.data() as Map)['timestamp'] as Timestamp?;
                          if (tA == null) return 1;
                          if (tB == null) return -1;
                          return tB.compareTo(tA);
                        });

                        return ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            var doc = docs[index];
                            var data = doc.data() as Map<String, dynamic>;
                            int pts = (data['pointsAdded'] ?? 0).toInt();
                            String reason = data['reason'] ?? '';
                            Timestamp? ts = data['timestamp'];
                            String dateStr = ts != null
                                ? "${ts.toDate().year}-${ts.toDate().month}-${ts.toDate().day}"
                                : "الآن";

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withOpacity(0.05)
                                    : Colors.white.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: isDark ? Colors.white12 : Colors.white,
                                ),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: (pts > 0
                                          ? accentGold
                                          : Colors.redAccent)
                                      .withOpacity(0.2),
                                  child: Text(
                                    pts > 0 ? "+$pts" : "$pts",
                                    style: TextStyle(
                                      color: pts > 0
                                          ? accentGold
                                          : Colors.redAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  reason,
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold,
                                    color:
                                        isDark ? Colors.white : Colors.black87,
                                    fontSize: 13.5,
                                  ),
                                ),
                                subtitle: Text(
                                  dateStr,
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    color: isDark
                                        ? Colors.white54
                                        : Colors.black54,
                                    fontSize: 11,
                                  ),
                                ),
                                trailing: pts > 0
                                    ? IconButton(
                                        tooltip: "تراجع وإزالة هذه النقاط",
                                        icon: const Icon(
                                          Icons.delete_forever_rounded,
                                          color: Colors.redAccent,
                                          size: 22,
                                        ),
                                        onPressed: () async {
                                          bool? confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (c) => AlertDialog(
                                              backgroundColor: isDark
                                                  ? const Color(0xff1e293b)
                                                  : Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                              ),
                                              title: Text(
                                                "إزالة نقاط مضافة بالخطأ ↩️",
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  color: isDark
                                                      ? Colors.white
                                                      : primaryColor,
                                                ),
                                              ),
                                              content: Text(
                                                "هل تريد إلغاء عملية (+$pts نقطة) وحذفها من سجل ورصيد الطالب $studentName؟ (لن يصل إشعار للطالب).",
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontSize: 13,
                                                  color: isDark
                                                      ? Colors.white70
                                                      : Colors.black87,
                                                ),
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(c, false),
                                                  child: const Text(
                                                    "إلغاء",
                                                    style: TextStyle(
                                                        fontFamily: 'Cairo'),
                                                  ),
                                                ),
                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.redAccent,
                                                  ),
                                                  onPressed: () =>
                                                      Navigator.pop(c, true),
                                                  child: const Text(
                                                    "إزالة وتصحيح",
                                                    style: TextStyle(
                                                      fontFamily: 'Cairo',
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (confirm == true) {
                                            final studentRef = FirebaseFirestore
                                                .instance
                                                .collection('students')
                                                .doc(studentId);
                                            final studentSnap =
                                                await studentRef.get();
                                            final int curPts = ((studentSnap
                                                            .data()
                                                        as Map<String,
                                                            dynamic>?)?['points'] ??
                                                    0)
                                                .toInt();
                                            final int newPts =
                                                (curPts - pts) < 0
                                                    ? 0
                                                    : (curPts - pts);

                                            await studentRef
                                                .update({'points': newPts});
                                            await doc.reference.delete();

                                            _showTopPremiumToast(
                                              message:
                                                  "تمت إزالة $pts نقطة وتصحيح الرصيد بنجاح ✓",
                                              icon: Icons.undo_rounded,
                                              statusColor: Colors.orangeAccent,
                                              isDark: isDark,
                                            );
                                          }
                                        },
                                      )
                                    : null,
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
          ),
        );
      },
    );
  }

  // 🚀 3. نافذة إضافة جائزة جديدة للمتجر
  void _showAddRewardDialog(bool isDark) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController pointsController = TextEditingController();
    String? imageUrl;
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark
                  ? const Color(0xff1e293b).withOpacity(0.95)
                  : Colors.white.withOpacity(0.95),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                    color: isDark ? Colors.white24 : Colors.white, width: 1.5),
              ),
              title: Row(
                children: [
                  const Text("🎁", style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Text(
                    "إضافة جائزة جديدة",
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : primaryColor,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        setDialogState(() => isSaving = true);
                        String? url =
                            await CloudinaryHelper.pickAndUploadProfileImage();
                        if (url != null) {
                          setDialogState(() => imageUrl = url);
                        }
                        setDialogState(() => isSaving = false);
                      },
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.black26
                              : Colors.white.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: accentGold, width: 1.5),
                        ),
                        child: imageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: CachedNetworkImage(
                                  imageUrl: imageUrl!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_rounded,
                                      color: accentGold, size: 30),
                                  const SizedBox(height: 5),
                                  Text(
                                    "صورة الجائزة",
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.white54
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: nameController,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        labelText: "اسم الجائزة (مثال: مضارب، ساعة...)",
                        filled: true,
                        fillColor:
                            isDark ? Colors.black26 : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: pointsController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        labelText: "سعرها بالنقاط",
                        prefixIcon: const Icon(Icons.diamond_rounded,
                            color: Colors.blueAccent),
                        filled: true,
                        fillColor:
                            isDark ? Colors.black26 : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                if (isSaving)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "إلغاء",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      int pts = int.tryParse(pointsController.text.trim()) ?? 0;
                      String name = nameController.text.trim();

                      if (pts <= 0 || name.isEmpty || imageUrl == null) {
                        _showTopPremiumToast(
                          message:
                              "يرجى ملء كافة التفاصيل وإرفاق صورة الجائزة!",
                          icon: Icons.warning_rounded,
                          statusColor: Colors.amber,
                          isDark: isDark,
                        );
                        return;
                      }

                      setDialogState(() => isSaving = true);
                      try {
                        await FirebaseFirestore.instance
                            .collection('rewards')
                            .add({
                          'name': name,
                          'pointsRequired': pts,
                          'imageUrl': imageUrl,
                          'timestamp': FieldValue.serverTimestamp(),
                        });

                        if (!mounted) return;
                        Navigator.pop(context);

                        _showTopPremiumToast(
                          message:
                              "تم تحديث الواجهة الموحدة للمتجر وإدراج الجائزة بنجاح 🎁",
                          icon: Icons.shopping_bag_rounded,
                          statusColor: accentGold,
                          isDark: isDark,
                        );
                      } catch (e) {
                        setDialogState(() => isSaving = false);
                        _showTopPremiumToast(
                          message: "تعذر الحفظ: $e",
                          icon: Icons.error_outline_rounded,
                          statusColor: Colors.redAccent,
                          isDark: isDark,
                        );
                      }
                    },
                    child: const Text(
                      "إضافة للمتجر",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ]
              ],
            );
          },
        );
      },
    );
  }

  // ✏️ نافذة تعديل جائزة موجودة في المتجر
  void _showEditRewardDialog(
    String rewardId,
    String currentName,
    int currentPoints,
    String currentImageUrl,
    bool isDark,
  ) {
    final TextEditingController nameController =
        TextEditingController(text: currentName);
    final TextEditingController pointsController =
        TextEditingController(text: currentPoints.toString());
    String imageUrl = currentImageUrl;
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark
                  ? const Color(0xff1e293b).withOpacity(0.95)
                  : Colors.white.withOpacity(0.95),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: accentGold.withOpacity(0.5), width: 1.5),
              ),
              title: Row(
                children: [
                  Icon(Icons.edit_rounded, color: accentGold, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    "تعديل الجائزة 🎁",
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : primaryColor,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        setDialogState(() => isSaving = true);
                        String? url =
                            await CloudinaryHelper.pickAndUploadProfileImage();
                        if (url != null) {
                          setDialogState(() => imageUrl = url);
                        }
                        setDialogState(() => isSaving = false);
                      },
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.black26
                                  : Colors.white.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: accentGold, width: 1.5),
                            ),
                            child: imageUrl.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: CachedNetworkImage(
                                      imageUrl: imageUrl,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Icon(Icons.card_giftcard_rounded,
                                    color: accentGold, size: 40),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: accentGold,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt_rounded,
                                color: Colors.black, size: 16),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: nameController,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        labelText: "اسم الجائزة",
                        filled: true,
                        fillColor:
                            isDark ? Colors.black26 : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: pointsController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        labelText: "سعرها بالنقاط",
                        prefixIcon: const Icon(Icons.diamond_rounded,
                            color: Colors.blueAccent),
                        filled: true,
                        fillColor:
                            isDark ? Colors.black26 : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                if (isSaving)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "إلغاء",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentGold,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      int pts = int.tryParse(pointsController.text.trim()) ?? 0;
                      String name = nameController.text.trim();

                      if (pts <= 0 || name.isEmpty) {
                        _showTopPremiumToast(
                          message: "يرجى إدخال اسم الجائزة وسعرها بشكل صحيح!",
                          icon: Icons.warning_rounded,
                          statusColor: Colors.amber,
                          isDark: isDark,
                        );
                        return;
                      }

                      setDialogState(() => isSaving = true);
                      try {
                        await FirebaseFirestore.instance
                            .collection('rewards')
                            .doc(rewardId)
                            .update({
                          'name': name,
                          'pointsRequired': pts,
                          'imageUrl': imageUrl,
                          'updatedAt': FieldValue.serverTimestamp(),
                        });

                        if (!mounted) return;
                        Navigator.pop(context);

                        _showTopPremiumToast(
                          message: "تم تعديل بيانات الجائزة بنجاح ✨",
                          icon: Icons.check_circle_rounded,
                          statusColor: Colors.green.shade600,
                          isDark: isDark,
                        );
                      } catch (e) {
                        setDialogState(() => isSaving = false);
                        _showTopPremiumToast(
                          message: "تعذر التعديل: $e",
                          icon: Icons.error_outline_rounded,
                          statusColor: Colors.redAccent,
                          isDark: isDark,
                        );
                      }
                    },
                    child: const Text(
                      "حفظ التعديلات",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ]
              ],
            );
          },
        );
      },
    );
  }

  // =========================================================================
  // 🎟️ 4. نظام توليد وطباعة بطاقات النقاط (QR Vouchers - لمرة واحدة)
  // =========================================================================

  String _generateSecureVoucherCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random.secure();
    final part1 =
        List.generate(5, (_) => chars[rnd.nextInt(chars.length)]).join();
    final part2 =
        List.generate(5, (_) => chars[rnd.nextInt(chars.length)]).join();
    return 'PTS-$part1-$part2';
  }

  void _showGenerateQrBatchDialog(bool isDark) {
    final TextEditingController countController =
        TextEditingController(text: '20');
    final TextEditingController pointsController =
        TextEditingController(text: '10');
    final TextEditingController minPointsController =
        TextEditingController(text: '5');
    final TextEditingController maxPointsController =
        TextEditingController(text: '50');
    final TextEditingController titleController =
        TextEditingController(text: 'بطاقة تميز فورية ⚡');
    bool isMystery = false;
    bool isGenerating = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark
                  ? const Color(0xff1e293b).withOpacity(0.95)
                  : Colors.white.withOpacity(0.96),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: accentGold.withOpacity(0.5), width: 1.5),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accentGold.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.qr_code_2_rounded,
                        color: accentGold, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "توليد بطاقات QR للطباعة",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: countController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        labelText: "عدد البطاقات المطلوبة (1 - 200)",
                        prefixIcon: Icon(Icons.confirmation_number_outlined,
                            color: accentGold),
                        filled: true,
                        fillColor:
                            isDark ? Colors.black26 : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: accentGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: accentGold.withOpacity(0.35)),
                      ),
                      child: SwitchListTile(
                        dense: true,
                        activeColor: accentGold,
                        title: Text(
                          "بطاقة مفاجأة / حظ عشوائية 🎁",
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : primaryColor,
                          ),
                        ),
                        subtitle: Text(
                          "تُحدَّد النقاط عشوائياً لحظة مسح الطالب ولا يعلمها أحد مسبقاً!",
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 10,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                        value: isMystery,
                        onChanged: (val) =>
                            setDialogState(() => isMystery = val),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!isMystery)
                      TextField(
                        controller: pointsController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          labelText: "قيمة النقاط الثابتة لكل كرت",
                          prefixIcon:
                              Icon(Icons.diamond_rounded, color: accentGold),
                          filled: true,
                          fillColor:
                              isDark ? Colors.black26 : Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: minPointsController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black,
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: InputDecoration(
                                labelText: "من (الحد الأدنى)",
                                hintText: "5",
                                filled: true,
                                fillColor: isDark
                                    ? Colors.black26
                                    : Colors.grey.shade100,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: maxPointsController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black,
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: InputDecoration(
                                labelText: "إلى (الحد الأقصى)",
                                hintText: "50",
                                filled: true,
                                fillColor: isDark
                                    ? Colors.black26
                                    : Colors.grey.shade100,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleController,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        labelText: "عنوان / سبب البطاقة",
                        hintText: "مثال: مكافأة حضور مبكر",
                        filled: true,
                        fillColor:
                            isDark ? Colors.black26 : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                if (isGenerating)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "إلغاء",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentGold,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.print_rounded,
                        color: Colors.black, size: 18),
                    label: const Text(
                      "توليد وتجهيز PDF",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                      ),
                    ),
                    onPressed: () async {
                      int count = int.tryParse(countController.text.trim()) ?? 0;
                      int pts = int.tryParse(pointsController.text.trim()) ?? 0;
                      int minPts =
                          int.tryParse(minPointsController.text.trim()) ?? 0;
                      int maxPts =
                          int.tryParse(maxPointsController.text.trim()) ?? 0;
                      String title = titleController.text.trim();

                      if (count <= 0 || count > 200) {
                        _showTopPremiumToast(
                          message: "يرجى إدخال عدد بطاقات صحيح (من 1 إلى 200)!",
                          icon: Icons.warning_amber_rounded,
                          statusColor: Colors.orangeAccent,
                          isDark: isDark,
                        );
                        return;
                      }

                      if (!isMystery && pts <= 0) {
                        _showTopPremiumToast(
                          message: "يرجى إدخال قيمة نقاط صحيحة!",
                          icon: Icons.warning_amber_rounded,
                          statusColor: Colors.orangeAccent,
                          isDark: isDark,
                        );
                        return;
                      }

                      if (isMystery && (minPts <= 0 || maxPts <= minPts)) {
                        _showTopPremiumToast(
                          message:
                              "في بطاقة المفاجأة يجب أن يكون (إلى) أكبر من (من)!",
                          icon: Icons.warning_amber_rounded,
                          statusColor: Colors.orangeAccent,
                          isDark: isDark,
                        );
                        return;
                      }

                      if (title.isEmpty) {
                        title = isMystery
                            ? 'بطاقة مفاجأة وحظ 🎁'
                            : 'بطاقة نقاط فورية ⚡';
                      }

                      setDialogState(() => isGenerating = true);
                      try {
                        final String batchId =
                            'BATCH_${DateTime.now().millisecondsSinceEpoch}';
                        final String currentUid =
                            FirebaseAuth.instance.currentUser?.uid ?? '';
                        final WriteBatch batch =
                            FirebaseFirestore.instance.batch();
                        final List<Map<String, dynamic>> generatedCards = [];

                        for (int i = 1; i <= count; i++) {
                          final String code = _generateSecureVoucherCode();
                          final docRef = FirebaseFirestore.instance
                              .collection('qr_vouchers')
                              .doc(code);

                          final cardData = {
                            'code': code,
                            'batchId': batchId,
                            'cardNumber': i,
                            'points': isMystery ? 0 : pts,
                            'minPoints': isMystery ? minPts : pts,
                            'maxPoints': isMystery ? maxPts : pts,
                            'reason': title,
                            'isMystery': isMystery,
                            'isUsed': false,
                            'usedByStudentId': '',
                            'usedByStudentName': '',
                            'usedAt': null,
                            'cycleId': currentCycle?.id ?? '',
                            'createdBy': currentUid,
                            'createdAt': FieldValue.serverTimestamp(),
                          };

                          batch.set(docRef, cardData);
                          generatedCards.add(cardData);
                        }

                        await batch.commit();

                        if (!mounted) return;
                        Navigator.pop(context);

                        _showTopPremiumToast(
                          message:
                              "تم توليد $count بطاقة بنجاح! جاري فتح ملف الطباعة 📄",
                          icon: Icons.check_circle_rounded,
                          statusColor: Colors.green.shade600,
                          isDark: isDark,
                        );

                        await _exportQrBatchToPdf(generatedCards);
                      } catch (e) {
                        setDialogState(() => isGenerating = false);
                        _showTopPremiumToast(
                          message: "حدث خطأ أثناء التوليد: $e",
                          icon: Icons.error_outline_rounded,
                          statusColor: Colors.redAccent,
                          isDark: isDark,
                        );
                      }
                    },
                  ),
                ]
              ],
            );
          },
        );
      },
    );
  }

  /// رسم صورة البطاقة الواحدة بدقة عالية لدعم اللغة العربية في الـ PDF بدون مشاكل خطوط
  Future<Uint8List> _renderSingleVoucherCardImage(
      Map<String, dynamic> card) async {
    const double w = 520;
    const double h = 320;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, w, h));

    final bgPaint = Paint()..color = const Color(0xffffffff);
    final rrect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(4, 4, w - 8, h - 8),
      const Radius.circular(22),
    );
    canvas.drawRRect(rrect, bgPaint);

    final borderPaint = Paint()
      ..color = const Color(0xff425c75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawRRect(rrect, borderPaint);

    final innerBorderPaint = Paint()
      ..color = const Color(0xffd4af37)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, 12, w - 24, h - 24),
        const Radius.circular(16),
      ),
      innerBorderPaint,
    );

    final headerPaint = Paint()..color = const Color(0xff425c75);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(12, 12, w - 24, 54),
        topLeft: const Radius.circular(16),
        topRight: const Radius.circular(16),
      ),
      headerPaint,
    );

    void drawArabicText(
      String text, {
      required double x,
      required double y,
      required double maxWidth,
      required double fontSize,
      required Color color,
      FontWeight weight = FontWeight.bold,
      TextAlign align = TextAlign.center,
    }) {
      final pb = ui.ParagraphBuilder(
        ui.ParagraphStyle(
          textDirection: TextDirection.rtl,
          textAlign: align,
          fontSize: fontSize,
          fontWeight: weight,
        ),
      )
        ..pushStyle(ui.TextStyle(color: color))
        ..addText(text);
      final p = pb.build()..layout(ui.ParagraphConstraints(width: maxWidth));
      canvas.drawParagraph(p, Offset(x, y));
    }

    drawArabicText(
      "معهد الشيخ سعيد العبدالله • بطاقة نقاط",
      x: 20,
      y: 24,
      maxWidth: w - 40,
      fontSize: 20,
      color: const Color(0xffffffff),
    );

    final String code = card['code']?.toString() ?? '';
    final qrPainter = QrPainter(
      data: code,
      version: QrVersions.auto,
      gapless: true,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: Color(0xff1e293b),
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: Color(0xff1e293b),
      ),
    );
    final qrImage = await qrPainter.toImage(175);
    canvas.drawImage(qrImage, const Offset(30, 88), Paint());

    final bool isMystery = card['isMystery'] == true;
    final int pts = (card['points'] ?? 0).toInt();
    final int minPts = (card['minPoints'] ?? pts).toInt();
    final int maxPts = (card['maxPoints'] ?? pts).toInt();
    final String reason = card['reason']?.toString() ?? 'مكافأة تميز';

    final badgeRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(225, 92, 265, 68),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      badgeRect,
      Paint()..color = const Color(0xffd4af37).withOpacity(0.18),
    );
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..color = const Color(0xffd4af37)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    drawArabicText(
      isMystery ? "🎁 مفاجأة ($minPts - $maxPts ن)" : "💎 $pts نقطة",
      x: 230,
      y: 108,
      maxWidth: 255,
      fontSize: isMystery ? 21 : 28,
      color: const Color(0xff425c75),
      weight: FontWeight.w900,
    );

    drawArabicText(
      reason,
      x: 225,
      y: 174,
      maxWidth: 265,
      fontSize: 18,
      color: const Color(0xff334155),
    );

    drawArabicText(
      "تُستخدم لمرة واحدة فقط عبر التطبيق",
      x: 225,
      y: 218,
      maxWidth: 265,
      fontSize: 14,
      color: const Color(0xff64748b),
      weight: FontWeight.w600,
    );

    drawArabicText(
      code,
      x: 25,
      y: 274,
      maxWidth: w - 50,
      fontSize: 15,
      color: const Color(0xff94a3b8),
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(w.toInt(), h.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  /// تصدير البطاقات كملف PDF A4 جاهز للطباعة (8 بطاقات في الصفحة)
  Future<void> _exportQrBatchToPdf(List<dynamic> cards) async {
    if (cards.isEmpty) return;

    final pdf = pw.Document();
    final List<pw.MemoryImage> cardImages = [];

    for (final c in cards) {
      final bytes = await _renderSingleVoucherCardImage(c);
      cardImages.add(pw.MemoryImage(bytes));
    }

    const int perPage = 8;
    for (int i = 0; i < cardImages.length; i += perPage) {
      final slice = cardImages.sublist(
        i,
        (i + perPage > cardImages.length) ? cardImages.length : i + perPage,
      );

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(18),
          build: (pw.Context ctx) {
            return pw.Wrap(
              spacing: 10,
              runSpacing: 10,
              children: slice.map((memImg) {
                return pw.Container(
                  width: 270,
                  height: 175,
                  child: pw.Image(memImg, fit: pw.BoxFit.contain),
                );
              }).toList(),
            );
          },
        ),
      );
    }

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'QR_Points_Cards_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  /// معاينة كود واحد على الشاشة
  void _showSingleQrPreviewDialog(Map<String, dynamic> card, bool isDark) {
    final String code = card['code']?.toString() ?? '';
    final int pts = (card['points'] ?? 0).toInt();
    final int minPts = (card['minPoints'] ?? pts).toInt();
    final int maxPts = (card['maxPoints'] ?? pts).toInt();
    final bool isMystery = card['isMystery'] == true;
    final String reason = card['reason']?.toString() ?? '';
    final bool isUsed = card['isUsed'] == true;
    final String usedBy = card['usedByStudentName']?.toString() ?? '';

    final String valueLabel = (isMystery && !isUsed)
        ? "مفاجأة ($minPts - $maxPts نقطة) 🎁"
        : "$pts نقطة";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xff1e293b) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          isUsed ? "بطاقة مستخدمة ❌" : "بطاقة جاهزة للمسح 📷",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isDark ? Colors.white : primaryColor,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isUsed ? Colors.redAccent : accentGold,
                  width: 2,
                ),
              ),
              child: QrImageView(
                data: code,
                version: QrVersions.auto,
                size: 190,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "$valueLabel • $reason",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
                color: accentGold,
              ),
            ),
            if (isUsed && usedBy.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "استخدمها الطالب: $usedBy",
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              code,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                color: isDark ? Colors.white54 : Colors.grey,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إغلاق", style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
  }

  Widget _buildQrVouchersTab(bool isDark) {
    return Stack(
      children: [
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('qr_vouchers')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            var allDocs = snapshot.data?.docs.toList() ?? [];

            allDocs.sort((a, b) {
              var tA = (a.data() as Map)['createdAt'] as Timestamp?;
              var tB = (b.data() as Map)['createdAt'] as Timestamp?;
              if (tA == null && tB == null) return 0;
              if (tA == null) return 1;
              if (tB == null) return -1;
              return tB.compareTo(tA);
            });

            if (searchQuery.isNotEmpty) {
              allDocs = allDocs.where((doc) {
                var d = doc.data() as Map<String, dynamic>;
                String code = (d['code'] ?? '').toString().toLowerCase();
                String reason = (d['reason'] ?? '').toString().toLowerCase();
                String student =
                    (d['usedByStudentName'] ?? '').toString().toLowerCase();
                return code.contains(searchQuery) ||
                    reason.contains(searchQuery) ||
                    student.contains(searchQuery);
              }).toList();
            }

            final unusedCards = allDocs
                .where((d) => (d.data() as Map)['isUsed'] != true)
                .map((d) => d.data() as Map<String, dynamic>)
                .toList();
            final usedCount = allDocs.length - unusedCards.length;

            final filteredDocs = allDocs.where((doc) {
              final bool isUsed = (doc.data() as Map)['isUsed'] == true;
              if (_qrFilter == 'unused') return !isUsed;
              if (_qrFilter == 'used') return isUsed;
              return true;
            }).toList();

            if (allDocs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.qr_code_2_rounded,
                        size: 64,
                        color: isDark ? Colors.white24 : Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      "لا توجد بطاقات QR مولّدة بعد\nاضغط على الزر بالأسفل لإنشاء دفعة وطباعتها 🖨️",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white60 : primaryColor,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => setState(() => _qrFilter = 'all'),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 8),
                          decoration: BoxDecoration(
                            color: _qrFilter == 'all'
                                ? primaryColor
                                : primaryColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _qrFilter == 'all'
                                  ? accentGold
                                  : primaryColor.withOpacity(0.3),
                              width: _qrFilter == 'all' ? 1.5 : 1,
                            ),
                          ),
                          child: Text(
                            "الكل (${allDocs.length})",
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: _qrFilter == 'all'
                                  ? Colors.white
                                  : (isDark ? Colors.white70 : primaryColor),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _qrFilter =
                              _qrFilter == 'unused' ? 'all' : 'unused'),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 8),
                            decoration: BoxDecoration(
                              color: _qrFilter == 'unused'
                                  ? Colors.green.withOpacity(0.28)
                                  : Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _qrFilter == 'unused'
                                    ? Colors.green
                                    : Colors.green.withOpacity(0.35),
                                width: _qrFilter == 'unused' ? 1.8 : 1,
                              ),
                            ),
                            child: Text(
                              "🟢 متاحة (${unusedCards.length})",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.greenAccent
                                    : Colors.green.shade800,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() =>
                              _qrFilter = _qrFilter == 'used' ? 'all' : 'used'),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 8),
                            decoration: BoxDecoration(
                              color: _qrFilter == 'used'
                                  ? Colors.redAccent.withOpacity(0.28)
                                  : Colors.redAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _qrFilter == 'used'
                                    ? Colors.redAccent
                                    : Colors.redAccent.withOpacity(0.35),
                                width: _qrFilter == 'used' ? 1.8 : 1,
                              ),
                            ),
                            child: Text(
                              "🔴 مستخدمة ($usedCount)",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (unusedCards.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => _exportQrBatchToPdf(unusedCards),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: accentGold.withOpacity(0.22),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: accentGold.withOpacity(0.65)),
                            ),
                            child: Icon(
                              Icons.print_rounded,
                              size: 18,
                              color: isDark ? accentGold : primaryColor,
                            ),
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
                Expanded(
                  child: filteredDocs.isEmpty
                      ? Center(
                          child: Text(
                            _qrFilter == 'used'
                                ? "لا توجد بطاقات مستخدمة حتى الآن"
                                : "لا توجد بطاقات متاحة حالياً",
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white60 : primaryColor,
                            ),
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 95),
                          itemCount: filteredDocs.length,
                          itemBuilder: (context, index) {
                            final card = filteredDocs[index].data()
                                as Map<String, dynamic>;
                            final String code = card['code']?.toString() ?? '';
                            final int pts = (card['points'] ?? 0).toInt();
                            final int minPts =
                                (card['minPoints'] ?? pts).toInt();
                            final int maxPts =
                                (card['maxPoints'] ?? pts).toInt();
                            final String reason =
                                card['reason']?.toString() ?? '';
                            final bool isUsed = card['isUsed'] == true;
                            final bool isMystery = card['isMystery'] == true;
                            final String usedBy =
                                card['usedByStudentName']?.toString() ?? '';

                            final String pointsHeadline = (isMystery && !isUsed)
                                ? "مفاجأة ($minPts - $maxPts نقطة) 🎁"
                                : "$pts نقطة ${isMystery ? '🎁' : ''}";

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isUsed
                                    ? (isDark
                                        ? Colors.white.withOpacity(0.03)
                                        : Colors.white.withOpacity(0.45))
                                    : (isDark
                                        ? Colors.white.withOpacity(0.06)
                                        : Colors.white.withOpacity(0.7)),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isUsed
                                      ? Colors.redAccent.withOpacity(0.35)
                                      : accentGold.withOpacity(0.45),
                                ),
                              ),
                              child: Row(
                                children: [
                                  InkWell(
                                    onTap: () =>
                                        _showSingleQrPreviewDialog(card, isDark),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: (isUsed
                                                ? Colors.redAccent
                                                : accentGold)
                                            .withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        isUsed
                                            ? Icons.how_to_reg_rounded
                                            : Icons.qr_code_2_rounded,
                                        color: isUsed
                                            ? Colors.redAccent
                                            : accentGold,
                                        size: 26,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                pointsHeadline,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 13.5,
                                                  color: isUsed
                                                      ? (isDark
                                                          ? Colors.white70
                                                          : primaryColor)
                                                      : (isDark
                                                          ? accentGold
                                                          : primaryColor),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 1),
                                              decoration: BoxDecoration(
                                                color: isUsed
                                                    ? Colors.redAccent
                                                        .withOpacity(0.15)
                                                    : Colors.green
                                                        .withOpacity(0.15),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                isUsed ? "مستخدمة" : "صالحة",
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.bold,
                                                  color: isUsed
                                                      ? Colors.redAccent
                                                      : Colors.green,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        if (isUsed)
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.person_pin_rounded,
                                                size: 14,
                                                color: Colors.redAccent,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  "الطالب: ${usedBy.isNotEmpty ? usedBy : 'غير معروف'}",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontFamily: 'Cairo',
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: isDark
                                                        ? Colors.amberAccent
                                                        : Colors.red.shade800,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        else
                                          Text(
                                            "$reason • $code",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontFamily: 'Cairo',
                                              fontSize: 11,
                                              color: isDark
                                                  ? Colors.white60
                                                  : Colors.grey.shade700,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: Colors.redAccent,
                                        size: 20),
                                    tooltip: "حذف البطاقة",
                                    onPressed: () async {
                                      await FirebaseFirestore.instance
                                          .collection('qr_vouchers')
                                          .doc(code)
                                          .delete();
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentGold,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.qr_code_scanner_rounded,
                    color: Colors.black),
                label: const Text(
                  "توليد دفعة بطاقات QR جديدة 🎟️",
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: Colors.black,
                  ),
                ),
                onPressed: () => _showGenerateQrBatchDialog(isDark),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return OfflineWrapper(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor:
            isDark ? const Color(0xff121212) : const Color(0xfff1f5f9),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          centerTitle: true,
          title: Text(
            "بنك النقاط والمكافآت 💎",
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : primaryColor,
            ),
          ),
          iconTheme: IconThemeData(color: isDark ? Colors.white : primaryColor),
        ),
        body: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                          const Color(0xff0f172a),
                          const Color(0xff1e293b),
                          const Color(0xff0f172a)
                        ]
                      : [
                          const Color(0xffe2e8f0),
                          const Color(0xffcfdef3),
                          const Color(0xffe0eafc)
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Stack(
              children: [
                Positioned(
                  top: -50,
                  right: -50,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? accentGold.withOpacity(0.08)
                          : accentGold.withOpacity(0.12),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 100,
                  left: -80,
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? primaryColor.withOpacity(0.15)
                          : primaryColor.withOpacity(0.2),
                    ),
                  ),
                ),
              ],
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) {
                            setState(() {
                              searchQuery = val.trim().toLowerCase();
                            });
                          },
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          decoration: InputDecoration(
                            hintText: "ابحث باسم الطالب أو الرقم أو كود QR...",
                            hintStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              color: isDark ? Colors.white54 : Colors.black45,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: isDark ? accentGold : primaryColor,
                            ),
                            suffixIcon: searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      color: isDark
                                          ? Colors.white54
                                          : Colors.black54,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => searchQuery = '');
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: isDark
                                ? Colors.white.withOpacity(0.06)
                                : Colors.white.withOpacity(0.5),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(
                                color: isDark ? Colors.white12 : Colors.white,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(
                                color: isDark
                                    ? Colors.white12
                                    : Colors.white.withOpacity(0.7),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(
                                color: isDark ? accentGold : primaryColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.black.withOpacity(0.3)
                          : Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? Colors.white12 : Colors.white,
                        width: 1.5,
                      ),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      indicator: BoxDecoration(
                        color: accentGold,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      labelColor: Colors.white,
                      unselectedLabelColor: isDark
                          ? Colors.white54
                          : primaryColor.withOpacity(0.7),
                      labelStyle: const TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                      tabs: const [
                        Tab(
                          text: "رصيد الطلاب",
                          iconMargin: EdgeInsets.only(bottom: 4),
                          icon: Icon(Icons.people_alt_rounded, size: 18),
                        ),
                        Tab(
                          text: "بطاقات QR 🎟️",
                          iconMargin: EdgeInsets.only(bottom: 4),
                          icon: Icon(Icons.qr_code_2_rounded, size: 18),
                        ),
                        Tab(
                          text: "طلبات الاستبدال 🔔",
                          iconMargin: EdgeInsets.only(bottom: 4),
                          icon: Icon(Icons.shopping_cart_checkout_rounded,
                              size: 18),
                        ),
                        Tab(
                          text: "متجر الجوائز",
                          iconMargin: EdgeInsets.only(bottom: 4),
                          icon: Icon(Icons.storefront_rounded, size: 18),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: isLoadingCycle
                        ? const Center(child: CircularProgressIndicator())
                        : TabBarView(
                            controller: _tabController,
                            children: [
                              _buildStudentsTab(isDark),
                              _buildQrVouchersTab(isDark),
                              _buildRequestsTab(isDark),
                              _buildRewardsTab(isDark),
                            ],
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

  Widget _buildStudentsTab(bool isDark) {
    if (currentCycle == null) {
      return Center(
        child: Text(
          "لا توجد دورة مفعلة حالياً",
          style: TextStyle(
            fontFamily: 'Cairo',
            color: isDark ? Colors.white : primaryColor,
          ),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('students')
          .where('cycleId', isEqualTo: currentCycle!.id)
          .where('archived', isEqualTo: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "لا يوجد طلاب في هذه الدورة",
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          );
        }

        var docs = snapshot.data!.docs.toList();

        docs.sort((a, b) {
          var dataA = a.data() as Map<String, dynamic>;
          var dataB = b.data() as Map<String, dynamic>;

          int serialA =
              int.tryParse(dataA['serial']?.toString() ?? '') ?? 99999999;
          int serialB =
              int.tryParse(dataB['serial']?.toString() ?? '') ?? 99999999;

          return serialA.compareTo(serialB);
        });

        if (searchQuery.isNotEmpty) {
          docs = docs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            String name = (data['name'] ?? '').toString().toLowerCase();
            String serial = (data['serial'] ?? '').toString().toLowerCase();
            return name.contains(searchQuery) || serial.contains(searchQuery);
          }).toList();
        }

        if (docs.isEmpty) {
          return const Center(
            child: Text(
              "لا توجد نتائج تطابق البحث 🔍",
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          );
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            var data = docs[index].data() as Map<String, dynamic>;
            String studentId = docs[index].id;
            String name = data['name'] ?? 'طالب';
            int points = (data['points'] ?? 0).toInt();
            String imageUrl = data['imageUrl'] ?? '';
            String serial = data['serial']?.toString() ?? '---';
            String firstLetter = name.isNotEmpty ? name.substring(0, 1) : "?";

            return Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.04)
                    : Colors.white.withOpacity(0.55),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDark ? Colors.white12 : Colors.white,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    margin: const EdgeInsets.only(left: 6),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "#$serial",
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? accentGold : primaryColor,
                      ),
                    ),
                  ),
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: primaryColor.withOpacity(0.1),
                    backgroundImage:
                        imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                    child: imageUrl.isEmpty
                        ? Text(
                            firstLetter,
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                            fontFamily: 'Cairo',
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.diamond_rounded,
                                color: Colors.blueAccent, size: 15),
                            const SizedBox(width: 4),
                            Text(
                              "$points نقطة",
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Cairo',
                                fontSize: 12.5,
                                color: isDark
                                    ? Colors.white70
                                    : Colors.blueGrey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // سجل النقاط + تراجع عن إضافة بالخطأ
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.history_edu_rounded,
                            color: Colors.grey, size: 21),
                        tooltip: "سجل النقاط / إزالة نقاط",
                        onPressed: () =>
                            _showPointsHistory(studentId, name, isDark),
                      ),
                      const SizedBox(width: 6),
                      // زر سحب / خصم نقاط (شغب أو مخالفة)
                      InkWell(
                        onTap: () => _showDeductPointsDialog(
                            studentId, name, points, isDark),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.redAccent.withOpacity(0.45),
                            ),
                          ),
                          child: const Icon(
                            Icons.remove_rounded,
                            size: 18,
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // زر إضافة نقاط
                      InkWell(
                        onTap: () =>
                            _showAddPointsDialog(studentId, name, isDark),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 6),
                          decoration: BoxDecoration(
                            color: accentGold.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: accentGold.withOpacity(0.55),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded,
                                  size: 17,
                                  color: isDark ? accentGold : primaryColor),
                              const SizedBox(width: 2),
                              Text(
                                "نقاط",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.5,
                                  color: isDark ? accentGold : primaryColor,
                                ),
                              ),
                            ],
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
    );
  }

  Widget _buildRequestsTab(bool isDark) {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance.collection('reward_requests').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              "لا توجد طلبات استبدال جوائز حالياً 🗓️",
              style: TextStyle(
                fontFamily: 'Cairo',
                color: isDark ? Colors.white54 : primaryColor,
              ),
            ),
          );
        }

        var requestDocs =
            List<QueryDocumentSnapshot>.from(snapshot.data!.docs);

        requestDocs.sort((a, b) {
          var dataA = a.data() as Map<String, dynamic>;
          var dataB = b.data() as Map<String, dynamic>;
          String statusA = dataA['status'] ?? 'pending';
          String statusB = dataB['status'] ?? 'pending';

          if (statusA == 'pending' && statusB != 'pending') return -1;
          if (statusA != 'pending' && statusB == 'pending') return 1;

          int serialA =
              int.tryParse(dataA['studentSerial']?.toString() ?? '') ??
                  99999999;
          int serialB =
              int.tryParse(dataB['studentSerial']?.toString() ?? '') ??
                  99999999;
          return serialA.compareTo(serialB);
        });

        if (searchQuery.isNotEmpty) {
          requestDocs = requestDocs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            String name = (data['studentName'] ?? '').toString().toLowerCase();
            String serial =
                (data['studentSerial'] ?? '').toString().toLowerCase();
            String reward =
                (data['rewardTitle'] ?? '').toString().toLowerCase();
            return name.contains(searchQuery) ||
                serial.contains(searchQuery) ||
                reward.contains(searchQuery);
          }).toList();
        }

        if (requestDocs.isEmpty) {
          return const Center(
            child: Text(
              "لا توجد طلبات استبدال تطابق بحثك 🔍",
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          );
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          itemCount: requestDocs.length,
          itemBuilder: (context, index) {
            var req = requestDocs[index].data() as Map<String, dynamic>;
            String requestId = requestDocs[index].id;
            String studentName = req['studentName'] ?? 'طالب مجهول';
            String rewardTitle = req['rewardTitle'] ?? 'جائزة';
            String serial = req['studentSerial']?.toString() ?? '---';
            String studentId = req['studentId'] ?? '';
            int cost = (req['cost'] ?? 0).toInt();
            String status = req['status'] ?? 'pending';

            bool isPending = status == 'pending';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isPending
                    ? (isDark
                        ? const Color(0xff334155).withOpacity(0.4)
                        : Colors.amber.withOpacity(0.08))
                    : (isDark
                        ? Colors.white.withOpacity(0.02)
                        : Colors.black.withOpacity(0.02)),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isPending
                      ? accentGold.withOpacity(0.4)
                      : (isDark ? Colors.white12 : Colors.black12),
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                "#$serial",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontFamily: 'Cairo',
                                  fontWeight: FontWeight.bold,
                                  color:
                                      isDark ? Colors.white70 : primaryColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (!isPending)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  "تم التسليم ✓",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          studentName,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : primaryColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "طلب استبدال: [$rewardTitle]",
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? Colors.white70
                                : Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "$cost نقطة",
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: accentGold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (isPending)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            minimumSize: Size.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection('reward_requests')
                                .doc(requestId)
                                .update({
                              'status': 'delivered',
                              'deliveredAt': FieldValue.serverTimestamp(),
                            });

                            if (studentId.isNotEmpty) {
                              NotificationService.sendAndSaveNotification(
                                studentId: studentId,
                                title: "🎉 مبارك! تم تسليم جائزتك",
                                body:
                                    "وافقت الإدارة على طلبك وتم تسليمك [$rewardTitle]. يعطيك العافية يا بطل!",
                                type: "reward_delivered",
                                context: context,
                              ).catchError(
                                  (e) => debugPrint("فشل الإشعار العكسي: $e"));
                            }

                            _showTopPremiumToast(
                              message:
                                  "تم تأكيد تسليم الهدية بنجاح وإرسال إشعار فوري لموبايل الطالب 🎉",
                              icon: Icons.done_all_rounded,
                              statusColor: Colors.greenAccent.shade700,
                              isDark: isDark,
                            );
                          },
                          child: const Text(
                            "تأكيد التسليم 🎁",
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRewardsTab(bool isDark) {
    return Stack(
      children: [
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('rewards')
              .orderBy('pointsRequired', descending: false)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: Text(
                  "المتجر فارغ حالياً، قم بإضافة جوائز!",
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    color: isDark ? Colors.white54 : Colors.grey,
                  ),
                ),
              );
            }

            var docs = snapshot.data!.docs;

            if (searchQuery.isNotEmpty) {
              docs = docs.where((doc) {
                var data = doc.data() as Map<String, dynamic>;
                String name = (data['name'] ?? '').toString().toLowerCase();
                return name.contains(searchQuery);
              }).toList();
            }

            if (docs.isEmpty) {
              return const Center(
                child: Text(
                  "لا توجد جوائز تطابق بحثك 🔍",
                  style: TextStyle(fontFamily: 'Cairo'),
                ),
              );
            }

            return GridView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 15, 20, 90),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                childAspectRatio: 0.85,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
              ),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                var data = docs[index].data() as Map<String, dynamic>;
                String rewardId = docs[index].id;
                String name = data['name'] ?? '';
                int pts = (data['pointsRequired'] ?? 0).toInt();
                String img = data['imageUrl'] ?? '';

                return Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.04)
                        : Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? Colors.white12 : Colors.white,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(18),
                              ),
                              child: CachedNetworkImage(
                                imageUrl: img,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            ),
                            // زر تعديل الجائزة (أعلى اليمين)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: InkWell(
                                onTap: () => _showEditRewardDialog(
                                    rewardId, name, pts, img, isDark),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.edit_rounded,
                                    color: accentGold,
                                    size: 17,
                                  ),
                                ),
                              ),
                            ),
                            // زر حذف الجائزة (أعلى اليسار)
                            Positioned(
                              top: 6,
                              left: 6,
                              child: InkWell(
                                onTap: () async {
                                  bool? confirm = await showDialog(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      backgroundColor: isDark
                                          ? const Color(0xff1e293b)
                                          : Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      title: Text(
                                        "حذف الجائزة",
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                      content: Text(
                                        "هل تريد حذف هذه الجائزة من المتجر؟",
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          color: isDark
                                              ? Colors.white70
                                              : Colors.black87,
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(c, false),
                                          child: const Text(
                                            "إلغاء",
                                            style:
                                                TextStyle(fontFamily: 'Cairo'),
                                          ),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.redAccent,
                                          ),
                                          onPressed: () =>
                                              Navigator.pop(c, true),
                                          child: const Text(
                                            "حذف",
                                            style: TextStyle(
                                              fontFamily: 'Cairo',
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await FirebaseFirestore.instance
                                        .collection('rewards')
                                        .doc(rewardId)
                                        .delete();
                                    _showTopPremiumToast(
                                      message:
                                          "تم حذف الجائزة وتحديث الرفوف الرقمية للمتجر",
                                      icon: Icons.delete_sweep_rounded,
                                      statusColor: Colors.redAccent,
                                      isDark: isDark,
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.white,
                                    size: 17,
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : primaryColor,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blueAccent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.blueAccent.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.diamond_rounded,
                                    color: Colors.blueAccent,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "$pts",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blueAccent,
                                    ),
                                  ),
                                ],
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
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: accentGold.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isDark ? primaryColor.withOpacity(0.9) : primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isDark ? Colors.white24 : Colors.transparent,
                      ),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.add_shopping_cart_rounded,
                      color: Colors.white),
                  label: const Text(
                    "إضافة جائزة للمتجر",
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: () => _showAddRewardDialog(isDark),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}