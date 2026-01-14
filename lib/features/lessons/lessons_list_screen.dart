// lib/features/lessons/lessons_list_screen.dart
import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/services/api_service.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart' show Routes;
import 'lesson_view_screen.dart'; // Adjust if needed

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
        lesson['hasHeart'] == true, // ← safe access here too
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('المرحلة الأولى', false),
                    const SizedBox(width: 8),
                    _buildFilterChip('المرحلة الثانية', true),
                    const SizedBox(width: 8),
                    _buildFilterChip('المرحلة الثالثة', false),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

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
                    for (var lesson in lessons) {
                      lesson['isHighlighted'] =
                          (lesson['id'] == widget.highlightLessonId);
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: lessons.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildLessonCard(
                            lesson: lessons[index],
                            index: index,
                            onHeartTap: () =>
                                _toggleFavorite(index, lessons[index]),
                            onCardTap: () => _toggleHighlight(index, lessons),
                            onCardDoubleTap: () =>
                                _openLessonDetail(lessons[index]),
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

  Widget _buildFilterChip(String label, bool isSelected) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool value) {},
      backgroundColor: Colors.grey[200],
      selectedColor: const Color(0xFF0066FF),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
        fontSize: 13,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildLessonCard({
    required Map<String, dynamic> lesson,
    required int index,
    required VoidCallback onHeartTap,
    required VoidCallback onCardTap,
    required VoidCallback onCardDoubleTap,
  }) {
    // ← This is the only place we changed (safe null check)
    final bool isFavorited = lesson['hasHeart'] == true;

    return GestureDetector(
      onTap: onCardTap,
      onDoubleTap: onCardDoubleTap,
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
                  lesson['image_url'] != null &&
                      (lesson['image_url'] as String?)?.isNotEmpty == true
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        lesson['image_url'],
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Icon(
                      Icons.phone_iphone,
                      size: 40,
                      color: Color(0xFF0066FF),
                    ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${lesson['lesson_number']} ${lesson['title']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      lesson['subtitle'] ?? '',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          lesson['rating'] ?? 'N/A',
                          style: const TextStyle(fontSize: 13),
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
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16),
              child: GestureDetector(
                onTap: onHeartTap,
                child: Icon(
                  isFavorited ? Icons.favorite : Icons.favorite_border,
                  color: isFavorited ? Colors.red : Colors.grey,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
