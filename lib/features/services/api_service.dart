import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String backendHost = "http://127.0.0.1:9000";

class ApiService {
  // -------------------- SIGNUP --------------------
  static Future<Map<String, dynamic>> signup(
    String fullName,
    String email,
    String password,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse("$backendHost/api/signup/"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "full_name": fullName,
              "email": email,
              "password": password,
            }),
          )
          .timeout(const Duration(seconds: 10));
      return _handleResponse(response);
    } on TimeoutException {
      throw Exception(
        "فشل الاتصال: السيرفر لا يستجيب. تأكد من أن الـ IP صحيح وأن Django يعمل.",
      );
    } on http.ClientException catch (e) {
      throw Exception(
        "خطأ في الشبكة: تأكد أن الهاتف والكمبيوتر على نفس الواي فاي. التفاصيل: $e",
      );
    } catch (e) {
      throw Exception("خطأ غير متوقع: $e");
    }
  }

  // -------------------- LOGIN --------------------
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse("$backendHost/api/login/"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"email": email, "password": password}),
          )
          .timeout(const Duration(seconds: 10));

      final data = _handleResponse(response);

      // حفظ الـ Token تلقائياً في SharedPreferences
      if (data.containsKey("token")) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", data["token"]);
      }

      return data;
    } catch (e) {
      throw Exception("فشل تسجيل الدخول: $e");
    }
  }

  // -------------------- COMPLETE ONBOARDING --------------------
  static Future<Map<String, dynamic>> completeOnboarding(
    String token,
    List<Map<String, String>> answers,
  ) async {
    if (token.isEmpty) {
      throw Exception("خطأ: لا يوجد Token. يرجى تسجيل الدخول أولاً.");
    }

    try {
      final response = await http
          .post(
            Uri.parse("$backendHost/api/onboarding/"),
            headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $token",
            },
            body: jsonEncode(answers),
          )
          .timeout(const Duration(seconds: 10));

      return _handleResponse(response);
    } catch (e) {
      throw Exception("خطأ في إكمال البيانات: $e");
    }
  }

  // -------------------- DASHBOARD --------------------
  static Future<Map<String, dynamic>> getDashboardData(String token) async {
    if (token.isEmpty) {
      throw Exception("لا يوجد Token. يرجى تسجيل الدخول أولاً.");
    }

    try {
      final response = await http
          .get(
            Uri.parse("$backendHost/api/dashboard/"),
            headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $token",
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      if (response.statusCode == 401) {
        throw Exception("انتهت الجلسة. يرجى تسجيل الدخول من جديد.");
      }

      throw Exception("فشل تحميل الداشبورد (${response.statusCode})");
    } on TimeoutException {
      throw Exception("السيرفر لا يستجيب");
    }
  }

  // -------------------- LESSONS & COURSES --------------------
  static Future<List<dynamic>> getLessonsForCourse(int courseId) async {
    final token = await _getToken();
    print('Token for lessons: $token'); // ADD THIS
    print('URL: $backendHost/api/courses/$courseId/lessons/'); // ADD THIS
    final response = await http.get(
      Uri.parse('$backendHost/api/courses/$courseId/lessons/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    print('Response status: ${response.statusCode}'); // ADD THIS
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load lessons: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> getLessonDetails(int lessonId) async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$backendHost/api/lessons/$lessonId/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load lesson details: ${response.statusCode}');
    }
  }

  static Future<bool> toggleFavorite(int lessonId, bool isFavorited) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('$backendHost/api/lessons/$lessonId/favorite/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'is_favorited': !isFavorited}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to toggle favorite: ${response.statusCode}');
    }
  }

  // -------------------- PRIVATE HELPERS --------------------
  static Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";
    if (token.isEmpty) {
      throw Exception("لا يوجد Token. يرجى تسجيل الدخول أولاً.");
    }
    return token;
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return data;
    } else if (response.statusCode == 401) {
      throw Exception(
        "خطأ في المصادقة (Token): انتهت صلاحية الجلسة أو الـ Token غير صحيح.",
      );
    } else if (response.statusCode == 400) {
      throw Exception(
        "بيانات خاطئة: ${data['detail'] ?? 'يرجى التأكد من الحقول'}",
      );
    } else {
      throw Exception("خطأ من السيرفر: كود ${response.statusCode}");
    }
  }

  // Fetch assessment questions
  static Future<List<dynamic>> getAssessmentQuestions() async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse('$backendHost/api/assessment/questions/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception(
        'Failed to load assessment questions: ${response.statusCode}',
      );
    }
  }

  // Submit assessment answers
  static Future<Map<String, dynamic>> submitAssessment(
    List<Map<String, String>> answers,
  ) async {
    final token = await _getToken(); // ← your method to get saved token

    final response = await http.post(
      Uri.parse('$backendHost/api/assessment/submit/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(answers), // ← very important: jsonEncode the LIST
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      print("Submit failed: ${response.statusCode} - ${response.body}");
      throw Exception("Failed to submit: ${response.body}");
    }
  }

  static Future<List<dynamic>> getAllCourses() async {
    final token = await _getToken();
    print('Token for courses: $token'); // For debugging
    print('URL: $backendHost/api/courses/'); // For debugging
    final response = await http.get(
      Uri.parse('$backendHost/api/courses/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    print('Response status: ${response.statusCode}'); // For debugging
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load courses: ${response.statusCode}');
    }
  }

  // -------------------- GET USER PROFILE --------------------
  static Future<Map<String, dynamic>> getUserProfile() async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception("لا يوجد توكن صالح. يرجى تسجيل الدخول مجدداً.");
    }

    try {
      final response = await http
          .get(
            Uri.parse(
              '$backendHost/api/profile/',
            ), // ← we'll create this endpoint
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 401) {
        // Optional: clear token and force logout
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('token');
        throw Exception("انتهت الجلسة. يرجى تسجيل الدخول مجدداً.");
      } else {
        throw Exception("فشل جلب بيانات الملف الشخصي: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("خطأ في الاتصال: $e");
    }
  }

  // -------------------- UPDATE USER PROFILE --------------------
  static Future<Map<String, dynamic>> updateUserProfile({
    String? fullName,
    String? email,
    String? newPassword,
  }) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception("لا يوجد توكن صالح. يرجى تسجيل الدخول مجدداً.");
    }

    final Map<String, dynamic> body = {};
    if (fullName != null && fullName.trim().isNotEmpty) {
      body['full_name'] = fullName.trim();
    }
    if (email != null && email.trim().isNotEmpty) {
      body['email'] = email.trim();
    }
    if (newPassword != null && newPassword.trim().isNotEmpty) {
      body['password'] = newPassword.trim();
    }

    if (body.isEmpty) {
      throw Exception("لم يتم إدخال أي تغييرات");
    }

    try {
      final response = await http
          .patch(
            Uri.parse('$backendHost/api/profile/'), // same endpoint as get
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          "فشل تحديث الملف: ${response.statusCode} - ${response.body}",
        );
      }
    } catch (e) {
      throw Exception("خطأ أثناء التحديث: $e");
    }
  }

  // -------------------- LOGOUT --------------------
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // ADD THIS METHOD: Update user XP
  static Future<bool> _updateUserXP(int xpToAdd) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      if (token.isEmpty) {
        return false;
      }

      final response = await http.post(
        Uri.parse('$backendHost/api/update-xp/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'xp': xpToAdd}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating XP: $e');
      return false;
    }
  }

  // ... [keep all existing methods until markLessonCompleted] ...

  // UPDATE WITH DEBUG PRINTS
  static Future<Map<String, dynamic>> markLessonCompleted(int lessonId) async {
    print('DEBUG ApiService: markLessonCompleted called for lesson $lessonId');
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      print('DEBUG ApiService: Token exists? ${token.isNotEmpty}');

      if (token.isEmpty) {
        throw Exception('No authentication token');
      }

      final url = '$backendHost/api/lessons/$lessonId/complete/';
      print('DEBUG ApiService: Calling URL: $url');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({}),
      );

      print('DEBUG ApiService: Response status: ${response.statusCode}');
      print('DEBUG ApiService: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('DEBUG ApiService: markLessonCompleted success: $responseData');

        // Also update user XP when lesson is completed
        print('DEBUG ApiService: Updating XP');
        await _updateUserXP(10);

        return responseData;
      } else {
        print(
          'DEBUG ApiService: markLessonCompleted failed with status ${response.statusCode}',
        );
        throw Exception('Failed to mark lesson completed: ${response.body}');
      }
    } catch (e) {
      print('DEBUG ApiService: Error in markLessonCompleted: $e');
      throw e;
    }
  }

  // ADD DEBUG PRINTS TO THIS METHOD TOO
  static Future<int?> getNextLessonId(int currentLessonId) async {
    print(
      'DEBUG ApiService: getNextLessonId called for lesson $currentLessonId',
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      print('DEBUG ApiService: Token for getNextLessonId? ${token.isNotEmpty}');

      if (token.isEmpty) {
        print('DEBUG ApiService: No token, returning null');
        return null;
      }

      final url = '$backendHost/api/lessons/$currentLessonId/next-lesson/';
      print('DEBUG ApiService: Calling URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print(
        'DEBUG ApiService: getNextLessonId response status: ${response.statusCode}',
      );
      print(
        'DEBUG ApiService: getNextLessonId response body: ${response.body}',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final nextId = data['next_lesson_id'];
        print('DEBUG ApiService: Got next_lesson_id: $nextId');
        return nextId;
      } else {
        print(
          'DEBUG ApiService: getNextLessonId failed with status ${response.statusCode}',
        );
        return null;
      }
    } catch (e) {
      print('DEBUG ApiService: Error in getNextLessonId: $e');
      return null;
    }
  }

  // ... [rest of the code] ...

  // ADD THIS METHOD: Navigate to dashboard
  static Future<void> navigateToDashboard(BuildContext context) async {
    Navigator.pushReplacementNamed(context, '/dashboard');
  }

  // Add these methods to the ApiService class

  // -------------------- GET LEADERBOARD DATA --------------------
  // Update this method in api_service.dart
  static Future<Map<String, dynamic>> getLeaderboardData() async {
    final token = await _getToken();

    try {
      final response = await http
          .get(
            Uri.parse('$backendHost/api/leaderboard/'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      print('DEBUG: Leaderboard response status: ${response.statusCode}');
      print('DEBUG: Leaderboard response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // DEBUG: Print what we're getting
        print('DEBUG: Leaderboard data keys: ${data.keys}');
        if (data.containsKey('leaderboard')) {
          print(
            'DEBUG: Leaderboard items: ${(data['leaderboard'] as List).length}',
          );
        }

        return data;
      } else {
        print(
          'DEBUG: Leaderboard error: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to load leaderboard: ${response.statusCode}');
      }
    } catch (e) {
      print('DEBUG: Leaderboard catch error: $e');
      rethrow;
    }
  }

  // -------------------- GET USER PROGRESS DATA --------------------
  static Future<Map<String, dynamic>> getUserProgress() async {
    final token = await _getToken();

    try {
      final response = await http
          .get(
            Uri.parse('$backendHost/api/progress/'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load progress data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading progress: $e');
    }
  }
  // In api_service.dart, add these methods for the new unlocking system:

  // Add these methods to the ApiService class
  // -------------------- CHECK COURSE UNLOCK STATUS --------------------
  static Future<bool> checkCourseUnlockStatus(int courseId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$backendHost/api/courses/$courseId/unlock-status/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['is_unlocked'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error checking course unlock status: $e');
      return false;
    }
  }

  // -------------------- CHECK LESSON UNLOCK STATUS --------------------
  static Future<bool> checkLessonUnlockStatus(int lessonId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$backendHost/api/lessons/$lessonId/unlock-status/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['is_unlocked'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error checking lesson unlock status: $e');
      return false;
    }
  }
}

class QuizService {
  static Future<List<dynamic>> getQuizByLesson(int lessonId) async {
    final response = await http.get(
      Uri.parse(
        '$backendHost/api/lessons/$lessonId/quiz-questions/',
      ), // ← FIXED
      headers: {
        'Content-Type': 'application/json',
        // If your quiz endpoint requires auth (recommended), add:
        // 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      print("Quiz fetch failed: ${response.statusCode} - ${response.body}");
      throw Exception(
        'فشل تحميل الاختبار: ${response.statusCode} - ${response.body}',
      );
    }
  }
}
