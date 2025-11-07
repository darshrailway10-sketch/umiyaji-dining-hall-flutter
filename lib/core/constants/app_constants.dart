class AppConstants {
  // API Configuration
  // AWS Backend Server
  static const String baseUrl = 'http://16.16.138.135:10000/api';
  static const String websocketUrl = 'ws://16.16.138.135:10000';
  
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);
  
  // File Upload Constraints
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'gif'];
  
  // Test Users for Demo
  static const Map<String, dynamic> testOwner = {
    'name': 'Test Owner',
    'phone': '9876543210',
    'role': 'owner',
    'password': '123456'
  };
  
  static const Map<String, dynamic> testUser = {
    'name': 'Test User',
    'phone': '9876543211',
    'role': 'user',
    'ownerPhone': '9876543210',
    'password': '123456'
  };
}