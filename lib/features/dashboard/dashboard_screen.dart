import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/services/api_service.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, dynamic>> _futureData;
  int _currentIndex = 0;
  bool _showAssessmentDialog = false;
  bool _dialogShownThisSession = false;

  @override
  void initState() {
    super.initState();
    _futureData = _loadDashboard();
    _checkIfNewUser();
  }

  Future<void> _checkIfNewUser() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenDialog = prefs.getBool('has_seen_assessment_dialog') ?? false;
    if (!hasSeenDialog) {
      setState(() {
        _showAssessmentDialog = true;
      });
    }
  }

  Future<Map<String, dynamic>> _loadDashboard() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    if (token.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, Routes.login);
      });
      throw Exception("غير مصادق");
    }

    return ApiService.getDashboardData(token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _futureData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('خطأ في تحميل البيانات: ${snapshot.error}'),
              );
            }

            if (!snapshot.hasData) {
              return const Center(child: Text('لا توجد بيانات'));
            }

            final data = snapshot.data!;
            final String fullName = data['full_name'] ?? 'مستخدم';
            final int streak = data['streak'] ?? 0;
            final int completedLessons = data['completed_lessons'] ?? 0;
            final String progress = data['progress'] ?? '0%';

            final List<dynamic> courses = data['courses'] is List
                ? data['courses'] as List<dynamic>
                : [];

            final Map<String, dynamic>? continueData = data['continue_data'];
            final bool assessmentNeeded = data['assessment_needed'] ?? false;

            // Show assessment dialog only once for new users
            if (_showAssessmentDialog && !_dialogShownThisSession) {
              _dialogShownThisSession = true;
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                final prefs = await SharedPreferences.getInstance();

                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => AlertDialog(
                    title: const Text('ابدأ اختبار تحديد المستوى'),
                    content: const Text(
                      'مرحبا! لنبدأ رحلتك التعليمية بشكل صحيح.\n'
                      'ابدأ الاختبار الآن لنحدد مستواك الحقيقي ونقدم لك الدروس المناسبة.\n\n'
                      'ميزة "استمرار المشاهدة" متاحة فقط بعد إكمال التقييم.',
                      textAlign: TextAlign.right,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          prefs.setBool('has_seen_assessment_dialog', true);
                          setState(() {
                            _showAssessmentDialog = false;
                          });
                        },
                        child: const Text(
                          'لاحقاً',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          prefs.setBool('has_seen_assessment_dialog', true);
                          setState(() {
                            _showAssessmentDialog = false;
                          });
                          Navigator.pushNamed(context, Routes.assessment);
                        },
                        child: const Text('ابدأ الاختبار الآن'),
                      ),
                    ],
                  ),
                );
              });
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header + notification
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '👋 مرحبا $fullName',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'اختر دروسك اليوم!',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          // TODO: Implement notifications screen
                        },
                        icon: const Icon(Icons.notifications_none),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Stats row - FIXED OVERFLOW
                  SizedBox(
                    height: 110, // Fixed height to prevent overflow
                    child: Row(
                      children: [
                        _buildStatItem(
                          'أيام الاستمرار',
                          '$streak',
                          Icons.local_fire_department,
                          Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        _buildStatItem(
                          'دروس مكتملة',
                          '$completedLessons',
                          Icons.check_circle,
                          Colors.green,
                        ),
                        const SizedBox(width: 8),
                        _buildStatItem(
                          'التقدم',
                          progress,
                          Icons.trending_up,
                          Colors.blue,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Continue learning banner - ONLY if user has not completed assessment
                  // AND there's a lesson in progress that's published
                  if (!assessmentNeeded && continueData != null) ...[
                    if (continueData['lesson_id'] != null &&
                        continueData['course_id'] != null) ...[
                      _buildContinueBanner(context, continueData),
                      const SizedBox(height: 28),
                    ],
                  ]
                  // Assessment banner (only if no continue data but assessment is needed)
                  else if (assessmentNeeded &&
                      (continueData == null ||
                          continueData['lesson_id'] == null)) ...[
                    _buildAssessmentBanner(context),
                    const SizedBox(height: 28),
                  ],

                  // Courses section title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'دروس التقوية',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, Routes.courseList);
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'عرض الكل',
                          style: TextStyle(
                            color: Color(0xFF0D6FB0),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Horizontal courses list
                  SizedBox(
                    height: 278,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: courses.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            if (courses[index]['is_published'] ?? false) {
                              Navigator.pushNamed(
                                context,
                                Routes.lessons,
                                arguments: {'course_id': courses[index]['id']},
                              );
                            }
                          },
                          child: _buildCourseCard(courses[index]),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),

      // Replace JUST the bottomNavigationBar section in your DashboardScreen.dart
      // Find this section (around line 230-260) and replace it:
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() => _currentIndex = index);
              switch (index) {
                case 0:
                  Navigator.pushReplacementNamed(context, Routes.dashboard);
                  break;
                case 1:
                  Navigator.pushReplacementNamed(context, Routes.courseList);
                  break;
                case 2:
                  Navigator.pushReplacementNamed(context, Routes.leaderboard);
                  break;
                case 3:
                  Navigator.pushReplacementNamed(context, Routes.profile);
                  break;
              }
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: const Color(
              0xFF0D6FB0,
            ), // Primary blue from your dashboard
            unselectedItemColor: Colors.grey[600],
            selectedLabelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFamily: 'Cairo', // Use your Arabic font if available
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            iconSize: 24,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            elevation: 10,
            items: [
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _currentIndex == 0
                        ? const Color(0xFF0D6FB0).withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.home_rounded,
                        color: _currentIndex == 0
                            ? const Color(0xFF0D6FB0)
                            : Colors.grey[600],
                        size: 22,
                      ),
                      if (_currentIndex == 0)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          height: 4,
                          width: 4,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0D6FB0),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
                label: 'الرئيسية',
                activeIcon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D6FB0).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.home_filled,
                        color: const Color(0xFF0D6FB0),
                        size: 22,
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        height: 4,
                        width: 4,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0D6FB0),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _currentIndex == 1
                        ? const Color(0xFF0D6FB0).withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.school_outlined,
                        color: _currentIndex == 1
                            ? const Color(0xFF0D6FB0)
                            : Colors.grey[600],
                        size: 22,
                      ),
                      if (_currentIndex == 1)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          height: 4,
                          width: 4,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0D6FB0),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
                label: 'الدروس',
                activeIcon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D6FB0).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.school_rounded,
                        color: const Color(0xFF0D6FB0),
                        size: 22,
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        height: 4,
                        width: 4,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0D6FB0),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _currentIndex == 2
                        ? const Color(0xFF0D6FB0).withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.leaderboard_outlined,
                        color: _currentIndex == 2
                            ? const Color(0xFF0D6FB0)
                            : Colors.grey[600],
                        size: 22,
                      ),
                      if (_currentIndex == 2)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          height: 4,
                          width: 4,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0D6FB0),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
                label: 'التصنيف',
                activeIcon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D6FB0).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.leaderboard,
                        color: const Color(0xFF0D6FB0),
                        size: 22,
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        height: 4,
                        width: 4,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0D6FB0),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _currentIndex == 3
                        ? const Color(0xFF0D6FB0).withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.person_outline,
                        color: _currentIndex == 3
                            ? const Color(0xFF0D6FB0)
                            : Colors.grey[600],
                        size: 22,
                      ),
                      if (_currentIndex == 3)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          height: 4,
                          width: 4,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0D6FB0),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
                label: 'حسابي',
                activeIcon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D6FB0).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.person,
                        color: const Color(0xFF0D6FB0),
                        size: 22,
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        height: 4,
                        width: 4,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0D6FB0),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // ALTERNATIVE SIMPLER VERSION (if you prefer cleaner look):
      //
      // bottomNavigationBar: BottomNavigationBar(
      //   currentIndex: _currentIndex,
      //   onTap: (index) {
      //     setState(() => _currentIndex = index);
      //     switch (index) {
      //       case 0:
      //         Navigator.pushReplacementNamed(context, Routes.dashboard);
      //         break;
      //       case 1:
      //         Navigator.pushReplacementNamed(context, Routes.courseList);
      //         break;
      //       case 2:
      //         Navigator.pushReplacementNamed(context, Routes.leaderboard);
      //         break;
      //       case 3:
      //         Navigator.pushReplacementNamed(context, Routes.profile);
      //         break;
      //     }
      //   },
      //   type: BottomNavigationBarType.fixed,
      //   backgroundColor: Colors.white,
      //   selectedItemColor: const Color(0xFF0D6FB0),
      //   unselectedItemColor: Colors.grey[600],
      //   selectedLabelStyle: const TextStyle(
      //     fontSize: 11,
      //     fontWeight: FontWeight.bold,
      //   ),
      //   unselectedLabelStyle: const TextStyle(
      //     fontSize: 10,
      //   ),
      //   elevation: 10,
      //   items: [
      //     BottomNavigationBarItem(
      //       icon: Icon(
      //         _currentIndex == 0 ? Icons.home : Icons.home_outlined,
      //         size: 24,
      //       ),
      //       label: 'الرئيسية',
      //     ),
      //     BottomNavigationBarItem(
      //       icon: Icon(
      //         _currentIndex == 1 ? Icons.school : Icons.school_outlined,
      //         size: 24,
      //       ),
      //       label: 'الدروس',
      //     ),
      //     BottomNavigationBarItem(
      //       icon: Icon(
      //         _currentIndex == 2 ? Icons.leaderboard : Icons.leaderboard_outlined,
      //         size: 24,
      //       ),
      //       label: 'التصنيف',
      //     ),
      //     BottomNavigationBarItem(
      //       icon: Icon(
      //         _currentIndex == 3 ? Icons.person : Icons.person_outline,
      //         size: 24,
      //       ),
      //       label: 'حسابي',
      //     ),
      //   ],
      // ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Flexible(
      // ← Changed from Expanded to Flexible
      fit: FlexFit.tight, // ← ensures it fills available space without overflow
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(minHeight: 100),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                Flexible(
                  // ← Added Flexible here for the value text
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueBanner(BuildContext context, Map<String, dynamic> data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F4FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '+${data['remaining_lessons'] ?? 0} دروس متبقية',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: Color(0xFF0D6FB0),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'استمر من حيث توقفت',
                  style: TextStyle(fontSize: 15),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        Routes.lessons,
                        arguments: {
                          'course_id': data['course_id'],
                          'highlight_lesson_id': data['lesson_id'],
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D6FB0),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      'استمر الآن',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.play_circle_fill,
              size: 42,
              color: Color(0xFF0D6FB0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F4FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'اكتشف مستواك الحقيقي 🎯',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFF0D6FB0),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'ابدأ اختبار تحديد المستوى الآن لنقدم لك محتوى مناسب 100%',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[800],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, Routes.assessment),
                    icon: const Icon(Icons.quiz, size: 18),
                    label: const Text(
                      'ابدأ الاختبار الآن',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D6FB0),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.psychology,
              size: 40,
              color: Color(0xFF0D6FB0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> item) {
    final bool isUnlocked = item['is_published'] ?? false;
    return Container(
      width: 260,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: isUnlocked
                ? (item['image_url'] != null &&
                          item['image_url'].toString().isNotEmpty)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            item['image_url'].toString(),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(
                                Icons.broken_image,
                                size: 48,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        )
                      : const Center(
                          child: Icon(
                            Icons.image,
                            size: 48,
                            color: Color(0xFF0D6FB0),
                          ),
                        )
                : const Center(
                    child: Icon(Icons.lock, size: 48, color: Colors.grey),
                  ),
          ),
          const SizedBox(height: 12),
          Text(
            item['title']?.toString() ?? 'بدون عنوان',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            item['subtitle']?.toString() ?? '',
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.schedule, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    item['duration']?.toString() ?? '-',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.star, size: 14, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(
                    item['rating']?.toString() ?? '-',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
