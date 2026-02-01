import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart';
import 'package:the_mouritanien_app/services/api_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late Future<Map<String, dynamic>> _leaderboardFuture;
  bool _isLoading = true;
  Map<String, dynamic>? _leaderboardData;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _leaderboardFuture = _loadLeaderboardData();
  }

  Future<Map<String, dynamic>> _loadLeaderboardData() async {
    try {
      print('DEBUG: Loading leaderboard data...');
      final data = await ApiService.getLeaderboardData();
      print('DEBUG: Data received: ${data.keys}');

      setState(() {
        _isLoading = false;
        _leaderboardData = data;
        _errorMessage = '';
      });
      return data;
    } catch (e) {
      print('DEBUG: Error loading leaderboard: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
      // Return empty data structure to prevent crashes
      return {
        'current_user': {
          'rank': 999,
          'xp': 0,
          'streak': 0,
          'lessons': 0,
          'estimated': true,
        },
        'leaderboard': [],
        'week_number': 21,
        'month': 2,
      };
    }
  }

  void _refreshLeaderboard() {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _leaderboardFuture = _loadLeaderboardData();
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
          'لوحة المتصدرين',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 2,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshLeaderboard,
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D5A27)),
        ),
      );
    }

    if (_errorMessage.isNotEmpty && _leaderboardData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              'خطأ في تحميل البيانات',
              style: TextStyle(fontSize: 18, color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _errorMessage.length > 100
                    ? '${_errorMessage.substring(0, 100)}...'
                    : _errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                maxLines: 3,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _refreshLeaderboard,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D5A27),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'إعادة المحاولة',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    // Use fallback data if _leaderboardData is null
    final data =
        _leaderboardData ??
        {
          'current_user': {
            'rank': 999,
            'xp': 0,
            'streak': 0,
            'lessons': 0,
            'estimated': true,
          },
          'leaderboard': [],
          'week_number': 21,
          'month': 2,
        };

    try {
      final currentUser = (data['current_user'] ?? {}) as Map<String, dynamic>;
      final leaderboard = (data['leaderboard'] ?? []) as List<dynamic>;
      final weekNumber = (data['week_number'] ?? 1) as int;
      final month = (data['month'] ?? 1) as int;

      return Container(
        color: Colors.grey[50],
        child: RefreshIndicator(
          color: const Color(0xFF2D5A27),
          onRefresh: () async {
            _refreshLeaderboard();
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildCurrentUserCard(currentUser),
              const SizedBox(height: 20),
              _buildLeaderboardHeader(weekNumber, month),
              const SizedBox(height: 10),
              _buildLeaderboardList(leaderboard),
              const SizedBox(height: 20),
              _buildInfoSection(),
            ],
          ),
        ),
      );
    } catch (e) {
      print('DEBUG: UI rendering error: $e');
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber, color: Colors.orange, size: 64),
            const SizedBox(height: 16),
            const Text(
              'خطأ في عرض البيانات',
              style: TextStyle(
                fontSize: 18,
                color: Color.fromARGB(255, 229, 112, 112),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'تفاصيل الخطأ: $e',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                maxLines: 3,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _refreshLeaderboard,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D5A27),
              ),
              child: const Text(
                'إعادة المحاولة',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildCurrentUserCard(Map<String, dynamic> currentUser) {
    final rank = currentUser['rank'] as int? ?? 999;
    final xp = currentUser['xp'] as int? ?? 0;
    final streak = currentUser['streak'] as int? ?? 0;
    final lessons = currentUser['lessons'] as int? ?? 0;
    final isEstimated = currentUser['estimated'] as bool? ?? false;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'موقعك الحالي',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '#$rank',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D5A27),
                          ),
                        ),
                        if (isEstimated)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Text(
                              '(تقديري)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange[700],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.workspace_premium,
                        color: Colors.amber[700],
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$xp XP',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.green[800],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatItem(
                  'الدروس المكتملة',
                  '$lessons',
                  Icons.check_circle,
                ),
                _buildStatItem(
                  'أيام التوالي',
                  '$streak',
                  Icons.local_fire_department,
                ),
                _buildStatItem('المستوى', '${xp ~/ 1000}', Icons.emoji_events),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF2D5A27), size: 24),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildLeaderboardHeader(int weekNumber, int month) {
    final monthNames = [
      '',
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];

    final monthName = (month >= 1 && month <= 12)
        ? monthNames[month]
        : 'غير معروف';

    return Row(
      children: [
        const Icon(Icons.leaderboard, color: Color(0xFF2D5A27), size: 24),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'أفضل اللاعبين',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'الأسبوع $weekNumber - $monthName',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF2D5A27),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'الأسبوع $weekNumber',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardList(List<dynamic> leaderboard) {
    if (leaderboard.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 64,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            const Text(
              'لا توجد بيانات بعد',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              'ابدأ التعلم لتصبح من المتصدرين!',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: leaderboard
          .asMap()
          .entries
          .map((entry) => _buildLeaderboardItem(entry.value, entry.key))
          .toList(),
    );
  }

  Widget _buildLeaderboardItem(Map<String, dynamic> entry, int index) {
    try {
      final rank = entry['rank'] as int? ?? (index + 1);
      final name = entry['full_name'] as String? ?? 'مستخدم ${index + 1}';
      final xp = entry['xp'] as int? ?? 0;
      final lessons = entry['completed_lessons'] as int? ?? 0;
      final streak = entry['streak_days'] as int? ?? 0;
      final isCurrentUser = entry['is_current_user'] as bool? ?? false;

      Color rankColor;
      IconData? rankIcon;

      if (rank == 1) {
        rankColor = Colors.amber;
        rankIcon = Icons.emoji_events;
      } else if (rank == 2) {
        rankColor = Colors.grey[400]!;
        rankIcon = Icons.workspace_premium;
      } else if (rank == 3) {
        rankColor = Colors.orange[300]!;
        rankIcon = Icons.workspace_premium;
      } else {
        rankColor = Colors.grey[300]!;
      }

      return Card(
        margin: const EdgeInsets.only(bottom: 10),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: isCurrentUser
              ? const BorderSide(color: Color(0xFF2D5A27), width: 2)
              : BorderSide.none,
        ),
        color: isCurrentUser ? const Color(0xFFF0F9F0) : Colors.white,
        child: ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: rankColor, shape: BoxShape.circle),
            child: Center(
              child: rankIcon != null
                  ? Icon(rankIcon, color: Colors.white, size: 20)
                  : Text(
                      '#$rank',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          title: Text(
            isCurrentUser ? 'أنت ($name)' : name,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isCurrentUser ? const Color(0xFF2D5A27) : Colors.black,
            ),
          ),
          subtitle: Text(
            '$xp نقطة | $lessons درس',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: Colors.orange[700],
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '$streak',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange[800],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      print('DEBUG: Error building leaderboard item $index: $e');
      return const SizedBox.shrink(); // Return empty widget on error
    }
  }

  Widget _buildInfoSection() {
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
              Icon(Icons.info, color: Colors.blue[700]),
              const SizedBox(width: 8),
              const Text(
                'معلومات',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoItem(
            'كيف يتم التصنيف؟',
            'يعتمد التصنيف على مجموع النقاط (XP) التي تكتسبها من إكمال الدروس والاختبارات.',
          ),
          const SizedBox(height: 8),
          _buildInfoItem(
            'كيف تزيد نقاطك؟',
            '• إكمال درس: +10 نقطة\n• اجتياز اختبار: +20 نقطة\n• التوالي اليومي: +5 نقاط إضافية يوميًا',
          ),
          const SizedBox(height: 8),
          _buildInfoItem(
            'التحديث',
            'يتم تحديث التصنيف كل أسبوع يوم الأحد الساعة 12:00 صباحًا.',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String title, String content) {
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
