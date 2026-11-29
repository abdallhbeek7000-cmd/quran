import 'dart:io';
import 'dart:ui'; 
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' as pkg_excel;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../services/theme_provider.dart';
import '../models/cycle_model.dart';
import 'edit_session_page.dart';
import '../services/session_service.dart';
import '../widgets/offline_wrapper.dart'; 

class StudentSessionsPage extends StatefulWidget {
  final String studentId;
  final String studentName;
  final String role;

  const StudentSessionsPage({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.role,
  });

  @override
  State<StudentSessionsPage> createState() => _StudentSessionsPageState();
}

class _StudentSessionsPageState extends State<StudentSessionsPage> with SingleTickerProviderStateMixin {
  final Color primaryColor = const Color(0xff425c75);
  final Color accentGold = const Color(0xffd4af37); 

  late AnimationController _bgController;
  late Animation<double> _bgAnimation;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _bgAnimation = Tween<double>(begin: -10, end: 20).animate(CurvedAnimation(parent: _bgController, curve: Curves.easeInOutSine));
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  DateTime _parseDate(String dateStr) {
    try {
      List<String> parts = dateStr.split('-');
      if (parts.length == 3) {
        return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      }
    } catch (e) {
      return DateTime(2000); 
    }
    return DateTime(2000);
  }

  String _getArabicDayName(String dateString) {
    try {
      List<String> parts = dateString.split('-');
      if (parts.length == 3) {
        int year = int.parse(parts[0]);
        int month = int.parse(parts[1]);
        int day = int.parse(parts[2]);
        DateTime date = DateTime(year, month, day);
        List<String> arabicDays = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
        return arabicDays[date.weekday - 1];
      }
    } catch (e) {
      return "";
    }
    return "";
  }

  String _getJuzName(int juzNum) {
    switch (juzNum) {
      case 30: return "عمَّ (30)";
      case 29: return "تبارك (29)";
      case 28: return "قد سمع (28)";
      case 27: return "الذاريات (27)";
      case 26: return "الأحقاف (26)";
      default: return "$juzNum";
    }
  }

  // 📍 استخراج مكان أو أماكن التسميع بشكل موحد ومرتب
  String _formatRecitationLocations(Map<String, dynamic> data) {
    if (data['recitationLocations'] is List && (data['recitationLocations'] as List).isNotEmpty) {
      final locs = (data['recitationLocations'] as List)
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (locs.isNotEmpty) return locs.join(' ، ');
    }
    final singleLoc = (data['recitationLocation'] ?? '').toString().trim();
    if (singleLoc.isNotEmpty) {
      return singleLoc.split('|').map((e) => e.trim()).where((e) => e.isNotEmpty).join(' ، ');
    }
    return "مسجد الشيخ سعيد العبدالله";
  }

  Future<void> exportSessionsToExcel(BuildContext context, String? cycleId) async {
    try {
      if (cycleId == null || cycleId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("عذراً، لا توجد دورة نشطة حالياً لتصدير الجلسات الخاصة بها", style: TextStyle(fontFamily: 'Cairo'))),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("جاري تجهيز سجل الجلسات الشامل...", style: TextStyle(fontFamily: 'Cairo'))),
      );

