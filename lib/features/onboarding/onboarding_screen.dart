import 'package:flutter/material.dart';
import 'onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int currentIndex = 0;

  final pages = [
    {
      'image': 'assets/images/onboarding1.jpeg',
      'desc': 'دروس قصيرة، تمارين، واختبارات مباشرة',
    },
    {
      'image': 'assets/images/onboarding2.jpeg',
      'desc': 'تعلم البرمجه خطوة بخطوة بالحسانية',
    },
    {
      'image': 'assets/images/onboarding3.jpeg',
      'desc': 'نقاط، وترتيب بين المتعلمين',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [

            /// 🔹 اسم التطبيق + اللوقو
            const SizedBox(height: 16),
            Column(
              children: [
                Image.asset(
                  'assets/images/logo.png', // غيّرها لاحقًا
                  height: 60,
                ),
                const SizedBox(height: 8),
                const Text(
                  'MouriLingo',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            /// 🔹 صفحات Onboarding
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() => currentIndex = index);
                },
                itemBuilder: (_, index) {
                  final page = pages[index];
                  return OnboardingPage(
                    image: page['image']!,
                    description: page['desc']!,
                  );
                },
              ),
            ),

            /// 🔹 النقاط
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                (i) => Container(
                  margin: const EdgeInsets.all(6),
                  width: currentIndex == i ? 14 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentIndex == i
                        ? Colors.blue
                        : Colors.grey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// 🔹 الزر
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (currentIndex == pages.length - 1) {
                      Navigator.pushReplacementNamed(context, '/signup');
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.ease,
                      );
                    }
                  },
                  child: Text(
                    currentIndex == pages.length - 1
                        ? 'إنشاء حساب'
                        : 'التالي',
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}