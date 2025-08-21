import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/order.dart' as app_models;
import 'firebase_service.dart';

class NotificationService {

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  FirebaseService? _firebaseService;
  
  // Teja App API configuration
  static const String _tejaAppUrl = 'https://teja-app-api.com'; // Replace with actual URL
  static const String _tejaAppApiKey = 'your-teja-app-api-key'; // Replace with actual key

  // Set FirebaseService dependency
  void setFirebaseService(FirebaseService firebaseService) {
    _firebaseService = firebaseService;
  }

  Future<void> initialize() async {
    // Initialize local notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request notification permissions
    await _requestPermissions();
    
    print('✅ Notification Service initialized successfully');
  }

  Future<void> _requestPermissions() async {
    // Request local notification permissions
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Request Firebase messaging permissions
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) {
      try {
        final data = jsonDecode(payload);
        final orderId = data['orderId'] as String?;
        if (orderId != null) {
          // Navigate to order details or handle the notification tap
          print('Notification tapped for order: $orderId');
        }
      } catch (e) {
        print('Error handling notification tap: $e');
      }
    }
  }

  // Order Status Notifications
  Future<void> notifyOrderReceived(app_models.Order order) async {
    await _showLocalNotification(
      title: 'New Order Received',
      body: 'Order #${order.id.substring(0, 8)} from ${order.customerName}',
      payload: jsonEncode({'orderId': order.id, 'type': 'new_order'}),
      channelId: 'orders',
      channelName: 'Order Updates',
    );

    await _createFirestoreNotification(
      type: 'ORDER_RECEIVED',
      title: 'New Order Received',
      message: 'Order #${order.id.substring(0, 8)} from ${order.customerName}',
      orderId: order.id,
      priority: 'high',
    );
  }

  Future<void> notifyOrderAccepted(app_models.Order order) async {
    await _showLocalNotification(
      title: 'Order Accepted',
      body: 'Order #${order.id.substring(0, 8)} has been accepted',
      payload: jsonEncode({'orderId': order.id, 'type': 'order_accepted'}),
      channelId: 'orders',
      channelName: 'Order Updates',
    );

    await _createFirestoreNotification(
      type: 'ORDER_ACCEPTED',
      title: 'Order Accepted',
      message: 'Order #${order.id.substring(0, 8)} has been accepted for delivery',
      orderId: order.id,
      priority: 'normal',
    );
  }

  Future<void> notifyOrderPickedUp(app_models.Order order) async {
    await _showLocalNotification(
      title: 'Order Picked Up',
      body: 'Order #${order.id.substring(0, 8)} has been picked up for delivery',
      payload: jsonEncode({'orderId': order.id, 'type': 'order_picked_up'}),
      channelId: 'orders',
      channelName: 'Order Updates',
    );

    await _createFirestoreNotification(
      type: 'ORDER_PICKED_UP',
      title: 'Order Picked Up',
      message: 'Order #${order.id.substring(0, 8)} is now out for delivery',
      orderId: order.id,
      priority: 'normal',
    );
  }

  Future<void> notifyOrderInTransit(app_models.Order order) async {
    await _showLocalNotification(
      title: 'Order In Transit',
      body: 'Order #${order.id.substring(0, 8)} is currently being delivered',
      payload: jsonEncode({'orderId': order.id, 'type': 'order_in_transit'}),
      channelId: 'orders',
      channelName: 'Order Updates',
    );

    await _createFirestoreNotification(
      type: 'ORDER_IN_TRANSIT',
      title: 'Order In Transit',
      message: 'Order #${order.id.substring(0, 8)} is currently being delivered',
      orderId: order.id,
      priority: 'normal',
    );
  }

  Future<void> notifyOrderCompleted(app_models.Order order) async {
    await _showLocalNotification(
      title: 'Order Completed',
      body: 'Order #${order.id.substring(0, 8)} has been completed successfully',
      payload: jsonEncode({'orderId': order.id, 'type': 'order_completed'}),
      channelId: 'orders',
      channelName: 'Order Updates',
    );

    await _createFirestoreNotification(
      type: 'ORDER_COMPLETED',
      title: 'Order Completed',
      message: 'Order #${order.id.substring(0, 8)} has been completed successfully',
      orderId: order.id,
      priority: 'normal',
    );
  }

  Future<void> notifyOrderCancelled(app_models.Order order) async {
    await _showLocalNotification(
      title: 'Order Cancelled',
      body: 'Order #${order.id.substring(0, 8)} has been cancelled',
      payload: jsonEncode({'orderId': order.id, 'type': 'order_cancelled'}),
      channelId: 'orders',
      channelName: 'Order Updates',
    );

    await _createFirestoreNotification(
      type: 'ORDER_CANCELLED',
      title: 'Order Cancelled',
      message: 'Order #${order.id.substring(0, 8)} has been cancelled',
      orderId: order.id,
      priority: 'high',
    );
  }

  Future<void> notifyOrderPicked(app_models.Order order) async {
    await _showLocalNotification(
      title: 'Order Picked Up',
      body: 'Order #${order.id.substring(0, 8)} has been picked up for delivery',
      payload: jsonEncode({'orderId': order.id, 'type': 'order_picked'}),
      channelId: 'orders',
      channelName: 'Order Updates',
    );

    await _createFirestoreNotification(
      type: 'ORDER_PICKED',
      title: 'Order Picked Up',
      message: 'Order #${order.id.substring(0, 8)} is now out for delivery',
      orderId: order.id,
      priority: 'normal',
    );

    // Enhanced Firestore notification for better tracking
    await _createEnhancedFirestoreNotification(
      order: order,
      status: 'PICKED',
      message: 'u r order is picked',
      notificationType: 'ORDER_PICKUP',
    );

    // Send notification to Teja application
    await _sendToTejaApp(
      message: 'u r order is picked',
      orderId: order.id,
      status: 'PICKED',
      customerPhone: order.customerPhone,
    );
  }

  Future<void> notifyOrderDelivered(app_models.Order order) async {
    await _showLocalNotification(
      title: 'Order Delivered',
      body: 'Order #${order.id.substring(0, 8)} has been delivered successfully',
      payload: jsonEncode({'orderId': order.id, 'type': 'order_delivered'}),
      channelId: 'orders',
      channelName: 'Order Updates',
    );

    await _createFirestoreNotification(
      type: 'ORDER_DELIVERED',
      title: 'Order Delivered',
      message: 'Order #${order.id.substring(0, 8)} has been delivered to ${order.customerName}',
      orderId: order.id,
      priority: 'normal',
    );

    // Enhanced Firestore notification for better tracking
    await _createEnhancedFirestoreNotification(
      order: order,
      status: 'DELIVERED',
      message: 'u r order deliverd complted',
      notificationType: 'ORDER_COMPLETION',
    );

    // Send notification to Teja application
    await _sendToTejaApp(
      message: 'u r order deliverd complted',
      orderId: order.id,
      status: 'DELIVERED',
      customerPhone: order.customerPhone,
    );
  }

  Future<void> notifyOrderStatusChange(app_models.Order order, String previousStatus) async {
    String title = 'Order Status Updated';
    String body = 'Order #${order.id.substring(0, 8)} status changed from $previousStatus to ${order.status}';

    await _showLocalNotification(
      title: title,
      body: body,
      payload: jsonEncode({'orderId': order.id, 'type': 'status_change'}),
      channelId: 'orders',
      channelName: 'Order Updates',
    );

    await _createFirestoreNotification(
      type: 'ORDER_STATUS_CHANGE',
      title: title,
      message: body,
      orderId: order.id,
      priority: 'normal',
      metadata: {
        'previousStatus': previousStatus,
        'newStatus': order.status,
      },
    );
  }

  // Teja Application Integration
  Future<void> _sendToTejaApp({
    required String message,
    required String orderId,
    required String status,
    required String customerPhone,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final payload = {
        'message': message,
        'orderId': orderId,
        'status': status,
        'customerPhone': customerPhone,
        'timestamp': DateTime.now().toIso8601String(),
        'source': 'dailymilk_agent',
        if (additionalData != null) ...additionalData,
      };

      print('📱 Sending notification to Teja App...');
      print('📞 Customer: $customerPhone');
      print('📦 Order: $orderId');
      print('📢 Message: $message');
      print('🔄 Status: $status');

      // Store in Firestore for Teja app to pick up
      await _firebaseService?.firestore?.collection('teja_notifications').add({
        ...payload,
        'delivered': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Try direct API call to Teja app if available
      try {
        final response = await http.post(
          Uri.parse('$_tejaAppUrl/api/notifications'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_tejaAppApiKey',
          },
          body: jsonEncode(payload),
        ).timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          print('✅ Successfully sent notification to Teja App via API');
        } else {
          print('⚠️ Teja App API responded with status: ${response.statusCode}');
        }
      } catch (e) {
        print('⚠️ Direct API call to Teja App failed: $e');
        print('💾 Notification stored in Firestore for pickup');
      }

    } catch (e) {
      print('❌ Error sending notification to Teja App: $e');
    }
  }

  // Local Notifications
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
    String channelId = 'default',
    String channelName = 'Default',
    String channelDescription = 'Default notifications',
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      color: AppConstants.primaryColor,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  // Firestore Notifications
  Future<void> _createFirestoreNotification({
    required String type,
    required String title,
    required String message,
    String? orderId,
    String priority = 'normal',
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final notification = {
        'type': type,
        'title': title,
        'message': message,
        'priority': priority,
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
        if (orderId != null) 'orderId': orderId,
        if (metadata != null) 'metadata': metadata,
      };

      await _firebaseService?.createNotification(notification);
      print('✅ Firestore notification created: $type');
    } catch (e) {
      print('❌ Error creating Firestore notification: $e');
    }
  }

  // Enhanced Firestore notification with comprehensive tracking
  Future<void> _createEnhancedFirestoreNotification({
    required app_models.Order order,
    required String status,
    required String message,
    required String notificationType,
  }) async {
    try {
      final notificationData = {
        'notification_id': 'notif_${DateTime.now().millisecondsSinceEpoch}',
        'order_id': order.id,
        'customer_id': order.customerId,
        'customer_name': order.customerName,
        'customer_phone': order.customerPhone,
        'customer_address': order.customerAddress,
        'agent_id': order.agentId ?? 'current_agent',
        'agent_name': order.agentName ?? 'Current Agent',
        'order_status': status,
        'notification_type': notificationType,
        'message': message,
        'order_total': order.totalAmount,
        'payment_method': order.paymentMethod,
        'delivered_to_teja': false,
        'delivery_attempts': 0,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
        'metadata': {
          'order_items_count': order.items.length,
          'delivery_charge': order.deliveryCharge,
          'coupon_amount': order.couponAmount,
          'transaction_id': order.transactionId,
        },
      };

      // Store in multiple collections for different purposes
      if (_firebaseService?.firestore != null) {
        await Future.wait([
          // For Teja app to consume
          _firebaseService!.firestore!.collection('teja_order_notifications').add(notificationData),
          // For admin dashboard
          _firebaseService!.firestore!.collection('admin_order_updates').add(notificationData),
          // For agent tracking
          _firebaseService!.firestore!.collection('agent_order_history').add(notificationData),
        ]);
      }

      print('✅ Enhanced Firestore notification created: $notificationType for order ${order.id}');
    } catch (e) {
      print('❌ Error creating enhanced Firestore notification: $e');
    }
  }

  // Real-time Order Watching
  Stream<List<app_models.Order>> watchOrdersWithNotifications() {
    if (_firebaseService == null) {
      return Stream.empty();
    }
    return _firebaseService!.watchOrders().asyncMap((orders) async {
      // Process new orders and send notifications
      for (final order in orders) {
        await _processOrderForNotifications(order);
      }
      return orders;
    });
  }

  Future<void> _processOrderForNotifications(app_models.Order order) async {
    try {
      // Check if this is a new order that needs notification
      final existingNotification = await _firebaseService?.firestore
          ?.collection('agent_notifications')
          .where('orderId', isEqualTo: order.id)
          .where('type', isEqualTo: 'ORDER_RECEIVED')
          .limit(1)
          .get();

      if (existingNotification?.docs.isEmpty ?? true) {
        // This is a new order, send notification
        await notifyOrderReceived(order);
      }
    } catch (e) {
      print('Error processing order for notifications: $e');
    }
  }

  // Batch Notifications
  Future<void> sendBatchNotifications(List<app_models.Order> orders, String notificationType) async {
    for (final order in orders) {
      switch (notificationType) {
        case 'picked':
          await notifyOrderPicked(order);
          break;
        case 'delivered':
          await notifyOrderDelivered(order);
          break;
        default:
          print('Unknown notification type: $notificationType');
      }
    }
  }

  // Custom Notifications
  Future<void> sendCustomNotification({
    required String title,
    required String message,
    String? orderId,
    String priority = 'normal',
  }) async {
    await _showLocalNotification(
      title: title,
      body: message,
      payload: orderId != null ? jsonEncode({'orderId': orderId}) : null,
    );

    await _createFirestoreNotification(
      type: 'CUSTOM',
      title: title,
      message: message,
      orderId: orderId,
      priority: priority,
    );
  }

  // Analytics Notifications
  Future<void> sendDailySummary(Map<String, dynamic> analytics) async {
    final title = 'Daily Summary';
    final body = 'Completed ${analytics['completedOrders']} orders today. Total revenue: ₹${analytics['todayRevenue']}';

    await _showLocalNotification(
      title: title,
      body: body,
      channelId: 'analytics',
      channelName: 'Analytics',
      channelDescription: 'Daily analytics and summaries',
    );
  }

  // Cleanup
  Future<void> clearAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  Future<void> clearNotification(int notificationId) async {
    await _localNotifications.cancel(notificationId);
  }

  // Simple notification method for other services
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    await _showLocalNotification(
      title: title,
      body: body,
      payload: payload,
      channelId: 'general',
      channelName: 'General Notifications',
    );
  }

  void dispose() {
    // Cleanup if needed
  }
} 