      DocumentSnapshot studentDoc = await FirebaseFirestore.instance.collection('students').doc(widget.studentId).get();
      bool isCompleted = false;
      if (studentDoc.exists && studentDoc.data() != null) {
        var sData = studentDoc.data() as Map<String, dynamic>;
        isCompleted = sData['studentType'] == 'completed';
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('sessions')
          .where('studentId', isEqualTo: widget.studentId)
          .where('cycleId', isEqualTo: cycleId)
          .get();

      final docs = snapshot.docs;
      
      docs.sort((a, b) {
        var dataA = a.data();
        var dataB = b.data();

        DateTime dateAObj = _parseDate(dataA['date'] ?? '');
        DateTime dateBObj = _parseDate(dataB['date'] ?? '');

        int dateComparison = dateBObj.compareTo(dateAObj);

        if (dateComparison == 0) {
          Timestamp? tA = dataA['createdAt'] as Timestamp?;
          Timestamp? tB = dataB['createdAt'] as Timestamp?;
          if (tA != null && tB != null) return tB.compareTo(tA);
          if (tA == null && tB != null) return -1; 
          if (tB == null && tA != null) return 1;
        }
        return dateComparison;
      });

      var excel = pkg_excel.Excel.createExcel();
      pkg_excel.Sheet sheetObject = excel['سجل التسميع'];
      excel.delete('Sheet1');

      sheetObject.appendRow([
        pkg_excel.TextCellValue('رقم الجلسة'),
        pkg_excel.TextCellValue('التاريخ المعتمد'),
        pkg_excel.TextCellValue('اليوم'), 
        pkg_excel.TextCellValue('وقت الإدخال الفعلي'),
        pkg_excel.TextCellValue('وقت آخر تعديل'),
        pkg_excel.TextCellValue('مكان التسميع'),
        pkg_excel.TextCellValue('نوع الجلسة / المنهج'),
        pkg_excel.TextCellValue('مشرف الحفظ الجديد'), 
        pkg_excel.TextCellValue('مشرف المراجعة'), 
        pkg_excel.TextCellValue('تقييم الحفظ'), 
        pkg_excel.TextCellValue('تقييم مراجعة جديد'),    
        pkg_excel.TextCellValue('تقييم مراجعة قديم / الختمة'),    
        pkg_excel.TextCellValue('الحفظ الجديد'),
        pkg_excel.TextCellValue('مراجعة جديد'),
        pkg_excel.TextCellValue(isCompleted ? 'مراجعة الختمة الشاملة' : 'مراجعة قديم'),
        pkg_excel.TextCellValue('قراءة نظراً'),
        pkg_excel.TextCellValue('الإجازة القرآنية 📜'),
        pkg_excel.TextCellValue('واجب حفظ جديد'),
        pkg_excel.TextCellValue('واجب مراجعة جديد'),
        pkg_excel.TextCellValue('واجب مراجعة قديم'),
        pkg_excel.TextCellValue('الأنشطة الدينية'), 
        pkg_excel.TextCellValue('إجمالي الحفظ للختمة'), 
        pkg_excel.TextCellValue('حالة الطالب/السلوك'),
        pkg_excel.TextCellValue('نوع الغياب / السبب'),
        pkg_excel.TextCellValue('ملاحظات'),
      ]);

      int currentSessionCounter = docs.where((doc) => doc.data()['isHoliday'] != true && doc.data()['sessionType'] != 'holiday').length;

      for (int i = 0; i < docs.length; i++) {
        var doc = docs[i];
        var data = doc.data();
        
        bool isHoliday = data['isHoliday'] == true || data['sessionType'] == 'holiday';
        String sessionNumStr = isHoliday ? 'عطلة' : currentSessionCounter.toString();
        if (!isHoliday) currentSessionCounter--;

        bool isAbsent = data['absent'] ?? false;
        bool isExam = data['isExam'] ?? false;
        bool didNotRecite = data['didNotRecite'] ?? false;
        int selectedJuz = data['selectedJuz'] ?? (data['isJuzAmma'] == true ? 30 : 0);

        String juzName = selectedJuz > 0 ? _getJuzName(selectedJuz) : '';
        String sessionType = isHoliday
            ? 'عطلة رسمية / إجازة'
            : (isAbsent 
                ? 'غائب' 
                : (isExam ? 'اختبار' : (didNotRecite ? 'بدون تسميع' : (juzName.isNotEmpty ? 'حلقة ($juzName)' : 'حلقة عادية'))));
        
        String dateStr = data['date']?.toString() ?? '';
        String dayName = _getArabicDayName(dateStr);
        String actualCreatedTime = data['actualCreatedAt']?.toString() ?? 'غير مسجل';
        String actualEditedTime = data['actualEditedAt']?.toString() ?? '---';
        String locationText = isHoliday ? '---' : _formatRecitationLocations(data);

        List<dynamic>? memoSupList = data['newMemoSupervisorNames'] ?? data['supervisorNames'];
        String memoSupResult = (memoSupList != null && memoSupList.isNotEmpty) ? memoSupList.join(' ، ') : (data['supervisorName'] ?? 'غير محدد');

        List<dynamic>? revSupList = data['reviewSupervisorNames'] ?? data['supervisorNames'];
        String revSupResult = (revSupList != null && revSupList.isNotEmpty) ? revSupList.join(' ، ') : (data['supervisorName'] ?? 'غير محدد');

        String memRatingResult = data['memorizationRating'] ?? data['rating'] ?? '---';
        String newRevRatingResult = data['newReviewRating'] ?? data['reviewRating'] ?? data['rating'] ?? '---';
        String oldRevRatingResult = data['oldReviewRating'] ?? data['reviewRating'] ?? data['rating'] ?? '---';
        
        if (isHoliday) {
          memRatingResult = 'عطلة';
          newRevRatingResult = 'عطلة';
          oldRevRatingResult = 'عطلة';
        } else if (isExam && !isAbsent) {
          memRatingResult = 'علامة: ${data['examScore'] ?? 0} من 100';
          newRevRatingResult = 'اختبار';
          oldRevRatingResult = 'اختبار';
        } else if (isAbsent || didNotRecite) {
          memRatingResult = '---';
          newRevRatingResult = '---';
          oldRevRatingResult = '---';
        }

        String nMemo = data['newMemorization']?.toString().trim() ?? '';
        String nRev = data['nearReview']?.toString().trim() ?? '';
        String fRev = data['farReview']?.toString().trim() ?? (isCompleted ? (data['review']?.toString().trim() ?? '') : '');
        String sight = data['readingBySight']?.toString().trim() ?? '';
        String ijazahText = data['ijazah']?.toString().trim() ?? '';

        String hwNew = data['newHomework'] ?? '';
        String hwNewRev = data['newReviewHomework'] ?? '';
        String hwOldRev = data['oldReviewHomework'] ?? '';

        String absenceInfo = isHoliday 
            ? "عطلة (${data['note'] ?? 'إجازة رسمية'})" 
            : (isAbsent 
                ? "${data['absenceType'] ?? 'بدون عذر'}${data['absenceReason'] != null && data['absenceReason'].toString().isNotEmpty ? ' (' + data['absenceReason'] + ')' : ''}"
                : '---');

        sheetObject.appendRow([
          pkg_excel.TextCellValue(sessionNumStr),
          pkg_excel.TextCellValue(dateStr),
          pkg_excel.TextCellValue(dayName), 
          pkg_excel.TextCellValue(actualCreatedTime),
          pkg_excel.TextCellValue(actualEditedTime),
          pkg_excel.TextCellValue(locationText),
          pkg_excel.TextCellValue(sessionType),
          pkg_excel.TextCellValue(memoSupResult), 
          pkg_excel.TextCellValue(revSupResult), 
          pkg_excel.TextCellValue((memRatingResult.isEmpty || nMemo.isEmpty) ? '---' : memRatingResult),
          pkg_excel.TextCellValue((newRevRatingResult.isEmpty || nRev.isEmpty) ? '---' : newRevRatingResult),
          pkg_excel.TextCellValue((oldRevRatingResult.isEmpty || fRev.isEmpty) ? '---' : oldRevRatingResult),
          pkg_excel.TextCellValue((isAbsent || isExam || didNotRecite || isCompleted || isHoliday) ? '---' : nMemo),
          pkg_excel.TextCellValue((isAbsent || isExam || didNotRecite || isCompleted || isHoliday) ? '---' : nRev),
          pkg_excel.TextCellValue((isAbsent || isExam || didNotRecite || isHoliday) ? '---' : fRev),
          pkg_excel.TextCellValue((isAbsent || isExam || didNotRecite || isHoliday) ? '---' : sight),
          pkg_excel.TextCellValue((isAbsent || isExam || didNotRecite || isHoliday) ? '---' : ijazahText),
          pkg_excel.TextCellValue((isAbsent || isExam || isHoliday) ? '---' : hwNew),
          pkg_excel.TextCellValue((isAbsent || isExam || isHoliday) ? '---' : hwNewRev),
          pkg_excel.TextCellValue((isAbsent || isExam || isHoliday) ? '---' : hwOldRev),
          pkg_excel.TextCellValue((isAbsent || isExam || isHoliday) ? '---' : (data['religiousActivities'] ?? '')), 
          pkg_excel.TextCellValue(isCompleted ? '604 صفحة' : (selectedJuz > 0 ? 'نظام أجزاء' : (isAbsent || isHoliday ? '---' : (data['total_memorized_pages']?.toString() ?? '---')))), 
          pkg_excel.TextCellValue((isAbsent || isExam || isHoliday) ? '---' : (data['studentStatus'] ?? 'مهذب')),
          pkg_excel.TextCellValue(absenceInfo),
          pkg_excel.TextCellValue(data['notes']?.toString() ?? data['note']?.toString() ?? ''),
        ]);
      }

      var fileBytes = excel.save();
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/سجل_${widget.studentName}.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(fileBytes!);
      
      if (!context.mounted) return;
      await Share.shareXFiles([XFile(filePath)], text: 'سجل الطالب: ${widget.studentName}');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("خطأ: $e", style: const TextStyle(fontFamily: 'Cairo'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return OfflineWrapper(
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('cycles').snapshots(),
        builder: (context, cycleSnap) {
          CycleModel? activeCycle;

          if (cycleSnap.hasData && cycleSnap.data!.docs.isNotEmpty) {
            for (var doc in cycleSnap.data!.docs) {
              var data = doc.data() as Map<String, dynamic>;
              bool isCurrent = data['isCurrent'] == true;
              bool isActive = data['status'] == 'active' || data['active'] == true;
              bool isNotClosed = data['isClosed'] != true && data['archived'] != true;

              if ((isCurrent || isActive) && isNotClosed) {
                activeCycle = CycleModel(
                  id: doc.id,
                  name: data['name'] ?? '',
                  type: data['type']?.toString() ?? '',
                  year: int.tryParse(data['year']?.toString() ?? '') ?? DateTime.now().year,
                  cycleNumber: int.tryParse(data['cycleNumber']?.toString() ?? '') ?? 1,
                  startDate: data['startDate']?.toString() ?? '',
                  endDate: data['endDate']?.toString() ?? '',
                  active: data['active'] == true,
                  archived: data['archived'] == true,
                );
                break;
              }
            }
          }

          return Scaffold(
            extendBodyBehindAppBar: true, 
            backgroundColor: isDarkMode ? const Color(0xff121212) : const Color(0xfff1f5f9),
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Colors.transparent, 
              title: Text(widget.studentName, style: TextStyle(fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : primaryColor, fontFamily: 'Cairo')),
              iconTheme: IconThemeData(color: isDarkMode ? Colors.white : primaryColor),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: Icon(Icons.download_rounded, color: isDarkMode ? accentGold : primaryColor),
                  tooltip: "تصدير إلى Excel",
                  onPressed: () => exportSessionsToExcel(context, activeCycle?.id),
                ),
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
                          ? [const Color(0xff0f172a), const Color(0xff1e293b), const Color(0xff0f172a)]
                          : [const Color(0xffe2e8f0), const Color(0xffcfdef3), const Color(0xffe0eafc)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                
                AnimatedBuilder(
                  animation: _bgAnimation,
                  builder: (context, child) {
                    return Stack(
                      children: [
                        Positioned(
                          top: -20 + _bgAnimation.value,
                          left: -50 - (_bgAnimation.value / 2),
                          child: Container(width: 250, height: 250, decoration: BoxDecoration(shape: BoxShape.circle, color: isDarkMode ? accentGold.withOpacity(0.08) : accentGold.withOpacity(0.12))),
                        ),
                        Positioned(
                          bottom: 100 - _bgAnimation.value,
                          right: -60 + _bgAnimation.value,
                          child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: isDarkMode ? primaryColor.withOpacity(0.15) : primaryColor.withOpacity(0.2))),
                        ),
                      ],
                    );
                  },
                ),

                SafeArea(
                  child: FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('students').doc(widget.studentId).get(),
                    builder: (context, studentSnapshot) {
                      bool isCompletedStudent = false;
                      if (studentSnapshot.hasData && studentSnapshot.data!.exists) {
                        var sData = studentSnapshot.data!.data() as Map<String, dynamic>;
                        isCompletedStudent = sData['studentType'] == 'completed';
                      }

                      if (activeCycle == null) {
                        return _buildNoActiveCycleState(isDarkMode);
                      }

                      return StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('sessions')
                            .where('studentId', isEqualTo: widget.studentId)
                            .where('cycleId', isEqualTo: activeCycle.id)
                            .snapshots(), 
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                          
                          var sessions = snapshot.data!.docs;
                          
                          if (sessions.isEmpty) return _buildEmptyState(isDarkMode);

                          List<QueryDocumentSnapshot> sortedSessions = sessions.toList();
                          
                          sortedSessions.sort((a, b) {
                            var dataA = a.data() as Map<String, dynamic>;
                            var dataB = b.data() as Map<String, dynamic>;

                            DateTime dateAObj = _parseDate(dataA['date'] ?? '');
                            DateTime dateBObj = _parseDate(dataB['date'] ?? '');

                            int dateComparison = dateBObj.compareTo(dateAObj);

                            if (dateComparison == 0) {
                              Timestamp? tA = dataA['createdAt'] as Timestamp?;
                              Timestamp? tB = dataB['createdAt'] as Timestamp?;
                              if (tA != null && tB != null) return tB.compareTo(tA);
                              if (tA == null && tB != null) return -1; 
                              if (tB == null && tA != null) return 1;
                            }
                            return dateComparison;
                          });

                          int normalSessionsTotal = sortedSessions
                              .where((doc) {
                                final d = doc.data() as Map<String, dynamic>;
                                return d['isHoliday'] != true && d['sessionType'] != 'holiday';
                              })
                              .length;

                          int counter = normalSessionsTotal;
                          final List<Map<String, dynamic>> preparedItems = sortedSessions.map((doc) {
                            final d = doc.data() as Map<String, dynamic>;
                            final bool isHoliday = d['isHoliday'] == true || d['sessionType'] == 'holiday';
                            final int fixedNumber = isHoliday ? 0 : counter--;
                            return {
                              'id': doc.id,
                              'data': d,
                              'isHoliday': isHoliday,
                              'sessionNumber': fixedNumber,
                            };
                          }).toList();

                          return ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 30),
                            itemCount: preparedItems.length,
                            itemBuilder: (context, index) {
                              final item = preparedItems[index];

                              return KeyedSubtree(
                                key: ValueKey(item['id']),
                                child: _buildSessionTimelineItem(
                                  context, 
                                  item['id'] as String, 
                                  item['data'] as Map<String, dynamic>, 
                                  isDarkMode, 
                                  isCompletedStudent, 
                                  item['sessionNumber'] as int,
                                  isHoliday: item['isHoliday'] as bool,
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
          );
        },
      ),
    );
  }

  Widget _buildSessionTimelineItem(
    BuildContext context, 
    String sessionId, 
    Map<String, dynamic> data, 
    bool isDarkMode, 
    bool isCompletedStudent, 
    int sessionNumber, {
    bool isHoliday = false,
  }) {
    String sessionDateRaw = data['date'] ?? '';
    String dayName = _getArabicDayName(sessionDateRaw);
    String displayDate = dayName.isNotEmpty ? "$dayName، $sessionDateRaw" : sessionDateRaw;

    if (isHoliday) {
      String holidayReason = data['note'] ?? data['notes'] ?? data['title'] ?? 'عطلة رسمية / إجازة معتمدة';

      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: isDarkMode 
                  ? [const Color(0xffb45309).withOpacity(0.35), const Color(0xff78350f).withOpacity(0.2)] 
                  : [const Color(0xfffef3c7), const Color(0xfffde68a)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            border: Border.all(
              color: Colors.amber.shade600.withOpacity(0.6),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.amber.shade900.withOpacity(0.12),
                blurRadius: 15,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade600,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: Colors.amber.shade800.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3)),
                            ],
                          ),
                          child: const Icon(Icons.beach_access_rounded, color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "عطلة رسمية 🌴",
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: isDarkMode ? Colors.amber.shade300 : Colors.amber.shade900,
                                    ),
                                  ),
                                  const Spacer(),
                                  _buildBadge("إجازة", Colors.amber.shade800),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                displayDate,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDarkMode ? Colors.white70 : Colors.brown.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.black26 : Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.amber.shade600.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded, size: 16, color: isDarkMode ? Colors.amber.shade300 : Colors.brown.shade800),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "السبب: $holidayReason",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildActionButtons(context, sessionId, data, isDarkMode),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    bool isAbsent = data['absent'] ?? false;
    bool isExam = data['isExam'] ?? false;
    bool didNotRecite = data['didNotRecite'] ?? false;
    int selectedJuz = data['selectedJuz'] ?? (data['isJuzAmma'] == true ? 30 : 0);

    String actualCreatedAt = data['actualCreatedAt']?.toString() ?? '';
    String actualEditedAt = data['actualEditedAt']?.toString() ?? '';
    String locationDisplay = _formatRecitationLocations(data);

    String nMemo = data['newMemorization']?.toString().trim() ?? '';
    String nRev = data['nearReview']?.toString().trim() ?? '';
    String fRev = data['farReview']?.toString().trim() ?? (isCompletedStudent ? (data['review']?.toString().trim() ?? '') : '');
    String sight = data['readingBySight']?.toString().trim() ?? '';
    String ijazahText = data['ijazah']?.toString().trim() ?? '';

    String memRating = data['memorizationRating'] ?? data['rating'] ?? "";
    String newRevRating = data['newReviewRating'] ?? data['reviewRating'] ?? data['rating'] ?? "";
    String oldRevRating = data['oldReviewRating'] ?? data['reviewRating'] ?? data['rating'] ?? "";
    String revRatingLegacy = data['reviewRating'] ?? data['rating'] ?? "";
    
    String nHw = data['newHomework']?.toString().trim() ?? '';
    String nRevHw = data['newReviewHomework']?.toString().trim() ?? '';
    String oRevHw = data['oldReviewHomework']?.toString().trim() ?? '';
    String oldHw = data['homework']?.toString().trim() ?? '';

    String absenceType = data['absenceType']?.toString().trim() ?? 'بدون عذر';
    String absenceReason = data['absenceReason']?.toString().trim() ?? '';

    List<dynamic>? memoSupList = data['newMemoSupervisorNames'] ?? data['supervisorNames'];
    String memoSupervisors = (memoSupList != null && memoSupList.isNotEmpty) ? memoSupList.join(' ، ') : (data['supervisorName'] ?? 'غير محدد');

    List<dynamic>? revSupList = data['reviewSupervisorNames'] ?? data['supervisorNames'];
    String revSupervisors = (revSupList != null && revSupList.isNotEmpty) ? revSupList.join(' ، ') : (data['supervisorName'] ?? 'غير محدد');

    List<Widget> activeBoxes = [];
    if (!didNotRecite && !isAbsent && !isExam) {
      if (isCompletedStudent && fRev.isNotEmpty) {
        activeBoxes.add(_buildGridInfoBox(Icons.verified_user_rounded, "مراجعة الختمة الشاملة", fRev, isDarkMode ? Colors.tealAccent : Colors.teal, isDarkMode));
      } else {
        if (nMemo.isNotEmpty) activeBoxes.add(_buildGridInfoBox(Icons.star_rounded, "الحفظ الجديد", nMemo, Colors.amber, isDarkMode));
        if (nRev.isNotEmpty) activeBoxes.add(_buildGridInfoBox(Icons.menu_book_rounded, "مراجعة جديد", nRev, isDarkMode ? Colors.tealAccent : Colors.teal, isDarkMode));
        if (fRev.isNotEmpty) activeBoxes.add(_buildGridInfoBox(Icons.history_toggle_off_rounded, "مراجعة قديم", fRev, Colors.blueGrey, isDarkMode));
      }
      if (sight.isNotEmpty) activeBoxes.add(_buildGridInfoBox(Icons.chrome_reader_mode_rounded, "قراءة نظراً", sight, Colors.indigoAccent, isDarkMode));
      if (ijazahText.isNotEmpty) activeBoxes.add(_buildGridInfoBox(Icons.workspace_premium_rounded, "الإجازة القرآنية 📜", ijazahText, Colors.deepOrangeAccent, isDarkMode));
    }

    String juzChipTitle = selectedJuz > 0 ? _getJuzName(selectedJuz) : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: _buildGlassContainer(
        isDarkMode: isDarkMode,
        customBorderColor: isAbsent ? Colors.red.withOpacity(0.4) : (isExam ? Colors.teal.withOpacity(0.4) : (didNotRecite ? Colors.blueGrey.withOpacity(0.4) : null)),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: isAbsent 
                    ? Colors.red.withOpacity(isDarkMode ? 0.2 : 0.15) 
                    : (isExam ? Colors.teal.withOpacity(isDarkMode ? 0.2 : 0.15) 
                        : (didNotRecite ? Colors.blueGrey.withOpacity(isDarkMode ? 0.2 : 0.15) 
                            : (isDarkMode ? Colors.white.withOpacity(0.05) : primaryColor.withOpacity(0.05)))),
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isAbsent ? Icons.event_busy : (isExam ? Icons.workspace_premium : (didNotRecite ? Icons.speaker_notes_off_outlined : Icons.calendar_today)), 
                            size: 16, 
                            color: isAbsent ? Colors.redAccent : (isExam ? Colors.teal : (didNotRecite ? Colors.blueGrey : (isDarkMode ? accentGold : primaryColor)))
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "الجلسة #$sessionNumber | $displayDate", 
                            style: TextStyle(fontWeight: FontWeight.bold, color: isAbsent ? Colors.redAccent : (isExam ? Colors.teal : (didNotRecite ? Colors.blueGrey : (isDarkMode ? Colors.white : primaryColor))), fontFamily: 'Cairo', fontSize: 13)
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (juzChipTitle.isNotEmpty && !isAbsent && !isExam) ...[
                            _buildBadge("نظام: جزء $juzChipTitle 📖", Colors.purple),
                            const SizedBox(width: 4),
                          ],
                          if (ijazahText.isNotEmpty && !isAbsent && !isExam) ...[
                            _buildBadge("إجازة 📜", Colors.deepOrange),
                            const SizedBox(width: 4),
                          ],
                          if (isAbsent) 
                            _buildBadge("غائب ❌", Colors.redAccent) 
                          else if (isExam)
                            _buildBadge("اختبار 📝", Colors.teal) 
                          else if (didNotRecite)
                            _buildBadge("حضر ولم يسمّع ℹ️", Colors.blueGrey)
                        ],
                      ),
                    ],
                  ),
                  
                  if (!isAbsent && !isExam && !didNotRecite) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (isCompletedStudent && revRatingLegacy.isNotEmpty)
                          _buildBadge("مراجعة الختمة: $revRatingLegacy", _getRatingColor(revRatingLegacy)),
                        if (!isCompletedStudent) ...[
                          if (nMemo.isNotEmpty && memRating.isNotEmpty)
                            _buildBadge("حفظ: $memRating", _getRatingColor(memRating)),
                          if (nRev.isNotEmpty && newRevRating.isNotEmpty)
                            _buildBadge("م.جديد: $newRevRating", _getRatingColor(newRevRating)),
                          if (fRev.isNotEmpty && oldRevRating.isNotEmpty)
                            _buildBadge("م.قديم: $oldRevRating", _getRatingColor(oldRevRating)),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.role == 'manager' && (actualCreatedAt.isNotEmpty || actualEditedAt.isNotEmpty)) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(isDarkMode ? 0.12 : 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.withOpacity(0.4), width: 1),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_filled_rounded, color: Colors.amber, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (actualCreatedAt.isNotEmpty)
                                  Text(
                                    "تاريخ ووقت الإدخال الفعلي: $actualCreatedAt",
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Cairo', color: isDarkMode ? Colors.amberAccent : Colors.orange.shade900),
                                  ),
                                if (actualEditedAt.isNotEmpty)
                                  Text(
                                    "تاريخ آخر تعديل: $actualEditedAt",
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Cairo', color: isDarkMode ? Colors.orangeAccent : Colors.deepOrange.shade800),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // 📍 عرض مكان التسميع للجلسة
                  _buildMinimalistDetailRow(Icons.location_on_rounded, "مكان التسميع", locationDisplay, isDarkMode, isBold: true),
                  const SizedBox(height: 8),

                  if (nMemo.isNotEmpty && memoSupervisors == revSupervisors) ...[
                    _buildMinimalistDetailRow(Icons.person_outline, "المشرف المسجِّل", memoSupervisors, isDarkMode, isBold: true),
                  ] else ...[
                    if (nMemo.isNotEmpty)
                      _buildMinimalistDetailRow(Icons.person_pin_rounded, "مشرف الحفظ الجديد", memoSupervisors, isDarkMode, isBold: true),
                    if (fRev.isNotEmpty || nRev.isNotEmpty) ...[
                      if (nMemo.isNotEmpty) const SizedBox(height: 6),
                      _buildMinimalistDetailRow(Icons.supervisor_account_rounded, "مشرف المراجعة", revSupervisors, isDarkMode, isBold: true),
                    ],
                    if (didNotRecite)
                      _buildMinimalistDetailRow(Icons.person_outline, "المشرف المسجِّل", memoSupervisors, isDarkMode, isBold: true),
                  ],

                  Divider(color: isDarkMode ? Colors.white24 : Colors.black12, height: 20),

                  if (!isAbsent && !isExam && !didNotRecite) ...[
                    if (activeBoxes.isNotEmpty) ...[
                      for (int i = 0; i < activeBoxes.length; i += 2)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(child: activeBoxes[i]),
                              const SizedBox(width: 10),
                              if (i + 1 < activeBoxes.length)
                                Expanded(child: activeBoxes[i + 1])
                              else
                                Expanded(child: const SizedBox()), 
                            ],
                          ),
                        ),
                      Divider(color: isDarkMode ? Colors.white24 : Colors.black12, height: 20),
                    ],
                  ],

                  if (!isAbsent && !isExam) ...[
                    if (nHw.isNotEmpty || nRevHw.isNotEmpty || oRevHw.isNotEmpty || oldHw.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: accentGold.withOpacity(isDarkMode ? 0.08 : 0.05),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: accentGold.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.assignment_outlined, size: 16, color: accentGold),
                                const SizedBox(width: 6),
                                Text(isCompletedStudent ? "المقدار المطلوب للمرة القادمة:" : "الواجب القادم:", style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.white70 : Colors.black87, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (nHw.isNotEmpty) _buildHomeworkRow("حفظ جديد", nHw, isDarkMode),
                            if (nRevHw.isNotEmpty) _buildHomeworkRow("مراجعة جديد", nRevHw, isDarkMode),
                            if (oRevHw.isNotEmpty) _buildHomeworkRow(isCompletedStudent ? "مراجعة الختمة" : "مراجعة قديم", oRevHw, isDarkMode),
                            if (oldHw.isNotEmpty && nHw.isEmpty && nRevHw.isEmpty && oRevHw.isEmpty) _buildHomeworkRow("الواجب", oldHw, isDarkMode),
                          ],
                        ),
                      ),
                      Divider(color: isDarkMode ? Colors.white24 : Colors.black12, height: 20),
                    ],
                  ],
                  
                  if (data['religiousActivities'] != null && data['religiousActivities'].toString().trim().isNotEmpty) ...[
                    _buildMinimalistDetailRow(Icons.mosque_outlined, "الأنشطة الدينية", data['religiousActivities'], isDarkMode),
                    Divider(color: isDarkMode ? Colors.white24 : Colors.black12, height: 20),
                  ],

                  if (!didNotRecite && selectedJuz == 0) ...[
                    _buildMinimalistDetailRow(
                      Icons.analytics_outlined, 
                      "إجمالي الحفظ للختمة", 
                      isCompletedStudent ? "604 صفحة (مكتملة ✨)" : (data['total_memorized_pages'] != null ? "${data['total_memorized_pages']} صفحة" : "---"), 
                      isDarkMode
                    ),
                    Divider(color: isDarkMode ? Colors.white24 : Colors.black12, height: 20),
                  ],

                  if (data['studentStatus'] != null && data['studentStatus'].toString().trim().isNotEmpty && !isAbsent && !isExam) ...[
                    _buildMinimalistDetailRow(Icons.mood, "حالة سلوك الطالب", data['studentStatus'], isDarkMode),
                    Divider(color: isDarkMode ? Colors.white24 : Colors.black12, height: 20),
                  ],
                  
                  if (isExam && !isAbsent) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.teal.withOpacity(0.12) : Colors.teal.shade50.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.teal.withOpacity(0.4), width: 1)
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.workspace_premium, color: Colors.teal, size: 32),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("نتيجة الاختبار النهائي للجلسة", style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.white60 : Colors.grey[800], fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                              const SizedBox(height: 4),
                              Text("${data['examScore'] ?? '0'} / 100", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.tealAccent : Colors.teal.shade900, fontFamily: 'Cairo')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (isAbsent) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(isDarkMode ? 0.12 : 0.08),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.info_outline, color: Colors.redAccent, size: 16),
                              const SizedBox(width: 6),
                              Text("نوع الغياب: $absenceType", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontFamily: 'Cairo', fontSize: 13)),
                            ],
                          ),
                          if (absenceReason.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text("السبب: $absenceReason", style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.white70 : Colors.black87, fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                          ]
                        ],
                      ),
                    ),
                  ],

                  if (data['notes'] != null && data['notes'].toString().trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _buildNotesBox(data['notes'], isDarkMode),
                  ],
                  
                  const SizedBox(height: 12),
                  _buildActionButtons(context, sessionId, data, isDarkMode),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeworkRow(String label, String value, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4, right: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("• $label: ", style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.white54 : Colors.black54, fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: TextStyle(fontSize: 12.5, color: isDarkMode ? Colors.white : Colors.black87, fontFamily: 'Cairo', fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildGridInfoBox(IconData icon, String title, String val, Color iconColor, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(12),
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black.withOpacity(0.2) : const Color(0xfff8fafc).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDarkMode ? Colors.white12 : const Color(0xffe2e8f0), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: iconColor),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: TextStyle(fontSize: 11, color: isDarkMode ? Colors.white60 : Colors.grey[700], fontWeight: FontWeight.bold, fontFamily: 'Cairo'), overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            val.trim().isEmpty ? '---' : val,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : primaryColor, fontFamily: 'Cairo', height: 1.4),
          )
        ],
      ),
    );
  }

  Widget _buildMinimalistDetailRow(IconData icon, String label, String value, bool isDarkMode, {bool isBold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 17, color: isDarkMode ? accentGold : primaryColor.withOpacity(0.6)),
        ),
        const SizedBox(width: 8),
        Text("$label: ", style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.white60 : Colors.grey[700], fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value.trim().isEmpty ? '---' : value,
            style: TextStyle(
              fontSize: 13, 
              color: isBold ? (isDarkMode ? Colors.white : primaryColor) : (isDarkMode ? Colors.white70 : Colors.black87), 
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600, 
              fontFamily: 'Cairo'
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassContainer({required Widget child, required bool isDarkMode, EdgeInsetsGeometry padding = EdgeInsets.zero, Color? customColor, Color? customBorderColor}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: customColor ?? (isDarkMode ? Colors.white.withOpacity(0.06) : Colors.white.withOpacity(0.4)),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: customBorderColor ?? (isDarkMode ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.6)),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.02),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildNotesBox(String notes, bool isDarkMode) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black.withOpacity(0.2) : Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDarkMode ? Colors.white12 : Colors.black12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.comment, size: 16, color: isDarkMode ? accentGold : primaryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "ملاحظات: $notes", 
              style: TextStyle(fontSize: 12.5, fontStyle: FontStyle.italic, color: isDarkMode ? Colors.white70 : Colors.black87, fontFamily: 'Cairo', fontWeight: FontWeight.w600)
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, String id, Map<String, dynamic> data, bool isDarkMode) {
    if (widget.role == "readonly") {
      return const SizedBox();
    }

    bool isHoliday = data['isHoliday'] == true || data['sessionType'] == 'holiday';

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (!isHoliday)
          TextButton.icon(
            style: TextButton.styleFrom(
              backgroundColor: isDarkMode ? Colors.orange.withOpacity(0.12) : Colors.orange.withOpacity(0.08),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
            ),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditSessionPage(sessionId: id, data: data))),
            icon: Icon(Icons.edit_rounded, size: 16, color: isDarkMode ? Colors.orangeAccent : Colors.orange.shade800),
            label: Text("تعديل الجلسة", style: TextStyle(color: isDarkMode ? Colors.orangeAccent : Colors.orange.shade800, fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        if (widget.role == "manager" || isHoliday) ...[
          const SizedBox(width: 10),
          TextButton.icon(
            style: TextButton.styleFrom(
              backgroundColor: Colors.red.withOpacity(0.1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
            ),
            onPressed: () async {
              bool? confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: isDarkMode ? const Color(0xff1e293b) : Colors.white,
                  title: Text(isHoliday ? "حذف العطلة" : "حذف الجلسة", style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
                  content: Text(isHoliday ? "هل أنت متأكد من حذف هذه العطلة المسجلة لهذا الطالب؟" : "هل أنت تأكد من رغبتك في حذف هذه الجلسة بشكل نهائي؟", style: TextStyle(fontFamily: 'Cairo', color: isDarkMode ? Colors.white70 : Colors.black87)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("إلغاء", style: TextStyle(fontFamily: 'Cairo'))),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("حذف", style: TextStyle(fontFamily: 'Cairo', color: Colors.redAccent, fontWeight: FontWeight.bold))),
                  ],
                )
              );

              if (confirm == true) {
                await FirebaseFirestore.instance.collection('sessions').doc(id).delete();
                if (!isHoliday) {
                  SessionService().recalculateConsecutiveAbsences(data['studentId']);
                }
                
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isHoliday ? "تم حذف العطلة بنجاح" : "تم حذف الجلسة بنجاح", style: const TextStyle(fontFamily: 'Cairo'))));
              }
            },
            icon: const Icon(Icons.delete_outline, size: 16, color: Colors.redAccent),
            label: Text(isHoliday ? "حذف العطلة" : "حذف", style: const TextStyle(color: Colors.redAccent, fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ]
      ],
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withOpacity(0.9), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 4)]),
      child: Text(
        text, 
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'Cairo')
      ),
    );
  }

  Widget _buildNoActiveCycleState(bool isDarkMode) {
    return Center(
      child: _buildGlassContainer(
        isDarkMode: isDarkMode,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_busy_rounded, size: 70, color: isDarkMode ? accentGold.withOpacity(0.6) : primaryColor.withOpacity(0.4)),
            const SizedBox(height: 15),
            Text(
              "لا توجد دورة نشطة حالياً لعرض الجلسات الخاصة بها",
              textAlign: TextAlign.center,
              style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87, fontSize: 14, fontFamily: 'Cairo', fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: _buildGlassContainer(
        isDarkMode: isDarkMode,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_toggle_off_rounded, size: 70, color: isDarkMode ? accentGold.withOpacity(0.6) : primaryColor.withOpacity(0.4)),
            const SizedBox(height: 15),
            Text(
              "لا يوجد سجل جلسات لهذا الطالب في الدورة النشطة الحالية", 
              textAlign: TextAlign.center,
              style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87, fontSize: 14, fontFamily: 'Cairo', fontWeight: FontWeight.bold)
            ),
          ],
        ),
      ),
    );
  }

  Color _getRatingColor(String? rating) {
    switch (rating) {
      case "ممتاز": return Colors.green;
      case "جيد جداً": return Colors.teal;
      case "جيد": return Colors.orange;
      case "مقبول": return Colors.blueGrey;
      case "ضعيف": return Colors.red;
      default: return Colors.blue;
    }
  }
}