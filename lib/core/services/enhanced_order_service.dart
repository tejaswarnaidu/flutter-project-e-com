import 'dart:async';
import 'dart:convert';
import '../models/order.dart' as app_models;
import '../models/complete_order.dart';
import 'firebase_service.dart';
import 'notification_service.dart';

class EnhancedOrderService {
  final FirebaseService _firebaseService;
  final NotificationService _notificationService;
  
  // Stream controllers for real-time updates
  final StreamController<List<app_models.Order>> _ordersController = StreamController<List<app_models.Order>>.broadcast();
  final StreamController<app_models.Order> _newOrderController = StreamController<app_models.Order>.broadcast();
  final StreamController<CompleteOrder> _completedOrderController = StreamController<CompleteOrder>.broadcast();
  
  // Streams for external consumption
  Stream<List<app_models.Order>> get ordersStream => _ordersController.stream;
  Stream<app_models.Order> get newOrderStream => _newOrderController.stream;
  Stream<CompleteOrder> get completedOrderStream => _completedOrderController.stream;
  
  // Internal state
  List<app_models.Order> _orders = [];
  List<CompleteOrder> _completedOrders = [];
  bool _isInitialized = false;
  
  EnhancedOrderService(this._firebaseService, this._notificationService) {
    _initialize();
  }
  
  Future<void> _initialize() async {
    if (_isInitialized) return;
    
    try {
      await _loadInitialData();
      await _startRealtimeMonitoring();
      _isInitialized = true;
    } catch (e) {
      print('EnhancedOrderService initialization error: $e');
    }
  }
  
  Future<void> _loadInitialData() async {
    try {
      // Load existing orders
      final orders = await _firebaseService.getOrders();
      _orders = orders;
      _ordersController.add(_orders);
      
      // Load completed orders
      final completedOrders = await _firebaseService.getAllCompleteOrders();
      _completedOrders = completedOrders;
      for (final order in completedOrders) {
        _completedOrderController.add(order);
      }
    } catch (e) {
      print('Error loading initial data: $e');
    }
  }
  
  Future<void> _startRealtimeMonitoring() async {
    try {
      // Watch for new orders
      _firebaseService.watchOrders().listen((orders) {
        for (final order in orders) {
          _processOrderUpdates(order);
        }
      });
      
      // Watch for completed orders
      _watchCompletedOrders();
    } catch (e) {
      print('Error starting realtime monitoring: $e');
    }
  }
  
  Future<void> _watchCompletedOrders() async {
    try {
      // This would be implemented in FirebaseService
      // For now, we'll handle it through the order completion process
    } catch (e) {
      print('Error watching completed orders: $e');
    }
  }
  
  void _processOrderUpdates(app_models.Order order) {
    final existingIndex = _orders.indexWhere((o) => o.id == order.id);
    
    if (existingIndex == -1) {
      // New order
      _orders.add(order);
      _newOrderController.add(order);
    } else {
      // Updated order
      _orders[existingIndex] = order;
      
      // Check if order was completed
      if (order.status == 'COMPLETED' && _orders[existingIndex].status != 'COMPLETED') {
        _handleOrderCompletion(order);
      }
    }
    
    _ordersController.add(_orders);
  }
  
  void _handleNewOrder(app_models.Order order) {
    _newOrderController.add(order);
    _sendTejaAppNotification(order, 'NEW_ORDER');
    _sendAdminNotification(order, 'NEW_ORDER');
  }
  
