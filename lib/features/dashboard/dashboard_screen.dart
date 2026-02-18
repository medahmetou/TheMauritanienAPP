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

  // متغيرات جديدة لنافذة الترحيب
  bool _showWelcomeDialog = false;
  bool _welcomeDialogShownThisSession = false;

  @override
  void initState() {
    super.initState();
    _futureData = _loadDashboard();
    _checkIfNewUser();
  }

  // دالة _checkIfNewUser المعدلة
  Future<void> _checkIfNewUser() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenWelcomeDialog =
        prefs.getBool('has_seen_welcome_dialog') ?? false;
    final hasSeenAssessmentDialog =
        prefs.getBool('has_seen_assessment_dialog') ?? false;

    if (!hasSeenWelcomeDialog) {
      setState(() {
        _showWelcomeDialog = true;
      });
    } else if (!hasSeenAssessmentDialog) {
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

  // دالة جديدة لحساب "استمرار المشاهدة" يدوياً
  Map<String, dynamic>? _calculateContinueData(List<dynamic> courses) {
    if (courses.isEmpty) return null;

    // ترتيب الكورسات حسب order (مفترض أنها مرتبة)
    courses.sort((a, b) => (a['order'] ?? 0).compareTo(b['order'] ?? 0));

    for (var course in courses) {
      // نتحقق إذا كان الكورس مفتوحاً
      if (course['is_unlocked'] != true) continue;

      final int courseId = course['id'];

      // نجلب قائمة الدروس لهذا الكورس (سنقوم بطلبها بشكل منفصل)
      // لكن لتبسيط الأمور، سنفترض أننا نحتاج دالة إضافية
      // لهذا سنضيف دالة مساعدة في ApiService
    }

    // في حال لم نجد شيئاً
    return null;
  }

  // دالة جديدة لجلب أول درس غير مكتمل من الكورس
  Future<Map<String, dynamic>?> _getFirstIncompleteLesson(int courseId) async {
    try {
      final lessons = await ApiService.getLessonsForCourse(courseId);

      // ترتيب الدروس حسب order
      lessons.sort((a, b) => (a['order'] ?? 0).compareTo(b['order'] ?? 0));

      for (var lesson in lessons) {
        // إذا كان الدرس مفتوحاً وغير مكتمل
        if (lesson['is_unlocked'] == true && lesson['is_completed'] == false) {
          return {
            'course_id': courseId,
            'lesson_id': lesson['id'],
            'lesson_title': lesson['title'],
            'remaining_lessons': _countRemainingLessons(
              lessons,
              lesson['order'],
            ),
          };
        }
      }

      return null;
    } catch (e) {
      print('Error fetching lessons for course $courseId: $e');
      return null;
    }
  }

  // دالة مساعدة لحساب عدد الدروس المتبقية
  int _countRemainingLessons(List<dynamic> lessons, int currentLessonOrder) {
    int count = 0;
    for (var lesson in lessons) {
      if (lesson['order'] > currentLessonOrder &&
          lesson['is_unlocked'] == false) {
        count++;
      }
    }
    return count;
  }

  // دالة جديدة لعرض بانر استمرار المشاهدة
  Widget? _buildContinueLearningWidget(List<dynamic> courses) {
    if (courses.isEmpty) return null;

    return FutureBuilder<Map<String, dynamic>?>(
      future: _findFirstIncompleteLesson(courses),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          final data = snapshot.data!;
          return Column(
            children: [
              _buildContinueBanner(context, data),
              const SizedBox(height: 28),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  // دالة جديدة للبحث عن أول درس غير مكتمل في جميع الكورسات
  Future<Map<String, dynamic>?> _findFirstIncompleteLesson(
    List<dynamic> courses,
  ) async {
    // ترتيب الكورسات حسب order
    courses.sort((a, b) => (a['order'] ?? 0).compareTo(b['order'] ?? 0));

    for (var course in courses) {
      if (course['is_unlocked'] != true) continue;

      try {
        final lessons = await ApiService.getLessonsForCourse(course['id']);

        // ترتيب الدروس حسب order
        lessons.sort((a, b) => (a['order'] ?? 0).compareTo(b['order'] ?? 0));

        for (var lesson in lessons) {
          if (lesson['is_unlocked'] == true &&
              lesson['is_completed'] == false) {
            // حساب عدد الدروس المتبقية
            int remaining = 0;
            for (var l in lessons) {
              if (l['order'] > lesson['order'] && l['is_unlocked'] == false) {
                remaining++;
              }
            }

            return {
              'course_id': course['id'],
              'lesson_id': lesson['id'],
              'lesson_title': lesson['title'],
              'remaining_lessons': remaining,
            };
          }
        }
      } catch (e) {
        print('Error loading lessons for course ${course['id']}: $e');
        continue;
      }
    }

    return null;
  }

  // دالة جديدة لعرض بانر التقييم
  Widget _buildAssessmentBannerWithButton(BuildContext context) {
    return Column(
      children: [_buildAssessmentBanner(context), const SizedBox(height: 28)],
    );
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

            final bool assessmentNeeded = data['assessment_needed'] ?? false;

            // Show welcome dialog first, then assessment dialog
            if (_showWelcomeDialog && !_welcomeDialogShownThisSession) {
              _welcomeDialogShownThisSession = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _showWelcomeDialogNow();
              });
            } else if (_showAssessmentDialog && !_dialogShownThisSession) {
              _dialogShownThisSession = true;
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                final prefs = await SharedPreferences.getInstance();

                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => AlertDialog(
                    title: const Text('ابدأ اختبار تحديد المستوى'),
                    content: const Text(
                      'الآن بعد أن تعرفت على التطبيق، حان وقت اختبار تحديد المستوى!\n\n'
                      'هذا الاختبار سيساعدنا على تقديم المحتوى المناسب لك.',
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

                  // Stats row
                  SizedBox(
                    height: 110,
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

                  // Continue learning banner (محسوبة يدوياً)
                  if (!assessmentNeeded)
                    FutureBuilder<Widget?>(
                      future: _findFirstIncompleteLesson(courses).then((data) {
                        if (data != null) {
                          return _buildContinueBanner(context, data);
                        }
                        return null;
                      }),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const SizedBox(
                            height: 120,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (snapshot.hasData && snapshot.data != null) {
                          return Column(
                            children: [
                              snapshot.data!,
                              const SizedBox(height: 28),
                            ],
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    )
                  else
                    _buildAssessmentBannerWithButton(context),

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
                            if (courses[index]['is_unlocked'] ?? false) {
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

      // Bottom Navigation Bar (بدون تغيير)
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
            selectedItemColor: const Color(0xFF0D6FB0),
            unselectedItemColor: Colors.grey[600],
            selectedLabelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFamily: 'Cairo',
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
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Flexible(
      fit: FlexFit.tight,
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
                  '${data['remaining_lessons'] ?? 0} دروس متبقية في هذا الكورس',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: Color(0xFF0D6FB0),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'استمر في "${data['lesson_title'] ?? 'الدرس'}"',
                  style: const TextStyle(fontSize: 15),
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
    final bool isUnlocked = item['is_unlocked'] ?? false;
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

  // دالة جديدة لعرض نافذة الترحيب (من الإضافة السابقة)
  void _showWelcomeDialogNow() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFF0D6FB0).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.waving_hand,
                  size: 48,
                  color: Color(0xFF0D6FB0),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'مرحباً بك في الموريتاني! 🎉',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D6FB0),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'دليل سريع لتبدأ رحلتك التعليمية',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildGuideItem(
                        icon: Icons.menu_book,
                        title: 'الدورات والدروس',
                        description:
                            'كل دورة تحتوي على دروس متسلسلة. أول دورة وأول درس مفتوحان لك مباشرة.',
                      ),
                      _buildGuideItem(
                        icon: Icons.lock_open,
                        title: 'كيف تفتح الدروس التالية؟',
                        description:
                            'عند إكمال درس بنجاح (80% في الاختبار)، يُفتح الدرس التالي تلقائياً.',
                      ),
                      _buildGuideItem(
                        icon: Icons.stars,
                        title: 'النقاط (XP) والمستويات',
                        description:
                            'كل درس تكتمله = 10 نقاط. كل 1000 نقطة = مستوى جديد!',
                      ),
                      _buildGuideItem(
                        icon: Icons.emoji_events,
                        title: 'لوحة المتصدرين',
                        description:
                            'تنافس مع الآخرين وارتقِ في الترتيب بناءً على نقاطك.',
                      ),
                      _buildGuideItem(
                        icon: Icons.favorite,
                        title: 'المفضلة',
                        description:
                            'اضغط على القلب ♥ في أي درس لإضافته إلى المفضلة والعودة إليه لاحقاً.',
                      ),
                      _buildGuideItem(
                        icon: Icons.quiz,
                        title: 'اختبار تحديد المستوى',
                        description:
                            'بعد هذه النافذة، سيظهر لك اختبار قصير لتحديد مستواك الحقيقي.',
                        highlight: true,
                      ),
                      _buildGuideItem(
                        icon: Icons.play_circle,
                        title: 'استمرار المشاهدة',
                        description:
                            'يمكنك العودة لإكمال الدرس الذي توقفت عنده من البانر الأزرق في الصفحة الرئيسية.',
                      ),
                      _buildGuideItem(
                        icon: Icons.navigation,
                        title: 'التنقل بين الصفحات',
                        description:
                            'استخدم القائمة السفلية للتنقل بين: الرئيسية، الدروس، المتصدرين، حسابك.',
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.amber.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.lightbulb, color: Colors.amber[700]),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'نصيحة: ابدأ بالدرس الأول ثم تابع بالترتيب. كل درس يبني على الذي قبله!',
                                style: TextStyle(
                                  color: Colors.amber[800],
                                  fontWeight: FontWeight.w500,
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
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('has_seen_welcome_dialog', true);

                    Navigator.pop(context);

                    setState(() {
                      _showWelcomeDialog = false;
                      if (prefs.getBool('has_seen_assessment_dialog') ==
                          false) {
                        _showAssessmentDialog = true;
                      }
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D6FB0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'فهمت، لنبدأ الرحلة! 🚀',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // دالة مساعدة لبناء عناصر الدليل
  Widget _buildGuideItem({
    required IconData icon,
    required String title,
    required String description,
    bool highlight = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFE8F4FF) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? const Color(0xFF0D6FB0) : Colors.grey.shade200,
          width: highlight ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: highlight
                  ? const Color(0xFF0D6FB0).withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: highlight ? const Color(0xFF0D6FB0) : Colors.grey.shade700,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: highlight ? const Color(0xFF0D6FB0) : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    height: 1.4,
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
