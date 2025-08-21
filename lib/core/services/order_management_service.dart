import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart' as app_models;
import 'firebase_service.dart';
import 'notification_service.dart';
import 'location_service.dart';
import 'earnings_service.dart';

class OrderManagementService {
  late final FirebaseService _firebaseService;
  final LocationService _locationService = LocationService();
  late final EarningsService _earningsService;
  NotificationService? _notificationService;

  // Stream controllers for real-time updates
  final StreamController<List<app_models.Order>> _ordersController = StreamController<List<app_models.Order>>.broadcast();
  final StreamController<app_models.Order> _orderStatusController = StreamController<app_models.Order>.broadcast();
  
  // Cache for orders
  List<app_models.Order> _cachedOrders = [];
  Timer? _refreshTimer;

  // Getters for streams
  Stream<List<app_models.Order>> get ordersStream => _ordersController.stream;
  Stream<app_models.Order> get orderStatusStream => _orderStatusController.stream;

  // Set dependencies
  void setFirebaseService(FirebaseService firebaseService) {
    _firebaseService = firebaseService;
  }

  void setEarningsService(EarningsService earningsService) {
    _earningsService = earningsService;
  }

  void setNotificationService(NotificationService notificationService) {
    _notificationService = notificationService;
  }

  Future<void> initialize() async {
    print('🔄 Initializing Order Management Service...');
    
    // Initialize notification service if available
    await _notificationService?.initialize();
    
    // Initialize earnings service
    await _earningsService.initialize();
    
    // Start real-time monitoring
    _startRealtimeMonitoring();
    
    // Set up periodic refresh
    _setupPeriodicRefresh();
    
    print('✅ Order Management Service initialized successfully');
  }

  void _startRealtimeMonitoring() {
    // Listen to Firestore order changes
    _firebaseService.watchOrders().listen(
      (orders) {
        _processOrderUpdates(orders);
        _cachedOrders = orders;
        _ordersController.add(orders);
      },
      onError: (error) {
        print('❌ Error in real-time order monitoring: $error');
      },
    );
  }

  void _setupPeriodicRefresh() {
    _refreshTimer = Timer.periodic(const Duration(minutes: 2), (timer) {
      _refreshOrders();
    });
  }

  Future<void> _refreshOrders() async {
    try {
      final orders = await _firebaseService.getOrders();
      _processOrderUpdates(orders);
      _cachedOrders = orders;
      _ordersController.add(orders);
    } catch (e) {
      print('❌ Error refreshing orders: $e');
    }
  }

  void _processOrderUpdates(List<app_models.Order> newOrders) {
    print('🔄 Processing ${newOrders.length} order updates...');
    
    for (final newOrder in newOrders) {
      final existingOrder = _cachedOrders.firstWhere(
        (order) => order.id == newOrder.id,
        orElse: () => app_models.Order(
          id: '',
          customerId: '',
          customerName: '',
          customerPhone: '',
          customerAddress: '',
          items: [],
          subtotal: 0,
          deliveryCharge: 0,
          couponAmount: 0,
          totalAmount: 0,
          paymentMethod: '',
          transactionId: '',
          status: '',
          orderDate: DateTime.now(),
          deliveryDates: [],
        ),
      );

      // Check if this is a new order
      if (existingOrder.id.isEmpty) {
        print('🆕 New order detected: ${newOrder.id} - ${newOrder.customerName}');
        _handleNewOrder(newOrder);
      }
      // Check if status changed
      else if (existingOrder.status != newOrder.status) {
        print('🔄 Order status changed: ${newOrder.id} - ${existingOrder.status} → ${newOrder.status}');
        _handleStatusChange(newOrder, existingOrder.status);
      }
    }
  }