  void _handleStatusChange(app_models.Order order, String previousStatus) {
    switch (order.status) {
      case 'ACCEPTED':
        _notificationService.notifyOrderAccepted(order);
        _sendTejaAppNotification(order, 'ORDER_ACCEPTED');
        _sendAdminNotification(order, 'ORDER_ACCEPTED');
        break;
      case 'PICKED_UP':
        _notificationService.notifyOrderPickedUp(order);
        _sendTejaAppNotification(order, 'ORDER_PICKED_UP');
        _sendAdminNotification(order, 'ORDER_PICKED_UP');
        break;
      case 'RUNNING':
        _notificationService.notifyOrderInTransit(order);
        _sendTejaAppNotification(order, 'ORDER_IN_TRANSIT');
        _sendAdminNotification(order, 'ORDER_IN_TRANSIT');
        break;
      case 'COMPLETED':
        _handleOrderCompletion(order);
        break;
      case 'CANCELLED':
        _notificationService.notifyOrderCancelled(order);
        _sendTejaAppNotification(order, 'ORDER_CANCELLED');
        _sendAdminNotification(order, 'ORDER_CANCELLED');
        break;
    }
  }
  
  Future<void> _handleOrderCompletion(app_models.Order order) async {
    try {
      _notificationService.notifyOrderCompleted(order);
      _sendTejaAppNotification(order, 'ORDER_COMPLETED');
      _sendAdminNotification(order, 'ORDER_COMPLETED');
      
      // Create complete order record
      await _firebaseService.createCompleteOrderRecord(order);
      
      // The complete order will be loaded from Firestore in the next data refresh
      
    } catch (e) {
      print('Error handling order completion: $e');
    }
  }
  

  
  Future<void> _sendTejaAppNotification(app_models.Order order, String eventType) async {
    try {
      // Send notification to Teja application
      await _notificationService.showNotification(
        title: 'Order Update',
        body: 'Order ${order.id} status: $eventType',
        payload: jsonEncode({
          'orderId': order.id,
          'eventType': eventType,
        }),
      );
      print('Teja app notification sent successfully');
    } catch (e) {
      print('Error sending Teja app notification: $e');
    }
  }
  
  Future<void> _sendAdminNotification(app_models.Order order, String eventType) async {
    try {
      // Send notification to admin
      await _notificationService.showNotification(
        title: 'Admin Notification',
        body: 'Order ${order.id} status: $eventType',
        payload: jsonEncode({
          'orderId': order.id,
          'eventType': eventType,
        }),
      );
    } catch (e) {
      print('Error sending admin notification: $e');
    }
  }
  
  // Public methods for order management
  Future<bool> acceptOrder(String orderId) async {
    try {
      await _firebaseService.updateOrderStatus(orderId, 'ACCEPTED');
      return true;
    } catch (e) {
      print('Error accepting order: $e');
      return false;
    }
  }
  
  Future<bool> pickupOrder(String orderId) async {
    try {
      await _firebaseService.updateOrderStatus(orderId, 'PICKED_UP');
      return true;
    } catch (e) {
      print('Error picking up order: $e');
      return false;
    }
  }
  
  Future<bool> startDelivery(String orderId) async {
    try {
      await _firebaseService.updateOrderStatus(orderId, 'RUNNING');
      return true;
    } catch (e) {
      print('Error starting delivery: $e');
      return false;
    }
  }
  
  Future<bool> completeOrder(String orderId) async {
    try {
      await _firebaseService.updateOrderStatus(orderId, 'COMPLETED');
      return true;
    } catch (e) {
      print('Error completing order: $e');
      return false;
    }
  }
  
  Future<bool> cancelOrder(String orderId) async {
    try {
      await _firebaseService.updateOrderStatus(orderId, 'CANCELLED');
      return true;
    } catch (e) {
      print('Error cancelling order: $e');
      return false;
    }
  }
  
  // Getter methods
  List<app_models.Order> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }
  
  List<CompleteOrder> getCompletedOrders() {
    return _completedOrders;
  }
  
  app_models.Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }
  
  CompleteOrder? getCompleteOrderById(String orderId) {
    try {
      return _completedOrders.firstWhere((order) => order.orderId == orderId);
    } catch (e) {
      return null;
    }
  }
  
  // Dispose method
  void dispose() {
    _ordersController.close();
    _newOrderController.close();
    _completedOrderController.close();
  }
}
