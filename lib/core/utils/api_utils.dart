import 'package:orthorec/core/constants/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ApiUtils {
  static Future<Map<String, String>> getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    return {
      ...ApiConstants.headers,
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static String getErrorMessage(dynamic error) {
    if (error is String) {
      return error;
    }

    try {
      final errorData = error.toString();
      // Try to extract JSON from within the error string
      final jsonStart = errorData.indexOf('{');
      final jsonEnd = errorData.lastIndexOf('}');
      if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
        final jsonString = errorData.substring(jsonStart, jsonEnd + 1);
        try {
          final Map<String, dynamic> errorMap = jsonDecode(jsonString);
          if (errorMap['message'] != null && errorMap['message'] is String) {
            return errorMap['message'];
          }
        } catch (_) {}
      }
      // Try to extract after 'API Error:' or 'Exception:'
      final apiErrorIndex = errorData.indexOf('API Error:');
      if (apiErrorIndex != -1) {
        final msg =
            errorData.substring(apiErrorIndex + 'API Error:'.length).trim();
        if (msg.isNotEmpty) return msg;
      }
      final exceptionIndex = errorData.indexOf('Exception:');
      if (exceptionIndex != -1) {
        final msg =
            errorData.substring(exceptionIndex + 'Exception:'.length).trim();
        if (msg.isNotEmpty) return msg;
      }
      // Fallback to the error string if it's not too technical
      if (!errorData.toLowerCase().contains('exception') &&
          errorData.length < 120) {
        return errorData;
      }
      return 'An error occurred';
    } catch (e) {
      return 'An error occurred';
    }
  }

  static bool isSuccessResponse(int statusCode) {
    return statusCode >= 200 && statusCode < 300;
  }
}
