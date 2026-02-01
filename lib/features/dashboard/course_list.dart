import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:the_mouritanien_app/providers/course_provider.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart';

class CourseListScreen extends StatelessWidget {
  const CourseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final courseProvider = Provider.of<CourseProvider>(context);

    // Fetch only if not already loaded (avoids redundant calls)
    if (courseProvider.courses.isEmpty &&
        courseProvider.error.isEmpty &&
        !courseProvider.isLoading) {
      courseProvider.fetchCourses();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('جميع الكورسات'),
        elevation: 0,
        // In the AppBar of profile_screen.dart, change:
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Instead of popping, navigate to dashboard
            Navigator.pushReplacementNamed(context, Routes.dashboard);
          },
        ),
      ),
      body: courseProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : courseProvider.error.isNotEmpty
          ? Center(
              child: Text(
                'خطأ: ${courseProvider.error}',
                style: const TextStyle(color: Colors.red),
              ),
            )
          : RefreshIndicator(
              onRefresh: courseProvider.fetchCourses,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: courseProvider.courses.length,
                itemBuilder: (context, index) {
                  final item = courseProvider.courses[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () {
                        // FIXED: Changed from 'is_unlocked' to 'is_published'
                        if (item['is_published'] ?? false) {
                          Navigator.pushNamed(
                            context,
                            Routes.lessons,
                            arguments: {'course_id': item['id']},
                          );
                        }
                      },
                      child: _buildCourseCard(item),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> item) {
    // FIXED: Changed from 'is_unlocked' to 'is_published'
    final bool isUnlocked = item['is_published'] ?? false;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 100,
            height: 100,
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: isUnlocked
                ? (item['image_url'] != null &&
                          item['image_url'].toString().isNotEmpty)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            item['image_url'].toString(),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Center(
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
                            Icons.image,
                            size: 40,
                            color: Color(0xFF0D6FB0),
                          ),
                        )
                : const Center(
                    child: Icon(Icons.lock, size: 40, color: Colors.grey),
                  ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title']?.toString() ?? 'بدون عنوان',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item['subtitle']?.toString() ?? '',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        item['duration']?.toString() ?? '-',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        item['rating']?.toString() ?? '-',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 16, right: 16),
            child: Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 24),
          ),
        ],
      ),
    );
  }
}