  void _handleNewOrder(app_models.Order order) {
    print('🎯 Handling new order: ${order.id}');
    
    // Send notification for new order
    _notificationService?.notifyOrderReceived(order);
    
    // Log new order details
    print('📋 New Order Details:');
    print('   ID: ${order.id}');
    print('   Customer: ${order.customerName}');
    print('   Phone: ${order.customerPhone}');
    print('   Address: ${order.customerAddress}');
    print('   Amount: ₹${order.totalAmount}');
    print('   Items: ${order.items.length}');
    print('   Status: ${order.status}');
    
    // Send admin notification about new order
    _sendNewOrderAdminNotification(order);
  }

  void _handleStatusChange(app_models.Order order, String previousStatus) {
    print('🔄 Order status change: ${order.id} - $previousStatus → ${order.status}');
    
    switch (order.status) {
      case 'RUNNING':
        _notificationService?.notifyOrderPicked(order);
        break;
      case 'COMPLETED':
        _notificationService?.notifyOrderDelivered(order);
        break;
      case 'CANCELLED':
        _notificationService?.sendCustomNotification(
          title: 'Order Cancelled',
          message: 'Order ${order.id} has been cancelled',
        );
        break;
    }
  }

  // Send admin notification for new orders
  Future<void> _sendNewOrderAdminNotification(app_models.Order order) async {
    try {
      final adminNotification = {
        'type': 'NEW_ORDER_RECEIVED',
        'title': 'New Order Received',
        'message': 'New order ${order.id} received from ${order.customerName}',
        'orderId': order.id,
        'priority': 'medium',
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
        'details': {
          'customerName': order.customerName,
          'customerPhone': order.customerPhone,
          'customerAddress': order.customerAddress,
          'totalAmount': order.totalAmount,
          'paymentMethod': order.paymentMethod,
          'items': order.items.map((item) => {
            'name': item.name,
            'quantity': item.quantity,
            'price': item.price,
            'total': item.price * item.quantity,
          }).toList(),
          'orderDate': order.orderDate.toIso8601String(),
        },
      };

      await _firebaseService.firestore?.collection('admin_notifications').add(adminNotification);
      print('✅ New order admin notification sent: ${order.id}');
    } catch (e) {
      print('❌ Error sending new order admin notification: $e');
    }
  }

  // Order Operations
  Future<bool> acceptOrder(String orderId) async {
    try {
      print('✅ Accepting order: $orderId');
      
      // Update order status to RUNNING
      await _firebaseService.updateOrderStatus(orderId, 'RUNNING');
      
      // Get current location for tracking
      final location = await _locationService.getCurrentLocation();
      if (location != null) {
        await _firebaseService.updateOrder(orderId, {
          'pickupLatitude': location.latitude,
          'pickupLongitude': location.longitude,
          'pickupTime': FieldValue.serverTimestamp(),
        });
      }

      // Refresh orders to get updated data
      await _refreshOrders();
      
      print('✅ Order $orderId accepted successfully');
      return true;
    } catch (e) {
      print('❌ Error accepting order $orderId: $e');
      return false;
    }
  }

  Future<bool> rejectOrder(String orderId, {String? reason}) async {
    try {
      print('❌ Rejecting order: $orderId');
      
      await _firebaseService.updateOrderStatus(orderId, 'CANCELLED', notes: reason);
      
      // Create rejection record
      await _firebaseService.firestore?.collection('order_rejections').add({
        'orderId': orderId,
        'reason': reason ?? 'No reason provided',
        'rejectedAt': FieldValue.serverTimestamp(),
        'rejectedBy': 'agent',
      });

      await _refreshOrders();
      
      print('✅ Order $orderId rejected successfully');
      return true;
    } catch (e) {
      print('❌ Error rejecting order $orderId: $e');
      return false;
    }
  }

  Future<bool> pickupOrder(String orderId) async {
    try {
      print('📦 Picking up order: $orderId');
      
      // Get current location
      final location = await _locationService.getCurrentLocation();
      
      final updateData = {
        'status': 'RUNNING',
        'pickedUpAt': FieldValue.serverTimestamp(),
        if (location != null) ...{
          'pickupLatitude': location.latitude,
          'pickupLongitude': location.longitude,
        },
      };

      await _firebaseService.updateOrder(orderId, updateData);
      
      // Get the order to send notification
      final order = await _firebaseService.getOrderById(orderId);
      if (order != null) {
        await _notificationService?.notifyOrderPicked(order);
      }

      await _refreshOrders();
      
      print('✅ Order $orderId picked up successfully');
      return true;
    } catch (e) {
      print('❌ Error picking up order $orderId: $e');
      return false;
    }
  }

