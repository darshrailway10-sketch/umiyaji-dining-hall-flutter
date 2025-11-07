import 'dart:convert';
import 'package:dio/dio.dart';
import '../core/constants/app_constants.dart';
import '../core/helpers/logger_helper.dart';

class UserService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: AppConstants.connectionTimeout,
    receiveTimeout: AppConstants.receiveTimeout,
  ));

  static Future<List<Map<String, dynamic>>> getPendingUsers(String ownerPhone) async {
    try {
      final response = await _dio.get('/users/pending/$ownerPhone');
      
      if (response.data['success']) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } on DioException catch (e) {
      LoggerHelper.error('Get pending users error: ${e.response?.data ?? e.message}');
      throw e.response?.data['message'] ?? 'Failed to get pending users';
    }
  }

  static Future<bool> approveUser(String userId, String action) async {
    try {
      final response = await _dio.patch('/users/approve/$userId', data: {
        'action': action,
      });
      
      return response.data['success'];
    } on DioException catch (e) {
      LoggerHelper.error('Approve user error: ${e.response?.data ?? e.message}');
      throw e.response?.data['message'] ?? 'Failed to update user status';
    }
  }
}