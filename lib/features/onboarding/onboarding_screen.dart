// import 'package:flutter/material.dart';
// import 'onboarding_page.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({super.key});

//   @override
//   State<OnboardingScreen> createState() => _OnboardingScreenState();
// }

// class _OnboardingScreenState extends State<OnboardingScreen> {
//   final PageController _controller = PageController();
//   int currentIndex = 0;

//   // Replace with your backend host
//   final String backendHost = "http://10.0.2.2:8000"; // localhost Android emulator

//   final pages = [
//     {
//       'image': 'assets/images/onboarding1.jpeg',
//       'desc': 'دروس قصيرة، تمارين، واختبارات مباشرة',
//     },
//     {
//       'image': 'assets/images/onboarding2.jpeg',
//       'desc': 'تعلم البرمجه خطوة بخطوة بالحسانية',
//     },
//     {
//       'image': 'assets/images/onboarding3.jpeg',
//       'desc': 'نقاط، وترتيب بين المتعلمين',
//     },
//   ];

//   // دالة إرسال إجابات Onboarding للـ Backend
//   Future<void> completeOnboarding(String token) async {
//     final url = Uri.parse('$backendHost/api/auth/onboarding/complete/');

//     final answers = [
//       {"question_key": "goal", "answer_value": "Learn AI"},
//       {"question_key": "weekly_frequency", "answer_value": "3 times a week"},
//       {"question_key": "current_level", "answer_value": "Beginner"},
//       {"question_key": "daily_time", "answer_value": "30 minutes"},
//       {"question_key": "focus_area", "answer_value": "Python"},
//       {"question_key": "determined_level", "answer_value": "1"}
//     ];

//     final response = await http.post(
//       url,
//       headers: {
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer $token',
//       },
//       body: jsonEncode(answers),
//     );

//     if (response.statusCode != 200) {
//       throw Exception('Error completing onboarding: ${response.body}');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // هنا يمكنك تمرير token بعد Signup أو Login
//     final String token = "<YOUR_ACCESS_TOKEN>";

//     return Scaffold(
//       body: SafeArea(
//         child: Column(
//           children: [
//             const SizedBox(height: 16),
//             Column(
//               children: [
//                 Image.asset(
//                   'assets/images/logo.png', 
//                   height: 60,
//                 ),
//                 const SizedBox(height: 8),
//                 const Text(
//                   'MouriLingo',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//             Expanded(
//               child: PageView.builder(
//                 controller: _controller,
//                 itemCount: pages.length,
//                 onPageChanged: (index) {
//                   setState(() => currentIndex = index);
//                 },
//                 itemBuilder: (_, index) {
//                   final page = pages[index];
//                   return OnboardingPage(
//                     image: page['image']!,
//                     description: page['desc']!,
//                   );
//                 },
//               ),
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: List.generate(
//                 pages.length,
//                 (i) => Container(
//                   margin: const EdgeInsets.all(6),
//                   width: currentIndex == i ? 14 : 8,
//                   height: 8,
//                   decoration: BoxDecoration(
//                     color: currentIndex == i ? Colors.blue : Colors.grey,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24),
//               child: SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () async {
//                     if (currentIndex == pages.length - 1) {
//                       try {
//                         await completeOnboarding(token);
//                         Navigator.pushReplacementNamed(context, '/signup');
//                       } catch (e) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(content: Text('حدث خطأ: $e')),
//                         );
//                       }
//                     } else {
//                       _controller.nextPage(
//                         duration: const Duration(milliseconds: 300),
//                         curve: Curves.ease,
//                       );
//                     }
//                   },
//                   child: Text(
//                     currentIndex == pages.length - 1 ? 'إنشاء حساب' : 'التالي',
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//           ],
//         ),
//       ),
//     );
//   }
// }






// import 'package:flutter/material.dart';
// import 'onboarding_page.dart';

// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({super.key});

//   @override
//   State<OnboardingScreen> createState() => _OnboardingScreenState();
// }

// class _OnboardingScreenState extends State<OnboardingScreen> {
//   final PageController _controller = PageController();
//   int currentIndex = 0;

//   final pages = [
//     {
//       'image': 'assets/images/onboarding1.jpeg',
//       'desc': 'دروس قصيرة، تمارين، واختبارات مباشرة',
//     },
//     {
//       'image': 'assets/images/onboarding2.jpeg',
//       'desc': 'تعلم البرمجه خطوة بخطوة بالحسانية',
//     },
//     {
//       'image': 'assets/images/onboarding3.jpeg',
//       'desc': 'نقاط، وترتيب بين المتعلمين',
//     },
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: Column(
//           children: [

//             /// 🔹 اسم التطبيق + اللوقو
//             const SizedBox(height: 16),
//             Column(
//               children: [
//                 Image.asset(
//                   'assets/images/logo.png', // غيّرها لاحقًا
//                   height: 60,
//                 ),
//                 const SizedBox(height: 8),
//                 const Text(
//                   'MouriLingo',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),

//             /// 🔹 صفحات Onboarding
//             Expanded(
//               child: PageView.builder(
//                 controller: _controller,
//                 itemCount: pages.length,
//                 onPageChanged: (index) {
//                   setState(() => currentIndex = index);
//                 },
//                 itemBuilder: (_, index) {
//                   final page = pages[index];
//                   return OnboardingPage(
//                     image: page['image']!,
//                     description: page['desc']!,
//                   );
//                 },
//               ),
//             ),

//             /// 🔹 النقاط
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: List.generate(
//                 pages.length,
//                 (i) => Container(
//                   margin: const EdgeInsets.all(6),
//                   width: currentIndex == i ? 14 : 8,
//                   height: 8,
//                   decoration: BoxDecoration(
//                     color: currentIndex == i
//                         ? Colors.blue
//                         : Colors.grey,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//               ),
//             ),

//             const SizedBox(height: 20),

//             /// 🔹 الزر
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24),
//               child: SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     if (currentIndex == pages.length - 1) {
//                       Navigator.pushReplacementNamed(context, '/signup');
//                     } else {
//                       _controller.nextPage(
//                         duration: const Duration(milliseconds: 300),
//                         curve: Curves.ease,
//                       );
//                     }
//                   },
//                   child: Text(
//                     currentIndex == pages.length - 1
//                         ? 'إنشاء حساب'
//                         : 'التالي',
//                   ),
//                 ),
//               ),
//             ),

//             const SizedBox(height: 24),
//           ],
//         ),
//       ),
//     );
//   }
// }