  Future<bool> completeOrder(String orderId, {String? deliveryNotes}) async {
    try {
      print('🎉 Completing order: $orderId');
      
      // Get current location for delivery confirmation
      final location = await _locationService.getCurrentLocation();
      
      final updateData = {
        'status': 'COMPLETED',
        'completedAt': FieldValue.serverTimestamp(),
        'deliveryNotes': deliveryNotes,
        if (location != null) ...{
          'deliveryLatitude': location.latitude,
          'deliveryLongitude': location.longitude,
        },
      };

      await _firebaseService.updateOrder(orderId, updateData);
      
      // Get the order to send notification and process earnings
      final order = await _firebaseService.getOrderById(orderId);
      if (order != null) {
        await _notificationService?.notifyOrderDelivered(order);
        
        // Process earnings for this completed order
        await _earningsService.processOrderCompletion(order);
        
        // Create complete order record with invoice, shipping, and payment details
        await _firebaseService.createCompleteOrderRecord(order);
        
        // Create detailed completed order record for admin
        await _createDetailedCompletedOrderRecord(order, location, deliveryNotes);
        
        // Send detailed admin notification
        await _sendDetailedAdminNotification(order, location, deliveryNotes);
      }

      // Create delivery record
      await _createDeliveryRecord(orderId, location, deliveryNotes);

      await _refreshOrders();
      
      print('✅ Order $orderId completed successfully with earnings processed');
      return true;
    } catch (e) {
      print('❌ Error completing order $orderId: $e');
      return false;
    }
  }

  Future<void> _createDeliveryRecord(String orderId, dynamic location, String? notes) async {
    try {
      final deliveryRecord = {
        'orderId': orderId,
        'deliveredAt': FieldValue.serverTimestamp(),
        'deliveryNotes': notes ?? '',
        'agentId': 'current_agent', // Replace with actual agent ID
        if (location != null) ...{
          'deliveryLatitude': location.latitude,
          'deliveryLongitude': location.longitude,
        },
      };

      await _firebaseService.firestore?.collection('deliveries').add(deliveryRecord);
      print('✅ Delivery record created for order: $orderId');
    } catch (e) {
      print('❌ Error creating delivery record: $e');
    }
  }

  // Create detailed completed order record for admin
  Future<void> _createDetailedCompletedOrderRecord(app_models.Order order, dynamic location, String? deliveryNotes) async {
    try {
      final completedOrderRecord = {
        'orderId': order.id,
        'orderDetails': {
          'customerName': order.customerName,
          'customerPhone': order.customerPhone,
          'customerAddress': order.customerAddress,
          'totalAmount': order.totalAmount,
          'paymentMethod': order.paymentMethod,
          'items': order.items.map((item) => {
            'name': item.name,
            'quantity': item.quantity,
            'price': item.price,
            'total': item.price * item.quantity,
          }).toList(),
        },
        'completionDetails': {
          'completedAt': FieldValue.serverTimestamp(),
          'completedBy': 'current_agent', // Replace with actual agent ID
          'deliveryNotes': deliveryNotes ?? '',
          'deliveryLocation': location != null ? {
            'latitude': location.latitude,
            'longitude': location.longitude,
          } : null,
        },
        'agentDetails': {
          'agentId': 'current_agent', // Replace with actual agent ID
          'agentName': 'Current Agent', // Replace with actual agent name
          'completionTime': DateTime.now().toIso8601String(),
        },
        'orderTimeline': {
          'orderCreated': order.orderDate.toIso8601String(),
          'orderAccepted': order.orderDate.toIso8601String(), // You can track this separately
          'orderCompleted': DateTime.now().toIso8601String(),
        },
        'metadata': {
          'source': 'agent_app',
          'version': '1.0',
          'platform': 'android',
        },
      };

      await _firebaseService.firestore?.collection('completed_orders').add(completedOrderRecord);
      print('✅ Detailed completed order record created for admin: ${order.id}');
    } catch (e) {
      print('❌ Error creating detailed completed order record: $e');
    }
  }

