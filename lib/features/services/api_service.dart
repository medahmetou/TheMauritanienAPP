import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

const String backendHost = "http://127.0.0.1:8000";

class ApiService {
  static Future<Map<String, dynamic>> signup(
    String fullName,
    String email,
    String password,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse("$backendHost/api/auth/signup/"),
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

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse("$backendHost/api/auth/login/"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"email": email, "password": password}),
          )
          .timeout(const Duration(seconds: 10));

      return _handleResponse(response);
    } catch (e) {
      throw Exception("فشل تسجيل الدخول: $e");
    }
  }

  static Future<Map<String, dynamic>> completeOnboarding(
    String token,
    List<Map<String, String>> answers,
  ) async {
    // معالجة حالة عدم وجود Token قبل الإرسال
    if (token.isEmpty) {
      throw Exception("خطأ: لا يوجد Token. يرجى تسجيل الدخول أولاً.");
    }

    try {
      final response = await http
          .post(
            Uri.parse("$backendHost/api/auth/onboarding/complete/"),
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
}
