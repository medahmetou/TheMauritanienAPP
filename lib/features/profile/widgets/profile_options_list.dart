import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/auth/login_screen.dart'; // ← required for navigation
import 'package:the_mouritanien_app/features/profile/widgets/edii_profile.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/services/api_service.dart'; // ← for logout method

class ProfileOptionsList extends StatelessWidget {
  const ProfileOptionsList({super.key});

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

        _buildSectionTitle("الإعدادات العامة"),

        _buildSwitchItem(
          icon: Icons.dark_mode_outlined,
          title: "الوضع الليلي",
          iconColor: Colors.purple,
          value: false,
          onChanged: (val) {
            // TODO: implement dark mode toggle later
          },
        ),

        _buildOptionItem(
          icon: Icons.language_outlined,
          title: "اللغة",
          subtitle: "العربية (الحسانية)",
          iconColor: Colors.green,
          onTap: () {
            // TODO: implement language selector later
          },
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
          onTap: () => _handleLogout(context), // ← this now works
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
    required Color iconColor,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}
