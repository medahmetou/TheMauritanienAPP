import 'package:flutter/material.dart';
import 'lesson_view_screen.dart'; // Adjust if your file name is different

class LessonsListScreen extends StatefulWidget {
  const LessonsListScreen({super.key});

  @override
  State<LessonsListScreen> createState() => _LessonsListScreenState();
}

class _LessonsListScreenState extends State<LessonsListScreen> {
  late List<Map<String, dynamic>> lessons;

  @override
  void initState() {
    super.initState();
    lessons = [
      {
        'number': '1.',
        'title': 'مقدمة عن بايثون',
        'subtitle': 'مبتدئ / 28 درس',
        'duration': '30min',
        'rating': '4.9',
        'hasHeart': true,
        'isHighlighted': false,
      },
      {
        'number': '2.',
        'title': 'مقدمة عن بايثون',
        'subtitle': 'متوسط / 24 درس',
        'duration': '42min',
        'rating': '4.8',
        'hasHeart': false,
        'isHighlighted': false,
      },
      {
        'number': '3.',
        'title': 'مقدمة عن بايثون',
        'subtitle': 'مبتدئ / 16 درس',
        'duration': '28min',
        'rating': '4.6',
        'hasHeart': false,
        'isHighlighted': true,
      },
      {
        'number': '4.',
        'title': 'مقدمة عن بايثون',
        'subtitle': 'مبتدئ / 39 درس',
        'duration': '34min',
        'rating': '4.9',
        'hasHeart': false,
        'isHighlighted': false,
      },
    ];
  }

  void _toggleHeart(int index) {
    setState(() {
      lessons[index]['hasHeart'] = !lessons[index]['hasHeart'];
    });
  }

  void _toggleHighlight(int index) {
    setState(() {
      // Remove highlight from all others
      for (int i = 0; i < lessons.length; i++) {
        if (i != index) {
          lessons[i]['isHighlighted'] = false;
        }
      }
      // Toggle the selected one
      lessons[index]['isHighlighted'] = !lessons[index]['isHighlighted'];
    });
  }

  void _openLessonDetail() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LessonViewScreen()),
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
            // Filter Chips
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

            // Lessons List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: lessons.length,
                itemBuilder: (context, index) {
                  final lesson = lessons[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () =>
                          _toggleHighlight(index), // Single tap: highlight
                      onDoubleTap: _openLessonDetail, // Double tap: open detail
                      child: Container(
                        decoration: BoxDecoration(
                          color: lesson['isHighlighted']
                              ? const Color(0xFFE3F2FF)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: lesson['isHighlighted']
                                ? const Color(0xFF0066FF)
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Image Placeholder
                            Container(
                              width: 100,
                              height: 100,
                              margin: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F8FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.phone_iphone,
                                size: 40,
                                color: Color(0xFF0066FF),
                              ),
                            ),

                            // Content
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${lesson['number']} ${lesson['title']}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      lesson['subtitle'],
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                      ),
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
                                          lesson['rating'],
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
                                          lesson['duration'],
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Heart Icon - Independent toggle
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 16,
                                right: 16,
                              ),
                              child: GestureDetector(
                                onTap: () => _toggleHeart(index),
                                child: Icon(
                                  lesson['hasHeart']
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: lesson['hasHeart']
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
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0066FF),
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        currentIndex: 1,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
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
}
