import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/auth/login_screen.dart'; // ← required for navigation
import 'package:the_mouritanien_app/features/profile/widgets/edii_profile.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/services/api_service.dart'; // ← for logout method
import 'package:shared_preferences/shared_preferences.dart';
import 'package:the_mouritanien_app/features/progress/progress_screen.dart';

class ProfileOptionsList extends StatefulWidget {
  const ProfileOptionsList({super.key});

  @override
  State<ProfileOptionsList> createState() => _ProfileOptionsListState();
}

class _ProfileOptionsListState extends State<ProfileOptionsList> {
  bool _dailyNotifications = true;
  int _weeklyGoal = 5; // Default: 5 lessons per week

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _dailyNotifications = prefs.getBool('daily_notifications') ?? true;
      _weeklyGoal = prefs.getInt('weekly_goal') ?? 5;
    });
  }

  Future<void> _saveDailyNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('daily_notifications', value);
    setState(() {
      _dailyNotifications = value;
    });
  }

  Future<void> _saveWeeklyGoal(int goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('weekly_goal', goal);
    setState(() {
      _weeklyGoal = goal;
    });
  }

  void _showGoalSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("أهداف التعلم الأسبوعية"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("كم درس تريد إكماله أسبوعياً؟"),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10, // horizontal space between buttons
              runSpacing: 10, // vertical space if it wraps
              alignment: WrapAlignment.center,
              children: [3, 5, 7, 10]
                  .map(
                    (goal) => ElevatedButton(
                      onPressed: () {
                        _saveWeeklyGoal(goal);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "تم تعيين الهدف: $goal دروس أسبوعياً",
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _weeklyGoal == goal
                            ? Colors.blue
                            : Colors.grey[300],
                        foregroundColor: _weeklyGoal == goal
                            ? Colors.white
                            : Colors.black,
                      ),
                      child: Text("$goal"),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("إلغاء"),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method for real logout
  Future<void> _handleLogout(BuildContext context) async {
    try {
      // Clear token
      await ApiService.logout();

      if (!context.mounted) return;

      // Optional success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تسجيل الخروج بنجاح'),
          backgroundColor: Colors.green,
        ),
      );

      // Clear navigation stack and go to login
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ أثناء تسجيل الخروج: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("الحساب"),
        _buildOptionItem(
          icon: Icons.manage_accounts_outlined,
          title: "تعديل الملف الشخصي",
          subtitle: "تغيير الاسم، الصورة، وكلمة السر",
          iconColor: Colors.blue,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EditProfileScreen(),
              ),
            );
          },
        ),

        const SizedBox(height: 10),

        _buildSectionTitle("التقدم والإنجازات"),

        _buildOptionItem(
          icon: Icons.trending_up_rounded,
          title: "التقدم والإنجازات",
          subtitle: "رؤية مستواك ونقاطك وإنجازاتك",
          iconColor: Colors.purple,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProgressScreen()),
            );
          },
        ),

        const SizedBox(height: 10),

        _buildSectionTitle("الإعدادات العامة"),

        // REPLACED: Dark Mode with Daily Notifications
        _buildSwitchItem(
          icon: Icons.notifications_active_outlined,
          title: "إشعارات الدرس اليومي",
          subtitle: "تذكير يومي بمواصلة التعلم",
          iconColor: Colors.orange,
          value: _dailyNotifications,
          onChanged: (val) {
            _saveDailyNotifications(val);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  val
                      ? "تم تفعيل الإشعارات اليومية"
                      : "تم إيقاف الإشعارات اليومية",
                ),
              ),
            );
          },
        ),

        // REPLACED: Language with Learning Goals
        _buildOptionItem(
          icon: Icons.flag_outlined,
          title: "أهداف التعلم",
          subtitle: "الهدف: $_weeklyGoal درس أسبوعياً",
          iconColor: Colors.green,
          onTap: () => _showGoalSelector(context),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Divider(),
        ),

        _buildOptionItem(
          icon: Icons.logout_rounded,
          title: "تسجيل الخروج",
          iconColor: Colors.red,
          textColor: Colors.red,
          showTrailing: false,
          onTap: () => _handleLogout(context),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildOptionItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color iconColor,
    Color textColor = Colors.black,
    bool showTrailing = true,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w500, color: textColor),
      ),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: showTrailing
          ? const Icon(Icons.arrow_forward_ios, size: 14)
          : null,
    );
  }

  Widget _buildSwitchItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color iconColor,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      onTap: null,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}
