import 'dart:convert';
import '../models/order.dart';

class DemoService {
  static final DemoService _instance = DemoService._internal();
  factory DemoService() => _instance;
  DemoService._internal();

  // Demo user data
  Map<String, dynamic> getDemoUser() {
    return {
      'id': '1',
      'name': 'Admin User',
      'email': 'admin@dailymilk.com',
      'role': 'admin',
      'avatar': 'https://via.placeholder.com/150',
    };
  }

  // Demo analytics data
  Map<String, dynamic> getDemoAnalytics() {
    return {
      'total_orders': 156,
      'total_revenue': 125000.0,
      'new_orders': 12,
      'running_orders': 8,
      'completed_orders': 136,
      'total_customers': 89,
      'monthly_growth': 15.5,
      'average_order_value': 801.28,
    };
  }

  // Demo orders data
  List<Order> getDemoOrders() {
    return [
      Order(
        id: 'ORD001',
        customerId: 'CUST001',
        customerName: 'John Doe',
        customerPhone: '+91 9876543210',
        customerAddress: '123 Main Street, City, State 12345',
        items: [
          OrderItem(
            id: 'ITEM001',
            name: 'Amul - Cheese',
            imageUrl: 'https://via.placeholder.com/100x100?text=Cheese',
            price: 72.0,
            originalPrice: 90.0,
            variation: '200 g',
            startDate: DateTime.now().subtract(const Duration(days: 2)),
            deliveryTime: 0,
            quantity: 2,
            totalDelivery: 15,
          ),
          OrderItem(
            id: 'ITEM002',
            name: 'Amul - Milk',
            imageUrl: 'https://via.placeholder.com/100x100?text=Milk',
            price: 45.0,
            originalPrice: 50.0,
            variation: '1 L',
            startDate: DateTime.now().subtract(const Duration(days: 2)),
            deliveryTime: 0,
            quantity: 3,
            totalDelivery: 15,
          ),
        ],
        subtotal: 279.0,
        deliveryCharge: 50.0,
        couponAmount: 0.0,
        totalAmount: 329.0,
        paymentMethod: 'Cash On Delivery',
        transactionId: 'TXN001',
        status: 'NEW',
        orderDate: DateTime.now().subtract(const Duration(hours: 2)),
        deliveryDates: ['Mon 31', 'Tue 01', 'Wed 02', 'Thu 03', 'Fri 04'],
      ),
      Order(
        id: 'ORD002',
        customerId: 'CUST002',
        customerName: 'Jane Smith',
        customerPhone: '+91 9876543211',
        customerAddress: '456 Oak Avenue, City, State 12345',
        items: [
          OrderItem(
            id: 'ITEM003',
            name: 'Amul - Butter',
            imageUrl: 'https://via.placeholder.com/100x100?text=Butter',
            price: 55.0,
            originalPrice: 65.0,
            variation: '100 g',
            startDate: DateTime.now().subtract(const Duration(days: 1)),
            deliveryTime: 0,
            quantity: 1,
            totalDelivery: 10,
          ),
        ],
        subtotal: 55.0,
        deliveryCharge: 30.0,
        couponAmount: 5.0,
        totalAmount: 80.0,
        paymentMethod: 'Razorpay',
        transactionId: 'TXN002',
        status: 'RUNNING',
        orderDate: DateTime.now().subtract(const Duration(hours: 5)),
        deliveryDates: ['Mon 31', 'Tue 01', 'Wed 02'],
      ),
      Order(
        id: 'ORD003',
        customerId: 'CUST003',
        customerName: 'Mike Johnson',
        customerPhone: '+91 9876543212',
        customerAddress: '789 Pine Street, City, State 12345',
        items: [
          OrderItem(
            id: 'ITEM004',
            name: 'Amul - Curd',
            imageUrl: 'https://via.placeholder.com/100x100?text=Curd',
            price: 35.0,
            originalPrice: 40.0,
            variation: '500 g',
            startDate: DateTime.now().subtract(const Duration(days: 3)),
            deliveryTime: 0,
            quantity: 2,
            totalDelivery: 12,
          ),
          OrderItem(
            id: 'ITEM005',
            name: 'Amul - Ghee',
            imageUrl: 'https://via.placeholder.com/100x100?text=Ghee',
            price: 120.0,
            originalPrice: 150.0,
            variation: '1 L',
            startDate: DateTime.now().subtract(const Duration(days: 3)),
            deliveryTime: 0,
            quantity: 1,
            totalDelivery: 12,
          ),
        ],
        subtotal: 190.0,
        deliveryCharge: 40.0,
        couponAmount: 0.0,
        totalAmount: 230.0,
        paymentMethod: 'Cash On Delivery',
        transactionId: 'TXN003',
        status: 'COMPLETED',
        orderDate: DateTime.now().subtract(const Duration(days: 3)),
        deliveryDates: ['Mon 28', 'Tue 29', 'Wed 30'],
      ),
    ];
  }

