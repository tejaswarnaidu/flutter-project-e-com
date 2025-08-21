import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import '../constants.dart';

class RealtimeService {
  static final RealtimeService _instance = RealtimeService._internal();
  factory RealtimeService() => _instance;
  RealtimeService._internal();

  WebSocketChannel? _channel;
  bool _isConnected = false;
  String? _authToken;

  // Callbacks for different events
  Function(Map<String, dynamic>)? onNewOrder;
  Function(Map<String, dynamic>)? onOrderUpdate;
  Function(Map<String, dynamic>)? onNewNotification;
  Function()? onConnectionStatusChanged;

  bool get isConnected => _isConnected;

  void initialize(String authToken) {
    _authToken = authToken;
    _connect();
  }

  void _connect() {
    try {
      final uri = Uri.parse('${AppConstants.websocketUrl}?token=$_authToken');
      _channel = WebSocketChannel.connect(uri);
      
      _channel!.stream.listen(
        (message) {
          _handleMessage(message);
        },
        onDone: () {
          _isConnected = false;
          onConnectionStatusChanged?.call();
          _reconnect();
        },
        onError: (error) {
          print('WebSocket Error: $error');
          _isConnected = false;
          onConnectionStatusChanged?.call();
          _reconnect();
        },
      );

      _isConnected = true;
      onConnectionStatusChanged?.call();
    } catch (e) {
      print('WebSocket Connection Error: $e');
      _isConnected = false;
      onConnectionStatusChanged?.call();
    }
  }

  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message.toString());
      final eventType = data['type'];
      final payload = data['data'];

      switch (eventType) {
        case 'new_order':
          onNewOrder?.call(payload);
          break;
        case 'order_update':
          onOrderUpdate?.call(payload);
          break;
        case 'new_notification':
          onNewNotification?.call(payload);
          break;
        case 'ping':
          _sendPong();
          break;
        default:
          print('Unknown WebSocket event: $eventType');
      }
    } catch (e) {
      print('Error handling WebSocket message: $e');
    }
  }

  void _sendPong() {
    if (_isConnected && _channel != null) {
      _channel!.sink.add(jsonEncode({'type': 'pong'}));
    }
  }

  void _reconnect() {
    Future.delayed(const Duration(seconds: 5), () {
      if (!_isConnected && _authToken != null) {
        _connect();
      }
    });
  }

  void sendMessage(String type, Map<String, dynamic> data) {
    if (_isConnected && _channel != null) {
      final message = {
        'type': type,
        'data': data,
        'timestamp': DateTime.now().toIso8601String(),
      };
      _channel!.sink.add(jsonEncode(message));
    }
  }

  void subscribeToOrders() {
    sendMessage('subscribe', {'channel': 'orders'});
  }

  void subscribeToNotifications() {
    sendMessage('subscribe', {'channel': 'notifications'});
  }

  void unsubscribeFromOrders() {
    sendMessage('unsubscribe', {'channel': 'orders'});
  }

  void unsubscribeFromNotifications() {
    sendMessage('unsubscribe', {'channel': 'notifications'});
  }

  void disconnect() {
    _isConnected = false;
    _channel?.sink.close(status.goingAway);
    _channel = null;
    onConnectionStatusChanged?.call();
  }

  void dispose() {
    disconnect();
  }
} 