import 'dart:convert';
import 'dart:async';
import 'package:dio/dio.dart';
import '../core/constants/app_constants.dart';
import '../core/helpers/logger_helper.dart';
import 'websocket_service.dart';

class MenuService {
  static final StreamController<Map<String, dynamic>> _menuUpdatesController = 
      StreamController<Map<String, dynamic>>.broadcast();
  
  static Stream<Map<String, dynamic>> get menuUpdates => _menuUpdatesController.stream;
  
  static WebSocketService? _wsInstance;
  
  static void initializeRealTimeUpdates(String userRole, String userId) {
    _wsInstance?.disconnect();
    _wsInstance = WebSocketService();
    _wsInstance!.connect(userRole, userId);
    
    _wsInstance!.stream.listen((message) {
      if (message['type'] == 'menu_update') {
        _menuUpdatesController.add(message);
      }
    });
  }
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: AppConstants.connectionTimeout,
    receiveTimeout: AppConstants.receiveTimeout,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  static Future<List<Map<String, dynamic>>> getMenuItems(String ownerPhone, {String? category}) async {
    try {
      String url = '/menu/$ownerPhone';
      if (category != null) {
        url += '?category=$category';
      }
      
      final response = await _dio.get(url);
      
      if (response.data['success']) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } on DioException catch (e) {
      LoggerHelper.error('Get menu items error: ${e.response?.data ?? e.message}');
      throw e.response?.data['message'] ?? 'Failed to get menu items';
    }
  }

  static Future<Map<String, dynamic>?> createMenuItem({
    required String name,
    required double price,
    required String category,
    required String ownerPhone,
    String? description,
  }) async {
    try {
      final response = await _dio.post('/menu', data: {
        'name': name,
        'price': price,
        'category': category,
        'ownerPhone': ownerPhone,
        'description': description,
      });
      
      if (response.data['success']) {
        return response.data['data'];
      }
      return null;
    } on DioException catch (e) {
      LoggerHelper.error('Create menu item error: ${e.response?.data ?? e.message}');
      throw e.response?.data['message'] ?? 'Failed to create menu item';
    }
  }

  static Future<bool> updateMenuItem({
    required String id,
    required String name,
    required double price,
    String? description,
    bool? isAvailable,
  }) async {
    try {
      final response = await _dio.put('/menu/$id', data: {
        'name': name,
        'price': price,
        'description': description,
        'isAvailable': isAvailable,
      });
      
      return response.data['success'];
    } on DioException catch (e) {
      LoggerHelper.error('Update menu item error: ${e.response?.data ?? e.message}');
      throw e.response?.data['message'] ?? 'Failed to update menu item';
    }
  }

  static Future<bool> deleteMenuItem(String id) async {
    try {
      final response = await _dio.delete('/menu/$id');
      return response.data['success'];
    } on DioException catch (e) {
      LoggerHelper.error('Delete menu item error: ${e.response?.data ?? e.message}');
      throw e.response?.data['message'] ?? 'Failed to delete menu item';
    }
  }
  
  static void dispose() {
    _wsInstance?.disconnect();
    _wsInstance = null;
  }
}