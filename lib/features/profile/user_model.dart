
class UserModel {
  final String name;
  final String email;
  final String imageUrl;
  final int level;
  final int xp;
  final double progress;
  final int streak;

  

  UserModel({
    required this.name,
    required this.email,
    required this.imageUrl,
    required this.level,
    required this.xp,
    required this.progress,
    required this.streak
  });
}