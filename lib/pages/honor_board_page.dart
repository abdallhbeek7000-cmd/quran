import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:widgets_to_image/widgets_to_image.dart';
import '../services/theme_provider.dart';
import 'manage_honor_board_page.dart';

// ⚙️ معرف الدورة الحالية المعتمد في التطبيق (إذا كانت فارغة يعتبر لا توجد دورة نشطة)
const String currentCycleId = 'cycle_2026_q4';

class HonorBoardPage extends StatelessWidget {
  final String role;

  const HonorBoardPage({super.key, required this.role});

  final Color primaryColor = const Color(0xff425c75);
  final Color goldColor = const Color(0xffD4AF37);
  final Color silverColor = const Color(0xff9E9E9E);
  final Color bronzeColor = const Color(0xffCD7F32);

  Stream<DocumentSnapshot> getHonorCategory(String categoryId) {
    return FirebaseFirestore.instance
        .collection('honor_board')
        .doc(categoryId)
        .snapshots();
  }

  static String extractImageUrl(Map<String, dynamic>? data) {
    if (data == null) return '';
    final candidates = [
      data['imageUrl'],
      data['photoUrl'],
      data['image'],
      data['avatar'],
      data['profileImage'],
    ];
    for (final item in candidates) {
      if (item != null && item.toString().trim().isNotEmpty) {
        return item.toString().trim();
      }
    }
    return '';
  }

