import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart';
import 'package:the_mouritanien_app/services/api_service.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late Future<Map<String, dynamic>> _progressFuture;
  bool _isLoading = true;
  Map<String, dynamic>? _progressData;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _progressFuture = _loadProgressData();
  }

  Future<Map<String, dynamic>> _loadProgressData() async {
    try {
      final data = await ApiService.getUserProgress();
      setState(() {
        _isLoading = false;
        _progressData = data;
      });
      return data;
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
      rethrow;
    }
  }

  void _refreshProgress() {
    setState(() {
      _isLoading = true;
      _progressFuture = _loadProgressData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, Routes.dashboard);
          },
        ),
        title: const Text(
          'تقدمي وإنجازاتي',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 2,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshProgress,
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              'خطأ في تحميل البيانات',
              style: TextStyle(fontSize: 18, color: Colors.grey[700]),
            ),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _refreshProgress,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    if (_progressData == null) {
      return const Center(child: Text('لا توجد بيانات'));
    }

    final user = _progressData!['user'] as Map<String, dynamic>;
    final stats = _progressData!['stats'] as Map<String, dynamic>;
    final courseProgress = _progressData!['course_progress'] as List<dynamic>;
    final recentActivity = _progressData!['recent_activity'] as List<dynamic>;
    final levelProgress =
        _progressData!['level_progress'] as Map<String, dynamic>;

    return Container(
      color: Colors.grey[50],
      child: RefreshIndicator(
        onRefresh: () async {
          _refreshProgress();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildLevelCard(user, levelProgress),
            const SizedBox(height: 20),
            _buildProgressStats(stats),
            if (courseProgress.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildCourseProgress(courseProgress),
            ],
            if (recentActivity.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildRecentActivity(recentActivity),
            ],
            const SizedBox(height: 20),
            _buildAchievementsInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(
    Map<String, dynamic> user,
    Map<String, dynamic> levelProgress,
  ) {
    final currentLevel = user['current_level'] as int;
    final totalXp = user['total_xp'] as int;
    final progressPercentage = levelProgress['progress_percentage'] as int;
    final xpToNextLevel = levelProgress['xp_to_next_level'] as int;
    final nextLevelXp = levelProgress['next_level_xp'] as int;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المستوى الحالي',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2D5A27), Color(0xFF4CAF50)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Text(
                      '$currentLevel',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getLevelTitle(currentLevel),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: LinearProgressIndicator(
                              value: progressPercentage / 100,
                              backgroundColor: Colors.grey[200],
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF2D5A27),
                              ),
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '$progressPercentage%',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$totalXp / $nextLevelXp نقطة للمستوى التالي',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      if (xpToNextLevel > 0)
                        Text(
                          'تحتاج $xpToNextLevel نقطة للوصول للمستوى ${currentLevel + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.green[700],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getLevelTitle(int level) {
    if (level < 3) return 'مبتدئ';
    if (level < 6) return 'متوسط';
    if (level < 10) return 'متقدم';
    return 'خبير';
  }

  Widget _buildProgressStats(Map<String, dynamic> stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'إحصائيات التقدم',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 16) / 2;

            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: itemWidth,
                  child: _buildStatCard(
                    'الأيام المتتالية',
                    '${stats['current_streak']}',
                    Icons.local_fire_department,
                    Colors.deepOrange,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _buildStatCard(
                    'إجمالي النقاط',
                    '${stats['completed_lessons'] * 10}',
                    Icons.star,
                    Colors.amber,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _buildStatCard(
                    'الدروس المكتملة',
                    '${stats['completed_lessons']}',
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _buildStatCard(
                    'الساعات المخصصة',
                    '${stats['total_watched_hours']}',
                    Icons.timer,
                    Colors.blue,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 14, // 🔥 reduced vertical padding
          horizontal: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // 🔥 critical
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 28, // 🔥 slightly smaller
            ),

            const SizedBox(height: 6),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 4),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The rest of your code remains 100% unchanged
  Widget _buildCourseProgress(List<dynamic> courseProgress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'تقدم الدورات',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...courseProgress
            .map((course) => _buildCourseProgressItem(course))
            .toList(),
      ],
    );
  }

  Widget _buildCourseProgressItem(Map<String, dynamic> course) {
    final completed = course['completed'] as int;
    final total = course['total'] as int;
    final percentage = course['percentage'] as int;
    final title = course['course_title'] as String;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '$percentage%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: percentage >= 80
                        ? Colors.green[700]
                        : percentage >= 50
                        ? Colors.orange[700]
                        : Colors.red[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage >= 80
                    ? Colors.green
                    : percentage >= 50
                    ? Colors.orange
                    : Colors.red,
              ),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$completed / $total درس',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  percentage >= 100 ? 'مكتملة' : 'قيد التقدم',
                  style: TextStyle(
                    fontSize: 12,
                    color: percentage >= 100
                        ? Colors.green[700]
                        : Colors.blue[700],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(List<dynamic> recentActivity) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'النشاط الأخير',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: recentActivity
                  .map((activity) => _buildActivityItem(activity))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(Map<String, dynamic> activity) {
    final lessonTitle = activity['lesson_title'] as String;
    final courseTitle = activity['course_title'] as String;
    final xpEarned = activity['xp_earned'] as int;
    final completedAt = DateTime.parse(activity['completed_at'] as String);
    final timeAgo = _getTimeAgo(completedAt);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.check_circle, color: Colors.green[700], size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lessonTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  courseTitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.star, size: 12, color: Colors.amber[700]),
                    const SizedBox(width: 4),
                    Text(
                      '+$xpEarned',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.amber[800],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                timeAgo,
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) return 'الآن';
    if (difference.inMinutes < 60) return 'قبل ${difference.inMinutes} دقيقة';
    if (difference.inHours < 24) return 'قبل ${difference.inHours} ساعة';
    if (difference.inDays < 7) return 'قبل ${difference.inDays} يوم';
    if (difference.inDays < 30) return 'قبل ${difference.inDays ~/ 7} أسبوع';
    return 'قبل ${difference.inDays ~/ 30} شهر';
  }

  Widget _buildAchievementsInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.amber[700]),
              const SizedBox(width: 8),
              const Text(
                'نصائح للنجاح',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTipItem(
            'التوالي اليومي',
            'استمر في التعلم يوميًا للحفاظ على التوالي وكسب نقاط إضافية.',
          ),
          const SizedBox(height: 8),
          _buildTipItem(
            'إكمال الدروس',
            'احرص على إكمال جميع دروس الدورة للحصول على شهادة الإتمام.',
          ),
          const SizedBox(height: 8),
          _buildTipItem(
            'الاختبارات',
            'اختبر معلوماتك بعد كل درس لتعزيز التعلم وكسب نقاط إضافية.',
          ),
          const SizedBox(height: 8),
          _buildTipItem(
            'المستويات',
            'كل 1000 نقطة ترفعك مستوى جديد مع مكافآت خاصة.',
          ),
        ],
      ),
    );
  }

  Widget _buildTipItem(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          content,
          style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.4),
        ),
      ],
    );
  }
}