  // Demo notifications
  List<Map<String, dynamic>> getDemoNotifications() {
    return [
      {
        'id': 'NOTIF001',
        'title': 'New Order Received',
        'message': 'Order ORD001 has been placed by John Doe',
        'type': 'order',
        'read': false,
        'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
      },
      {
        'id': 'NOTIF002',
        'title': 'Order Status Updated',
        'message': 'Order ORD002 is now in progress',
        'type': 'status',
        'read': false,
        'timestamp': DateTime.now().subtract(const Duration(minutes: 15)),
      },
      {
        'id': 'NOTIF003',
        'title': 'Payment Received',
        'message': 'Payment received for order ORD003',
        'type': 'payment',
        'read': true,
        'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
      },
    ];
  }

  // Demo Teja app orders
  List<Order> getDemoTejaOrders() {
    return [
      Order(
        id: 'TEJA001',
        customerId: 'TEJA_CUST001',
        customerName: 'Sarah Wilson',
        customerPhone: '+91 9876543213',
        customerAddress: '321 Elm Street, City, State 12345',
        items: [
          OrderItem(
            id: 'TEJA_ITEM001',
            name: 'Amul - Paneer',
            imageUrl: 'https://via.placeholder.com/100x100?text=Paneer',
            price: 85.0,
            originalPrice: 100.0,
            variation: '200 g',
            startDate: DateTime.now(),
            deliveryTime: 0,
            quantity: 1,
            totalDelivery: 7,
          ),
        ],
        subtotal: 85.0,
        deliveryCharge: 25.0,
        couponAmount: 0.0,
        totalAmount: 110.0,
        paymentMethod: 'Cash On Delivery',
        transactionId: 'TEJA_TXN001',
        status: 'NEW',
        orderDate: DateTime.now().subtract(const Duration(minutes: 30)),
        deliveryDates: ['Mon 31', 'Tue 01', 'Wed 02', 'Thu 03', 'Fri 04', 'Sat 05', 'Sun 06'],
      ),
      Order(
        id: 'TEJA002',
        customerId: 'TEJA_CUST002',
        customerName: 'David Brown',
        customerPhone: '+91 9876543214',
        customerAddress: '654 Maple Drive, City, State 12345',
        items: [
          OrderItem(
            id: 'TEJA_ITEM002',
            name: 'Amul - Ice Cream',
            imageUrl: 'https://via.placeholder.com/100x100?text=Ice+Cream',
            price: 65.0,
            originalPrice: 75.0,
            variation: '500 ml',
            startDate: DateTime.now(),
            deliveryTime: 0,
            quantity: 2,
            totalDelivery: 10,
          ),
        ],
        subtotal: 130.0,
        deliveryCharge: 30.0,
        couponAmount: 10.0,
        totalAmount: 150.0,
        paymentMethod: 'Razorpay',
        transactionId: 'TEJA_TXN002',
        status: 'NEW',
        orderDate: DateTime.now().subtract(const Duration(minutes: 45)),
        deliveryDates: ['Mon 31', 'Tue 01', 'Wed 02', 'Thu 03', 'Fri 04', 'Sat 05'],
      ),
    ];
  }

  // Simulate API delay
  Future<void> simulateApiDelay() async {
    await Future.delayed(const Duration(milliseconds: 800));
  }

  // Simulate login
  Future<Map<String, dynamic>> simulateLogin(String email, String password) async {
    await simulateApiDelay();
    
    if (email == 'admin@dailymilk.com' && password == 'password123') {
      return {
        'success': true,
        'token': 'demo_token_123456789',
        'user': getDemoUser(),
      };
    } else {
      throw Exception('Invalid credentials');
    }
  }

  // Simulate getting orders
  Future<List<Order>> simulateGetOrders({String? status}) async {
    await simulateApiDelay();
    
    final orders = getDemoOrders();
    if (status != null) {
      return orders.where((order) => order.status.toUpperCase() == status.toUpperCase()).toList();
    }
    return orders;
  }

  // Simulate getting analytics
  Future<Map<String, dynamic>> simulateGetAnalytics() async {
    await simulateApiDelay();
    return getDemoAnalytics();
  }

  // Simulate getting notifications
  Future<List<Map<String, dynamic>>> simulateGetNotifications() async {
    await simulateApiDelay();
    return getDemoNotifications();
  }

  // Simulate getting Teja orders
  Future<List<Order>> simulateGetTejaOrders() async {
    await simulateApiDelay();
    return getDemoTejaOrders();
  }
} 