  // Send detailed admin notification
  Future<void> _sendDetailedAdminNotification(app_models.Order order, dynamic location, String? deliveryNotes) async {
    try {
      final adminNotification = {
        'type': 'ORDER_COMPLETED',
        'title': 'Order Completed Successfully',
        'message': 'Order ${order.id} has been completed by agent',
        'orderId': order.id,
        'priority': 'high',
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
        'details': {
          'customerName': order.customerName,
          'customerPhone': order.customerPhone,
          'totalAmount': order.totalAmount,
          'paymentMethod': order.paymentMethod,
          'completedAt': DateTime.now().toIso8601String(),
          'deliveryNotes': deliveryNotes ?? '',
          'deliveryLocation': location != null ? {
            'latitude': location.latitude,
            'longitude': location.longitude,
          } : null,
          'items': order.items.map((item) => {
            'name': item.name,
            'quantity': item.quantity,
            'price': item.price,
            'total': item.price * item.quantity,
          }).toList(),
        },
      };

      await _firebaseService.firestore?.collection('admin_notifications').add(adminNotification);
      print('✅ Detailed admin notification sent for order: ${order.id}');
    } catch (e) {
      print('❌ Error sending detailed admin notification: $e');
    }
  }

  // Order Queries
  Future<List<app_models.Order>> getOrdersByStatus(String status) async {
    try {
      return await _firebaseService.getOrders(status: status);
    } catch (e) {
      print('❌ Error getting orders by status: $e');
      return [];
    }
  }

  Future<List<app_models.Order>> getTodaysOrders() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final snapshot = await _firebaseService.firestore
          ?.collection(FirebaseService.ordersCollection)
          .where('createdAt', isGreaterThanOrEqualTo: startOfDay)
          .where('createdAt', isLessThan: endOfDay)
          .orderBy('createdAt', descending: true)
          .get();

      if (snapshot?.docs.isEmpty ?? true) {
        return [];
      }

