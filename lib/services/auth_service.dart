import 'dart:convert';
import 'package:dio/dio.dart';
import '../core/constants/app_constants.dart';
import '../core/helpers/logger_helper.dart';

class AuthService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: AppConstants.connectionTimeout,
    receiveTimeout: AppConstants.receiveTimeout,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  static Future<Map<String, dynamic>?> signup({
    required String name,
    required String email,
    required String phone,
    required String city,
    required String ownerPhone,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/auth/signup', data: {
        'name': name,
        'email': email,
        'phone': phone,
        'city': city,
        'ownerPhone': ownerPhone,
        'password': password,
      });

      if (response.data['success']) {
        return response.data['data'];
      }
      return null;
    } on DioException catch (e) {
      LoggerHelper.error('Signup error: ${e.response?.data ?? e.message}');
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw e.response!.data['message'];
      } else {
        throw 'Network error. Please check your connection.';
      }
    } catch (e) {
      LoggerHelper.error('Signup error: $e');
      throw 'Signup failed. Please try again.';
    }
  }

  static Future<Map<String, dynamic>?> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'phone': phone,
        'password': password,
      });

      if (response.data['success']) {
        return response.data['data'];
      }
      return null;
    } on DioException catch (e) {
      LoggerHelper.error('Login error: ${e.response?.data ?? e.message}');
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw e.response!.data['message'];
      } else {
        throw 'Network error. Please check your connection.';
      }
    } catch (e) {
      LoggerHelper.error('Login error: $e');
      throw 'Login failed. Please try again.';
    }
  }
}