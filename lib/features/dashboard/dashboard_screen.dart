// lib/features/dashboard/dashboard_screen.dart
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

  @override
  void initState() {
    super.initState();
    _futureData = _loadDashboard();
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

            // Safe access - prevents crash if key missing/null
            final List<dynamic> courses = data['courses'] is List
                ? data['courses'] as List<dynamic>
                : [];

            final Map<String, dynamic>? continueData = data['continue_data'];
            final bool assessmentNeeded = data['assessment_needed'] ?? false;

            // Show level assessment dialog (once) when needed
            if (assessmentNeeded) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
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
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'إلغاء',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatItem('أيام الاستمرار', '$streak'),
                      _buildStatItem('دروس مكتملة', '$completedLessons'),
                      _buildStatItem('التقدم', progress),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Continue learning banner (priority when available)
                  if (!assessmentNeeded && continueData != null) ...[
                    _buildContinueBanner(context, continueData),
                    const SizedBox(height: 28),
                  ]
                  // Assessment banner (alternative when needed)
                  else if (assessmentNeeded) ...[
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
                          padding: EdgeInsets.zero, // keeps original layout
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
                            Navigator.pushNamed(
                              context,
                              Routes.lessons,
                              arguments: {'course_id': courses[index]['id']},
                            );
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

      // Bottom navigation (unchanged)
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, Routes.dashboard);
              break;
            case 1:
              Navigator.pushReplacementNamed(context, Routes.lessons);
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
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learn'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Library'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  // ── Helper Widgets ──────────────────────────────────────────────────────────

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.black54, fontSize: 13),
        ),
      ],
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
            child:
                (item['image_url'] != null &&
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