  static Future<String> resolveStudentImage(Map<String, dynamic> student) async {
    // 1. إذا كانت الصورة محفوظة مباشرة داخل عنصر لوحة الشرف
    final directUrl = extractImageUrl(student);
    if (directUrl.isNotEmpty) return directUrl;

    final studentsRef = FirebaseFirestore.instance.collection('students');

    // 2. البحث بمعرف المستند إذا كان موجوداً
    final String docId =
        (student['id'] ?? student['studentId'] ?? '').toString().trim();
    if (docId.isNotEmpty) {
      final docSnap = await studentsRef.doc(docId).get();
      if (docSnap.exists) {
        final url = extractImageUrl(docSnap.data());
        if (url.isNotEmpty) return url;
      }
    }

    // 3. البحث بالرقم التسلسلي (سواء رقم أو نص) بدون تقييد cycleId
    final dynamic rawSerial = student['serial'];
    final int? serialInt = rawSerial is int
        ? rawSerial
        : int.tryParse(rawSerial?.toString().trim() ?? '');
    final String serialStr = rawSerial?.toString().trim() ?? '';

    final List<dynamic> serialValues = [];
    if (serialInt != null && serialInt > 0) serialValues.add(serialInt);
    if (serialStr.isNotEmpty && serialStr != '0') serialValues.add(serialStr);

    if (serialValues.isNotEmpty) {
      final snap = await studentsRef
          .where('serial', whereIn: serialValues.toSet().toList())
          .get();

      if (snap.docs.isNotEmpty) {
        // تفضيل الطالب غير المؤرشف أو المطابق للدورة الحالية إن وجد
        for (final doc in snap.docs) {
          final d = doc.data();
          if (d['archived'] != true) {
            final url = extractImageUrl(d);
            if (url.isNotEmpty) return url;
          }
        }
        final fallbackUrl = extractImageUrl(snap.docs.first.data());
        if (fallbackUrl.isNotEmpty) return fallbackUrl;
      }
    }

    // 4. البحث بالاسم كخيار احتياطي
    final String name = (student['name'] ?? '').toString().trim();
    if (name.isNotEmpty) {
      final nameSnap =
          await studentsRef.where('name', isEqualTo: name).limit(3).get();
      for (final doc in nameSnap.docs) {
        final url = extractImageUrl(doc.data());
        if (url.isNotEmpty) return url;
      }
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor:
          isDarkMode ? const Color(0xff121212) : const Color(0xfff1f5f9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "لوحة الشرف والتميز",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : primaryColor,
            fontFamily: 'Cairo',
          ),
        ),
        iconTheme:
            IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.ios_share_rounded,
                color: isDarkMode ? goldColor : primaryColor),
            tooltip: "مشاركة البوستر كصورة",
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HonorBoardPosterScreen()),
            ),
          ),
          if (role == "manager")
            IconButton(
              icon: Icon(Icons.edit_calendar,
                  color: isDarkMode ? goldColor : primaryColor),
              tooltip: "إدارة لوحة الشرف",
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManageHonorBoardPage()),
              ),
            )
        ],
      ),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDarkMode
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
          Positioned(
            top: -20,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDarkMode
                    ? goldColor.withOpacity(0.08)
                    : goldColor.withOpacity(0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: -60,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDarkMode
                    ? primaryColor.withOpacity(0.15)
                    : primaryColor.withOpacity(0.2),
              ),
            ),
          ),
          SafeArea(
            child: currentCycleId.isEmpty
                ? _buildClosedCycleBanner(isDarkMode)
                : ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    children: [
                      _buildGlassContainer(
                        isDarkMode: isDarkMode,
                        padding: const EdgeInsets.all(20),
                        customColor: isDarkMode
                            ? goldColor.withOpacity(0.15)
                            : goldColor.withOpacity(0.2),
                        customBorderColor: goldColor.withOpacity(0.5),
                        child: Row(
                          children: [
                            const Icon(Icons.emoji_events,
                                color: Colors.amber, size: 55),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "فرسان الحلقة 🏆",
                                    style: TextStyle(
                                      color: isDarkMode
                                          ? Colors.white
                                          : primaryColor,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    "الطلاب الأكثر تميزاً وإنجازاً باختيار الإدارة للدورة الحالية",
                                    style: TextStyle(
                                      color: isDarkMode
                                          ? Colors.white70
                                          : Colors.black87,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      _buildCategorySection(
                        "الطلاب الجدد",
                        "new_students",
                        isDarkMode ? Colors.lightBlueAccent : Colors.blue,
                        Icons.auto_awesome,
                        isDarkMode,
                      ),
                      const SizedBox(height: 25),
                      _buildCategorySection(
                        "الطلاب القدماء",
                        "old_students",
                        Colors.orange,
                        Icons.history_edu,
                        isDarkMode,
                      ),
                      const SizedBox(height: 25),
                      _buildCategorySection(
                        "الطلاب الخاتمين",
                        "completed_students",
                        Colors.green,
                        Icons.verified,
                        isDarkMode,
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildClosedCycleBanner(bool isDarkMode) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(25),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: isDarkMode
              ? Colors.white.withOpacity(0.05)
              : Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.orange.withOpacity(0.4), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_clock_rounded, color: Colors.orange, size: 55),
            const SizedBox(height: 15),
            Text(
              "لا توجد دورة نشطة حالياً 🛑",
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isDarkMode ? Colors.white : primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "الدورة الحالية مغلقة. يرجى تفعيل دورة جديدة لعرض وتحديث فرسان لوحة الشرف.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                color: isDarkMode ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(String title, String categoryId,
      Color accentColor, IconData icon, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: accentColor, size: 28),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : primaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
        ),
        StreamBuilder<DocumentSnapshot>(
          stream: getHonorCategory(categoryId),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            if (!snapshot.data!.exists) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  "لم يتم اختيار فرسان هذه الفئة بعد.",
                  style: TextStyle(
                    color: isDarkMode ? Colors.white54 : Colors.grey,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              );
            }

            var data = snapshot.data!.data() as Map<String, dynamic>;

            List<dynamic> knights =
                data.containsKey('knights') ? data['knights'] : [];
            if (knights.isEmpty && data.containsKey('first')) {
              knights = [data['first'], data['second'], data['third']];
            }

            if (knights.length > 8) {
              knights = knights.sublist(0, 8);
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: knights.length,
              itemBuilder: (context, index) {
                var student = knights[index];
                if (student == null ||
                    student is! Map ||
                    student['name'] == "لم يحدد") {
                  return const SizedBox();
                }

                final studentMap = Map<String, dynamic>.from(student);

                Color medalColor = index == 0
                    ? goldColor
                    : (index == 1
                        ? silverColor
                        : (index == 2
                            ? bronzeColor
                            : primaryColor.withOpacity(0.6)));

                final dynamic rawSerial = studentMap['serial'];
                final int serialNumber = rawSerial is int
                    ? rawSerial
                    : (int.tryParse(rawSerial?.toString() ?? '') ?? 0);

                return FutureBuilder<String>(
                  future: resolveStudentImage(studentMap),
                  builder: (context, imageSnapshot) {
                    final String imageUrl = imageSnapshot.data ?? '';
                    final String studentName = studentMap['name'] ?? '';
                    final String firstLetter = studentName.isNotEmpty
                        ? studentName.trim().substring(0, 1)
                        : "?";

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: _buildGlassContainer(
                        isDarkMode: isDarkMode,
                        padding: const EdgeInsets.all(12),
                        customColor: isDarkMode
                            ? Colors.white.withOpacity(0.05)
                            : Colors.white.withOpacity(0.4),
                        customBorderColor:
                            medalColor.withOpacity(isDarkMode ? 0.6 : 0.8),
                        child: Row(
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Icon(Icons.workspace_premium,
                                    color: medalColor, size: 50),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    "${index + 1}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 15),
                            Container(
                              width: 55,
                              height: 55,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: medalColor.withOpacity(0.8),
                                    width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: medalColor.withOpacity(0.2),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  )
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: imageUrl.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: imageUrl,
                                        fit: BoxFit.cover,
                                        placeholder: (c, u) => const Center(
                                          child: SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2),
                                          ),
                                        ),
                                        errorWidget: (c, u, e) => Center(
                                          child: Text(
                                            firstLetter,
                                            style: TextStyle(
                                              color: medalColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 20,
                                              fontFamily: 'Cairo',
                                            ),
                                          ),
                                        ),
                                      )
                                    : Center(
                                        child: Text(
                                          firstLetter,
                                          style: TextStyle(
                                            color: medalColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 20,
                                            fontFamily: 'Cairo',
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    studentName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      fontFamily: 'Cairo',
                                      color: isDarkMode
                                          ? Colors.white
                                          : primaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "الرقم التسلسلي: $serialNumber",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDarkMode
                                          ? Colors.white60
                                          : Colors.grey[700],
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Cairo',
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
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildGlassContainer({
    required Widget child,
    required bool isDarkMode,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    Color? customColor,
    Color? customBorderColor,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: customColor ??
                (isDarkMode
                    ? Colors.white.withOpacity(0.06)
                    : Colors.white.withOpacity(0.4)),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: customBorderColor ??
                  (isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.6)),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.02),
                blurRadius: 15,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

// 🚀=============================================================🚀
// 🚀 البوستر المتناسق مع أبعاد الواتساب والموبايل (WhatsApp Ready) 🚀
// 🚀=============================================================🚀
class HonorBoardPosterScreen extends StatefulWidget {
  const HonorBoardPosterScreen({super.key});

  @override
  State<HonorBoardPosterScreen> createState() => _HonorBoardPosterScreenState();
}

class _HonorBoardPosterScreenState extends State<HonorBoardPosterScreen> {
  final WidgetsToImageController controller = WidgetsToImageController();
  bool _isExporting = false;
  bool _isLoading = true;

  List<Map<String, dynamic>> allStars = [];

  final Color primaryNavy = const Color(0xff1E293B);
  final Color royalGold = const Color(0xffD4AF37);

  @override
  void initState() {
    super.initState();
    _loadAllStars();
  }

  Future<void> _loadAllStars() async {
    if (currentCycleId.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    List<Map<String, dynamic>> newS =
        await _fetchCategoryKnights('new_students');
    List<Map<String, dynamic>> oldS =
        await _fetchCategoryKnights('old_students');
    List<Map<String, dynamic>> compS =
        await _fetchCategoryKnights('completed_students');

    final combined = [...newS, ...oldS, ...compS];

    // تحميل الصور مسبقاً في الذاكرة لضمان ظهورها فوراً عند التقاط البوستر
    if (mounted) {
      for (final star in combined) {
        final url = star['imageUrl']?.toString() ?? '';
        if (url.isNotEmpty) {
          try {
            await precacheImage(CachedNetworkImageProvider(url), context);
          } catch (_) {}
        }
      }
    }

    if (mounted) {
      setState(() {
        allStars = combined;
        _isLoading = false;
      });
    }
  }

  Future<List<Map<String, dynamic>>> _fetchCategoryKnights(
      String docId) async {
    var doc = await FirebaseFirestore.instance
        .collection('honor_board')
        .doc(docId)
        .get();
    if (!doc.exists) return [];
    var data = doc.data()!;

    List<dynamic> knights =
        data.containsKey('knights') ? data['knights'] : [];
    if (knights.isEmpty && data.containsKey('first')) {
      knights = [data['first'], data['second'], data['third']];
    }

    if (knights.length > 8) {
      knights = knights.sublist(0, 8);
    }

    List<Map<String, dynamic>> list = [];
    for (int i = 0; i < knights.length; i++) {
      var k = knights[i];
      if (k == null || k is! Map || k['name'] == 'لم يحدد') continue;

      final kMap = Map<String, dynamic>.from(k);
      final String imageUrl = await HonorBoardPage.resolveStudentImage(kMap);

      list.add({
        'name': kMap['name'],
        'imageUrl': imageUrl,
      });
    }
    return list;
  }

  Future<void> _captureAndSharePng() async {
    setState(() {
      _isExporting = true;
    });
    try {
      // مهلة قصيرة للتأكد من اكتمال رسم كل الصور على الشاشة قبل الالتقاط
      await Future.delayed(const Duration(milliseconds: 250));
      final bytes = await controller.capture();
      if (bytes != null) {
        final tempDir = await getTemporaryDirectory();
        final file =
            await File('${tempDir.path}/لوحة_الشرف_HD.png').create();
        await file.writeAsBytes(bytes);

        await Share.shareXFiles(
          [XFile(file.path)],
          text:
              '🌟 نجوم وفرسان المعهد المتميزين، بارك الله فيهم وزادهم علماً وتفوقاً 🌟\nمعهد الشيخ سعيد العبدالله 🕌',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "حدث خطأ أثناء إنشاء الصورة: $e",
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String todayDate =
        "${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}";

    return Scaffold(
      backgroundColor: const Color(0xff0F172A),
      appBar: AppBar(
        backgroundColor: primaryNavy,
        title: const Text(
          "معاينة البوستر للموبايل",
          style: TextStyle(
            fontFamily: 'Cairo',
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: (_isLoading || allStars.isEmpty || _isExporting)
            ? null
            : _captureAndSharePng,
        backgroundColor: royalGold,
        icon: _isExporting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.black),
              )
            : const Icon(Icons.share, color: Colors.black),
        label: Text(
          _isExporting ? "جاري التصدير..." : "مشاركة الصورة HD",
          style: const TextStyle(
            color: Colors.black,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : allStars.isEmpty
              ? const Center(
                  child: Text(
                    "لا يوجد نجوم لعرضهم بالبوستر حالياً لهذه الدورة",
                    style: TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                  ),
                )
              : Center(
                  child: InteractiveViewer(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          WidgetsToImage(
                            controller: controller,
                            child: _buildExportablePoster(todayDate),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildExportablePoster(String todayDate) {
    return Container(
      width: 500,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xffFFFFFF), Color(0xffF8FAFC), Color(0xffE2E8F0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: royalGold, width: 3.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
            decoration: BoxDecoration(
              color: primaryNavy,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: primaryNavy.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.stars_rounded, color: royalGold, size: 26),
                    const SizedBox(width: 8),
                    Text(
                      "نجوم وفرسان الحلقة",
                      style: TextStyle(
                        color: royalGold,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Text(
                  "معهد الشيخ سعيد العبدالله 🕌",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: royalGold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: royalGold, width: 0.8),
            ),
            child: Text(
              "🗓️ تاريخ الإعلان: $todayDate",
              style: TextStyle(
                color: primaryNavy,
                fontSize: 11,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allStars.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              var star = allStars[index];
              String name = star['name'] ?? '';
              String url = star['imageUrl'] ?? '';
              String firstL =
                  name.isNotEmpty ? name.trim().substring(0, 1) : "?";

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: royalGold.withOpacity(0.65), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: royalGold, width: 2.0),
                            boxShadow: [
                              BoxShadow(
                                color: royalGold.withOpacity(0.2),
                                blurRadius: 4,
                              )
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: url.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: url,
                                    fit: BoxFit.cover,
                                    fadeInDuration: Duration.zero,
                                    placeholder: (c, u) => Container(
                                      color: const Color(0xffF1F5F9),
                                      child: Center(
                                        child: Text(
                                          firstL,
                                          style: TextStyle(
                                            color: royalGold,
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'Cairo',
                                          ),
                                        ),
                                      ),
                                    ),
                                    errorWidget: (c, u, e) => Container(
                                      color: const Color(0xffF1F5F9),
                                      child: Center(
                                        child: Text(
                                          firstL,
                                          style: TextStyle(
                                            color: royalGold,
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'Cairo',
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: const Color(0xffF1F5F9),
                                    child: Center(
                                      child: Text(
                                        firstL,
                                        style: TextStyle(
                                          color: royalGold,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Cairo',
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(1.5),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.star_rounded,
                            color: Color(0xffD4AF37),
                            size: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: primaryNavy,
                        fontSize: 10.5,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.black12, height: 12),
          Text(
            "دعواتنا لهم بالدوام والتألق وأن ينفع الله بهم الأمة 🌸",
            style: TextStyle(
              color: primaryNavy.withOpacity(0.85),
              fontSize: 11,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}