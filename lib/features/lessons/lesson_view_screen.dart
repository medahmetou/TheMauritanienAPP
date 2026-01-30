// lib/features/lessons/lesson_view_screen.dart
import 'package:flutter/material.dart';
import 'package:chewie/chewie.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart';
import 'package:video_player/video_player.dart';
import 'package:the_mouritanien_app/services/api_service.dart';
import 'package:the_mouritanien_app/features/quiz/quiz_screen.dart'; // ← Add this import for QuizScreen
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class LessonViewScreen extends StatefulWidget {
  final int lessonId;

  const LessonViewScreen({super.key, required this.lessonId});

  @override
  State<LessonViewScreen> createState() => _LessonViewScreenState();
}

class _LessonViewScreenState extends State<LessonViewScreen> {
  late Future<Map<String, dynamic>> _futureLesson;
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  YoutubePlayerController? _youtubeController;

  // Heart functionality variable
  bool isFavorited = false;

  @override
  void initState() {
    super.initState();
    _futureLesson = ApiService.getLessonDetails(widget.lessonId);
    _futureLesson
        .then((lesson) {
          setState(() {
            isFavorited = lesson['is_favorited'] ?? false;
          });
          final videoUrl = lesson['video_url'];
          if (videoUrl != null &&
              (videoUrl.contains('youtu.be') ||
                  videoUrl.contains('youtube.com'))) {
            final videoId = YoutubePlayer.convertUrlToId(videoUrl);
            _youtubeController = YoutubePlayerController(
              initialVideoId: videoId ?? '',
              flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
            );
          } else {
            _videoPlayerController = VideoPlayerController.networkUrl(
              Uri.parse(
                videoUrl ??
                    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
              ),
            );

            _videoPlayerController!.initialize().then((_) {
              setState(() {
                _chewieController = ChewieController(
                  videoPlayerController: _videoPlayerController!,
                  autoPlay: false,
                  looping: false,
                  aspectRatio: _videoPlayerController!.value.aspectRatio,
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
        })
        .catchError((error) {
          // Prevent crash by initializing with dummy if needed, but here just log
          print('Error loading lesson: $error');
        });
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    _youtubeController?.dispose();
    super.dispose();
  }

  void _toggleFavorite() async {
    try {
      final success = await ApiService.toggleFavorite(
        widget.lessonId,
        isFavorited,
      );
      if (success) {
        setState(() {
          isFavorited = !isFavorited;
        });
      }
    } catch (e) {
      // Handle error
    }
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
        title: FutureBuilder<Map<String, dynamic>>(
          future: _futureLesson,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Text(
                snapshot.data!['title'] ?? 'مقدمة عن بايثون',
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              );
            }
            return const Text('Loading...');
          },
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              isFavorited ? Icons.favorite : Icons.favorite_border,
              color: isFavorited ? Colors.red : Colors.black,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _futureLesson,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final lesson = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      height: 220,
                      color: const Color(0xFFE3F2FF),
                      child: _youtubeController != null
                          ? YoutubePlayer(
                              controller: _youtubeController!,
                              showVideoProgressIndicator: true,
                              progressColors: const ProgressBarColors(
                                playedColor: Color(0xFF0066FF),
                                handleColor: Color(0xFF0066FF),
                                backgroundColor: Colors.grey,
                                bufferedColor: Colors.lightBlue,
                              ),
                            )
                          : _chewieController != null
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
                  Text(
                    lesson['title'] ?? 'السلسلة الكاملة لتعلم بايثون',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Duration + Lessons + Rating
                  Row(
                    children: [
                      Text(
                        '${lesson['duration_minutes'] ?? 'unknown'} • ${lesson['total_lessons'] ?? 'unknown'} lessons',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        lesson['rating'] ?? '4.9',
                        style: const TextStyle(fontWeight: FontWeight.bold),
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
                              bottom: BorderSide(
                                color: Color(0xFF0066FF),
                                width: 2,
                              ),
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
                  Text(
                    lesson['description'] ??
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
                    style: const TextStyle(fontSize: 15, height: 1.6),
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
                    child: Text(
                      lesson['code_snippet'] ??
                          'print("مرحبا بالعالم!")\n\n'
                              'name = "أحمد"\n'
                              'age = 25\n\n'
                              'if age >= 18:\n'
                              '    print(f"{name} بالغ")\n'
                              'else:\n'
                              '    print(f"{name} قاصر")',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    lesson['additional_description'] ??
                        'سنشرح كل سطر بالتفصيل مع أمثلة عملية وتمارين تطبيقية في كل درس.\n\n'
                            'هذه الدورة مناسبة للمبتدئين تمامًا ولا تحتاج أي خبرة سابقة في البرمجة.\n\n'
                            'ابدأ الآن وكن مبرمج بايثون محترف في أسابيع قليلة!',
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ),

                  const SizedBox(height: 40),

                  // Start Test Button (Fixed: use lesson['id'] and lesson['title'])
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuizScreen(
                              lessonId: lesson['id'],
                              lessonTitle: lesson['title'],
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("ابدأ الاختبار"),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          } else {
            return const Center(child: Text('No data'));
          }
        },
      ),
    );
  }
}