              return snapshot!.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return app_models.Order.fromJson(data);
      }).toList();
    } catch (e) {
      print('❌ Error getting today\'s orders: $e');
      return [];
    }
  }

  Future<List<app_models.Order>> getOrdersInRadius(double latitude, double longitude, double radiusKm) async {
    try {
      final orders = await _firebaseService.getOrders();
      
      return orders.where((order) {
        if (order.customerLatitude == null || order.customerLongitude == null) {
          return false;
        }
        
        final distance = _locationService.calculateDistance(
          latitude,
          longitude,
          order.customerLatitude!,
          order.customerLongitude!,
        );
        
        return distance <= radiusKm;
      }).toList();
    } catch (e) {
      print('❌ Error getting orders in radius: $e');
      return [];
    }
  }

  // Batch Operations
  Future<bool> acceptMultipleOrders(List<String> orderIds) async {
    try {
      final batch = _firebaseService.firestore?.batch();
      if (batch == null) return false;

      for (final orderId in orderIds) {
        final docRef = _firebaseService.firestore!
            .collection(FirebaseService.ordersCollection)
            .doc(orderId);
        
        batch.update(docRef, {
          'status': 'RUNNING',
          'acceptedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      await _refreshOrders();
      
      print('✅ Accepted ${orderIds.length} orders successfully');
      return true;
    } catch (e) {
      print('❌ Error accepting multiple orders: $e');
      return false;
    }
  }

  Future<bool> completeMultipleOrders(List<String> orderIds) async {
    try {
      final batch = _firebaseService.firestore?.batch();
      if (batch == null) return false;

      for (final orderId in orderIds) {
        final docRef = _firebaseService.firestore!
            .collection(FirebaseService.ordersCollection)
            .doc(orderId);
        
        batch.update(docRef, {
          'status': 'COMPLETED',
          'completedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      
      // Send notifications for completed orders
      final orders = await Future.wait(
        orderIds.map((id) => _firebaseService.getOrderById(id)),
      );
      
      final validOrders = orders.whereType<app_models.Order>().toList();
      await _notificationService?.sendBatchNotifications(validOrders, 'delivered');
      
      await _refreshOrders();
      
      print('✅ Completed ${orderIds.length} orders successfully');
      return true;
    } catch (e) {
      print('❌ Error completing multiple orders: $e');
      return false;
    }
  }

  // Analytics and Reporting
  Future<Map<String, dynamic>> getOrderAnalytics() async {
    try {
      final orders = _cachedOrders.isNotEmpty ? _cachedOrders : await _firebaseService.getOrders();
      
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      
      final todaysOrders = orders.where((order) => 
        order.orderDate.isAfter(startOfDay)).toList();
      
      final newOrders = orders.where((order) => 
        order.status.toUpperCase() == 'NEW').toList();
      
      final runningOrders = orders.where((order) => 
        order.status.toUpperCase() == 'RUNNING').toList();
      
      final completedOrders = orders.where((order) => 
        order.status.toUpperCase() == 'COMPLETED').toList();

      final todayRevenue = todaysOrders.fold<double>(
        0, (sum, order) => sum + order.totalAmount);
      
      final totalRevenue = completedOrders.fold<double>(
        0, (sum, order) => sum + order.totalAmount);

      return {
        'totalOrders': orders.length,
        'todaysOrders': todaysOrders.length,
        'newOrders': newOrders.length,
        'runningOrders': runningOrders.length,
        'completedOrders': completedOrders.length,
        'todayRevenue': todayRevenue,
        'totalRevenue': totalRevenue,
        'averageOrderValue': orders.isNotEmpty ? totalRevenue / orders.length : 0,
        'completionRate': orders.isNotEmpty ? (completedOrders.length / orders.length) * 100 : 0,
      };
    } catch (e) {
      print('❌ Error getting order analytics: $e');
      return {};
    }
  }

  // Search and Filter
  Future<List<app_models.Order>> searchOrders(String query) async {
    try {
      final orders = _cachedOrders.isNotEmpty ? _cachedOrders : await _firebaseService.getOrders();
      
      final lowercaseQuery = query.toLowerCase();
      
      return orders.where((order) {
        return order.id.toLowerCase().contains(lowercaseQuery) ||
               order.customerName.toLowerCase().contains(lowercaseQuery) ||
               order.customerPhone.contains(query) ||
               order.customerAddress.toLowerCase().contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      print('❌ Error searching orders: $e');
      return [];
    }
  }

  Future<List<app_models.Order>> filterOrders({
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    double? minAmount,
    double? maxAmount,
  }) async {
    try {
      final orders = _cachedOrders.isNotEmpty ? _cachedOrders : await _firebaseService.getOrders();
      
      return orders.where((order) {
        if (status != null && order.status.toUpperCase() != status.toUpperCase()) {
          return false;
        }
        
        if (startDate != null && order.orderDate.isBefore(startDate)) {
          return false;
        }
        
        if (endDate != null && order.orderDate.isAfter(endDate)) {
          return false;
        }
        
        if (minAmount != null && order.totalAmount < minAmount) {
          return false;
        }
        
        if (maxAmount != null && order.totalAmount > maxAmount) {
          return false;
        }
        
        return true;
      }).toList();
    } catch (e) {
      print('❌ Error filtering orders: $e');
      return [];
    }
  }

  // Cache Management
  void clearCache() {
    _cachedOrders.clear();
  }

  Future<void> refreshCache() async {
    await _refreshOrders();
  }

  // Cleanup
  void dispose() {
    _refreshTimer?.cancel();
    _ordersController.close();
    _orderStatusController.close();
    _notificationService?.dispose();
  }
} 