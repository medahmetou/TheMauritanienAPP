class UserProfileModel {
  final String fullName;
  final String email;
  final String? profileImageUrl; // will be ignored / static
  final int currentLevel;
  final int totalXp;
  final int learningStreak;
  // You can add more fields later (created_at, etc.)

  UserProfileModel({
    required this.fullName,
    required this.email,
    this.profileImageUrl,
    required this.currentLevel,
    required this.totalXp,
    required this.learningStreak,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      profileImageUrl: json['profile_image_url'] as String?,
      currentLevel: json['current_level'] as int? ?? 1,
      totalXp: json['total_xp'] as int? ?? 0,
      learningStreak: json['learning_streak'] as int? ?? 0,
    );
  }
}
