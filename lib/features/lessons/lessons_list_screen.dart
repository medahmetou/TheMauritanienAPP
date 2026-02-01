// lib/features/lessons/lessons_list_screen.dart
import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/lessons/lesson_view_screen.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/services/api_service.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart' show Routes;

class LessonsListScreen extends StatefulWidget {
  final int? courseId;
  final int? highlightLessonId;

  const LessonsListScreen({super.key, this.courseId, this.highlightLessonId});

  @override
  State<LessonsListScreen> createState() => _LessonsListScreenState();
}

class _LessonsListScreenState extends State<LessonsListScreen> {
  late Future<List<dynamic>> _futureLessons;

  @override
  void initState() {
    super.initState();
    final id = widget.courseId ?? 1;
    _futureLessons = ApiService.getLessonsForCourse(id);
  }

  void _toggleFavorite(int index, Map<String, dynamic> lesson) async {
    try {
      final success = await ApiService.toggleFavorite(
        lesson['id'],
        lesson['hasHeart'] == true,
      );
      if (success) {
        setState(() {
          lesson['hasHeart'] = !(lesson['hasHeart'] == true);
        });
      }
    } catch (e) {
      // Handle error, e.g., show snackbar
    }
  }

  void _toggleHighlight(int index, List<dynamic> lessons) {
    setState(() {
      for (int i = 0; i < lessons.length; i++) {
        if (i != index) {
          lessons[i]['isHighlighted'] = false;
        }
      }
      lessons[index]['isHighlighted'] = !lessons[index]['isHighlighted'];
    });
  }

  void _openLessonDetail(Map<String, dynamic> lesson) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LessonViewScreen(lessonId: lesson['id']),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // In the AppBar of profile_screen.dart, change:
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Instead of popping, navigate to dashboard
            Navigator.pushReplacementNamed(context, Routes.dashboard);
          },
        ),
        title: const Text(
          'قائمة الدروس',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: _futureLessons,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (snapshot.hasData) {
                    final lessons = snapshot.data!;

                    // DEBUG: Print first lesson to see what fields we have
                    if (lessons.isNotEmpty) {
                      print('DEBUG LessonsList - First lesson fields:');
                      print('ID: ${lessons[0]['id']}');
                      print('Title: ${lessons[0]['title']}');
                      print('is_published: ${lessons[0]['is_published']}');
                      print('All fields: ${lessons[0].keys.toList()}');
                    }

                    for (var lesson in lessons) {
                      lesson['isHighlighted'] =
                          (lesson['id'] == widget.highlightLessonId);
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: lessons.length,
                      itemBuilder: (context, index) {
                        final lesson = lessons[index];
                        final bool isUnlocked = lesson['is_published'] ?? false;
                        final bool isCompleted =
                            lesson['is_completed'] ?? false;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: isUnlocked
                                ? () {
                                    // THE FIXED LINE - CALL _toggleHighlight FIRST
                                    _toggleHighlight(index, lessons);
                                    _openLessonDetail(lesson);
                                  }
                                : () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'أكمل الدرس السابق أولاً',
                                        ),
                                      ),
                                    );
                                  },
                            onDoubleTap: () {}, // optional – can be removed
                            child: Container(
                              decoration: BoxDecoration(
                                color: lesson['isHighlighted'] == true
                                    ? const Color(0xFFE3F2FF)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: lesson['isHighlighted'] == true
                                      ? const Color(0xFF0066FF)
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 100,
                                    height: 100,
                                    margin: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF0F8FF),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child:
                                        isUnlocked // FIXED: Show image if unlocked, lock if not
                                        ? (lesson['image_url'] != null &&
                                                  (lesson['image_url']
                                                              as String?)
                                                          ?.isNotEmpty ==
                                                      true
                                              ? ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  child: Image.network(
                                                    lesson['image_url'],
                                                    fit: BoxFit.cover,
                                                    errorBuilder:
                                                        (
                                                          _,
                                                          __,
                                                          ___,
                                                        ) => const Center(
                                                          child: Icon(
                                                            Icons.broken_image,
                                                            size: 40,
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                  ),
                                                )
                                              : const Center(
                                                  child: Icon(
                                                    Icons.phone_iphone,
                                                    size: 40,
                                                    color: Color(0xFF0066FF),
                                                  ),
                                                ))
                                        : const Center(
                                            child: Icon(
                                              Icons.lock,
                                              size: 48,
                                              color: Colors.grey,
                                            ),
                                          ),
                                  ),

                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${lesson['lesson_number'] ?? index + 1} ${lesson['title'] ?? 'بدون عنوان'}',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 15,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              if (isCompleted)
                                                const Icon(
                                                  Icons.check_circle,
                                                  color: Colors.green,
                                                  size: 20,
                                                ),
                                              if (!isUnlocked)
                                                const Icon(
                                                  Icons.lock,
                                                  color: Colors.grey,
                                                  size: 20,
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            lesson['subtitle'] ?? '',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 13,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                size: 16,
                                                color: Colors.amber,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                lesson['rating'] ?? 'N/A',
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              const Icon(
                                                Icons.access_time,
                                                size: 16,
                                                color: Colors.grey,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${lesson['duration_minutes'] ?? '?'} min',
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 16,
                                      right: 16,
                                    ),
                                    child: GestureDetector(
                                      onTap: isUnlocked
                                          ? () => _toggleFavorite(index, lesson)
                                          : null,
                                      child: Icon(
                                        lesson['hasHeart'] == true
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: lesson['hasHeart'] == true
                                            ? Colors.red
                                            : Colors.grey,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  } else {
                    return const Center(child: Text('No lessons found'));
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
