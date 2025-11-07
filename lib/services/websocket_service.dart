import 'dart:convert';
import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../core/helpers/logger_helper.dart';
import '../core/constants/app_constants.dart';

class WebSocketService {
  WebSocketService();

  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _controller;
  String? _userRole;
  String? _userId;

  Stream<Map<String, dynamic>> get stream => _controller!.stream;

  void connect(String userRole, String userId) {
    try {
      _userRole = userRole;
      _userId = userId;
      _controller = StreamController<Map<String, dynamic>>.broadcast();
      
      _channel = WebSocketChannel.connect(
        Uri.parse(AppConstants.websocketUrl),
      );

      _channel!.stream.listen(
        (data) {
          try {
            final Map<String, dynamic> message = json.decode(data);
            _controller!.add(message);
          } catch (e) {
            LoggerHelper.error('WebSocket parse error', e);
          }
        },
        onError: (error) {
          LoggerHelper.error('WebSocket error', error);
          _reconnect();
        },
        onDone: () {
          LoggerHelper.info('WebSocket connection closed');
          _reconnect();
        },
      );

      // Register user
      _send({
        'type': 'register',
        'userRole': userRole,
        'userId': userId,
      });

      LoggerHelper.info('WebSocket connected as $userRole');
    } catch (e) {
      LoggerHelper.error('WebSocket connection failed', e);
    }
  }

  void _send(Map<String, dynamic> data) {
    if (_channel != null) {
      _channel!.sink.add(json.encode(data));
    }
  }

  void _reconnect() {
    Future.delayed(const Duration(seconds: 3), () {
      if (_userRole != null && _userId != null) {
        connect(_userRole!, _userId!);
      }
    });
  }

  void disconnect() {
    _channel?.sink.close();
    _controller?.close();
    _channel = null;
    _controller = null;
  }
}