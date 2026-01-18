import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';

class CourseProvider with ChangeNotifier {
  List<dynamic> _courses = [];
  bool _isLoading = false;
  String _error = '';

  List<dynamic> get courses => _courses;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> fetchCourses() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _courses = await ApiService.getAllCourses();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
