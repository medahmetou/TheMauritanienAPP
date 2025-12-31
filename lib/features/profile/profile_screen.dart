import 'package:flutter/material.dart';
import 'widgets/user_header.dart';
import 'user_model.dart';
import 'widgets/learningProgressCard.dart';
import 'widgets/profile_options_list.dart';
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mockUser = UserModel(
      name:"الشيخ حم", 
      email:"cheikhHama20gmail.com",
      imageUrl: "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?fm=jpg&q=60&w=3000&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8dXNlciUyMHByb2ZpbGV8ZW58MHx8MHx8fDA%3D",
      level: 5,
      xp: 120,
      progress: 0.65,
      streak: 3,
      );
    return Scaffold(
      appBar: AppBar(title: const Text('الملف الشخصي')),
      body: SingleChildScrollView(
        child: Column(
        children: [
          UserHeader(name: mockUser.name, email: mockUser.email, imageUrl: mockUser.imageUrl,),
          LearningProgressCard(level:mockUser.level, progress: mockUser.progress, streak: mockUser.streak, xp: mockUser.xp),
          ProfileOptionsList(),
        ],
      )
      )
    );
  }
}
