import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/helpers/session_helper.dart';

class OrderService {
  static const String baseUrl = 'http://localhost:9000/api';

  static Future<bool> createOrder({
    required Map<String, dynamic> menuItem,
    required String message,
  }) async {
    try {
      final userData = await SessionHelper.getUserData();
      final token = userData?['token'];
      if (token == null) throw Exception('No authentication token');

      final response = await http.post(
        Uri.parse('$baseUrl/orders/create'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'menuItem': {
            'id': menuItem['_id'],
            'name': menuItem['name'],
            'price': menuItem['price'],
          },
          'message': message,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getAnalytics() async {
    try {
      final userData = await SessionHelper.getUserData();
      final token = userData?['token'];
      if (token == null) throw Exception('No authentication token');

      final response = await http.get(
        Uri.parse('$baseUrl/orders/analytics'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getComprehensiveAnalytics({
    String period = 'today',
    String? startDate,
    String? endDate,
  }) async {
    try {
      final userData = await SessionHelper.getUserData();
      final token = userData?['token'];
      if (token == null) throw Exception('No authentication token');

      final queryParams = {
        'period': period,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      };

      final uri = Uri.parse('$baseUrl/orders/analytics').replace(
        queryParameters: queryParams,
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getTodayAnalytics() async {
    try {
      final userData = await SessionHelper.getUserData();
      final token = userData?['token'];
      if (token == null) throw Exception('No authentication token');

      final response = await http.get(
        Uri.parse('$baseUrl/orders/analytics/today'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}