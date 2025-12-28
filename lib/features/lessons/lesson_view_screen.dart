import 'package:flutter/material.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';

class LessonViewScreen extends StatefulWidget {
  const LessonViewScreen({super.key});

  @override
  State<LessonViewScreen> createState() => _LessonViewScreenState();
}

class _LessonViewScreenState extends State<LessonViewScreen> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  // Heart functionality variable
  bool isFavorited = false;

  @override
  void initState() {
    super.initState();
    // Replace this URL with your real lesson video URL
    _videoPlayerController = VideoPlayerController.networkUrl(
      Uri.parse(
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      ),
    );

    _videoPlayerController.initialize().then((_) {
      setState(() {
        _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController,
          autoPlay: false,
          looping: false,
          aspectRatio: _videoPlayerController.value.aspectRatio,
          placeholder: Container(
            color: Colors.black12,
            child: const Center(child: CircularProgressIndicator()),
          ),
          materialProgressColors: ChewieProgressColors(
            playedColor: const Color(0xFF0066FF),
            handleColor: const Color(0xFF0066FF),
            backgroundColor: Colors.grey,
            bufferedColor: Colors.lightBlue,
          ),
          showControls: true,
        );
      });
    });
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'مقدمة عن بايثون',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              isFavorited ? Icons.favorite : Icons.favorite_border,
              color: isFavorited ? Colors.red : Colors.black,
            ),
            onPressed: () {
              setState(() {
                isFavorited = !isFavorited;
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Video Player Card
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                height: 220,
                color: const Color(0xFFE3F2FF),
                child: _chewieController != null
                    ? Chewie(controller: _chewieController!)
                    : const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF0066FF),
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // Lesson Title
            const Text(
              'السلسلة الكاملة لتعلم بايثون',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            // Duration + Lessons + Rating
            Row(
              children: [
                Text(
                  '6h 30min • 28 lessons',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const Spacer(),
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                const Text(
                  '4.9',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Tabs (Only Description tab visible as requested)
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFF0066FF), width: 2),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'الوصف',
                        style: TextStyle(
                          color: Color(0xFF0066FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Rich Lesson Description in Arabic with Code Snippets
            const Text(
              'في هذه السلسلة سنبدأ من الصفر ونتعلم لغة بايثون بشكل احترافي خطوة بخطوة.\n\n'
              'بايثون هي واحدة من أقوى وأسهل لغات البرمجة في العالم، تستخدم في تطوير الويب، الذكاء الاصطناعي، تحليل البيانات، الأتمتة، والمزيد.\n\n'
              'سنغطي في هذه الدورة المواضيع التالية:\n'
              '• المتغيرات والأنواع البيانية\n'
              '• الجمل الشرطية (if, elif, else)\n'
              '• الحلقات (for و while)\n'
              '• الدوال (Functions)\n'
              '• القوائم والتوبل والديكشنري\n'
              '• البرمجة الكائنية (OOP)\n'
              '• التعامل مع الملفات\n'
              '• مكتبات شهيرة مثل NumPy و Pandas\n\n'
              'مثال بسيط على كود بايثون:',
              style: TextStyle(fontSize: 15, height: 1.6),
            ),

            const SizedBox(height: 16),

            // Code Snippet Example
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'print("مرحبا بالعالم!")\n\n'
                'name = "أحمد"\n'
                'age = 25\n\n'
                'if age >= 18:\n'
                '    print(f"{name} بالغ")\n'
                'else:\n'
                '    print(f"{name} قاصر")',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'سنشرح كل سطر بالتفصيل مع أمثلة عملية وتمارين تطبيقية في كل درس.\n\n'
              'هذه الدورة مناسبة للمبتدئين تمامًا ولا تحتاج أي خبرة سابقة في البرمجة.\n\n'
              'ابدأ الآن وكن مبرمج بايثون محترف في أسابيع قليلة!',
              style: TextStyle(fontSize: 15, height: 1.6),
            ),

            const SizedBox(height: 40),

            // Start Lesson Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // Optional: Auto-play video or navigate to full-screen player
                  if (_chewieController != null) {
                    _videoPlayerController.play();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0066FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'ابدأ الدرس',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
