import 'dart:async';
import 'websocket_service.dart';

class RealtimeService {
  static WebSocketService? _wsService;
  static StreamController<Map<String, dynamic>>? _controller;
  
  static Stream<Map<String, dynamic>> get updates => _controller!.stream;
  
  static void initialize(String userRole, String userId) {
    dispose();
    
    _controller = StreamController<Map<String, dynamic>>.broadcast();
    _wsService = WebSocketService();
    _wsService!.connect(userRole, userId);
    
    _wsService!.stream.listen((message) {
      _controller!.add(message);
    });
  }
  
  static void dispose() {
    _wsService?.disconnect();
    _controller?.close();
    _wsService = null;
    _controller = null;
  }
}