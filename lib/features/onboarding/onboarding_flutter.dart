import 'package:flutter/material.dart';

class OnboardingFlutterScreen extends StatefulWidget {
  const OnboardingFlutterScreen({super.key});

  @override
  State<OnboardingFlutterScreen> createState() =>
      _OnboardingFlutterScreenState();
}

class _OnboardingFlutterScreenState extends State<OnboardingFlutterScreen> {
  final PageController _controller = PageController();
  int currentIndex = 0;

  final List<Map<String, String>> pages = [
    {
      'image': 'assets/images/onboarding1.jpeg',
      'desc': 'دروس قصيرة، تمارين، واختبارات مباشرة',
    },
    {
      'image': 'assets/images/onboarding2.jpeg',
      'desc': 'تعلم البرمجة خطوة بخطوة بالحسانية',
    },
    {
      'image': 'assets/images/onboarding3.jpeg',
      'desc': 'نقاط، وترتيب بين المتعلمين',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            
            if (currentIndex < pages.length - 1)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  child: const Text('تخطي', style: TextStyle(color: Colors.grey)),
                ),
              ),

            
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (index) => setState(() => currentIndex = index),
                itemBuilder: (_, index) {
                  final page = pages[index];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      
                      Image.asset(
                        page['image']!,
                        height: 260,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.image, size: 100),
                      ),
                      const SizedBox(height: 32),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          page['desc']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.all(6),
                  width: currentIndex == i ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentIndex == i ? const Color(0xFF0A6DB0) : Colors.grey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  if (currentIndex < pages.length - 1)
                    
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A6DB0),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.ease,
                          );
                        },
                        child: const Text('التالي', style: TextStyle(color: Colors.white)),
                      ),
                    )
                  else ...[
                    
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A6DB0),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(context, '/signup');
                        },
                        child: const Text('إنشاء حساب جديد', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/login');
                      },
                      child: const Text(
                        'لدي حساب بالفعل؟ تسجيل دخول',
                        style: TextStyle(color: Color(0xFF0A6DB0), fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}