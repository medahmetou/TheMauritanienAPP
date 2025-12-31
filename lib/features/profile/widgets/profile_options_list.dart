import 'package:flutter/material.dart';
import 'edii_profile.dart';

class ProfileOptionsList extends StatelessWidget {
  const ProfileOptionsList({super.key});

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
              MaterialPageRoute(builder:(context) => const EditProfileScreen()));
          },
        ),

        const SizedBox(height: 10),

        _buildSectionTitle("الإعدادات العامة"),
        
       
        _buildSwitchItem(
          icon: Icons.dark_mode_outlined,
          title: "الوضع الليلي",
          iconColor: Colors.purple,
          value: false,
          onChanged: (val) {},
        ),

        _buildOptionItem(
          icon: Icons.language_outlined,
          title: "اللغة",
          subtitle: "العربية (الحسانية)",
          iconColor: Colors.green,
          onTap: () {},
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
          onTap: () {},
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
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w500, color: textColor)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: showTrailing ? const Icon(Icons.arrow_forward_ios, size: 14) : null,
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