import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/profile/widgets/user_header.dart';
import 'package:the_mouritanien_app/features/profile/widgets/learningprogresscard.dart';
import 'package:the_mouritanien_app/features/profile/widgets/profile_options_list.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart';
import 'package:the_mouritanien_app/services/api_service.dart';
import 'user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfileModel? _user;
  bool _isLoading = true;
  String? _error;

  static const String _staticAvatarUrl =
      "https://upload.wikimedia.org/wikipedia/commons/9/99/Sample_User_Icon.png";

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final data = await ApiService.getUserProfile();
      setState(() {
        _user = UserProfileModel.fromJson(data);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "حدث خطأ: $_error",
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadUserProfile,
                child: const Text("إعادة المحاولة"),
              ),
            ],
          ),
        ),
      );
    }

    // We have user data → show profile
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الملف الشخصي',
        ), // In the AppBar of profile_screen.dart, change:
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Instead of popping, navigate to dashboard
            Navigator.pushReplacementNamed(context, Routes.dashboard);
          },
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _loadUserProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              UserHeader(
                name: _user!.fullName,
                email: _user!.email,
                imageUrl: _staticAvatarUrl, // ← always static
              ),
              LearningProgressCard(
                level: _user!.currentLevel,
                progress: _calculateProgress(), // you can improve this logic
                streak: _user!.learningStreak,
                xp: _user!.totalXp,
              ),
              const ProfileOptionsList(),
            ],
          ),
        ),
      ),
    );
  }

  // Simple dummy progress calculation – improve based on your logic
  double _calculateProgress() {
    // Example: every 500 XP = 1 level progress
    return (_user!.totalXp % 500) / 500;
  }
}
