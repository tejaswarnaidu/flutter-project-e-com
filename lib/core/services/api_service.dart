import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../models/order.dart';
import 'demo_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  late Dio _tejaDio;

  void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _tejaDio = Dio(BaseOptions(
      baseUrl: AppConstants.tejaAppBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString(AppConstants.tokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        print('API Error: ${error.message}');
        handler.next(error);
      },
    ));

    _tejaDio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString(AppConstants.tokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        print('Teja API Error: ${error.message}');
        handler.next(error);
      },
    ));
  }

  // Authentication
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // For demo purposes, use demo service
      final demoService = DemoService();
      final response = await demoService.simulateLogin(email, password);
      
      if (response['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, response['token']);
        await prefs.setString(AppConstants.userDataKey, jsonEncode(response['user']));
        await prefs.setBool(AppConstants.isLoggedInKey, true);
      }
      
      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (e) {
      print('Logout error: $e');
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.tokenKey);
      await prefs.remove(AppConstants.userDataKey);
      await prefs.setBool(AppConstants.isLoggedInKey, false);
    }
  }

  // Orders
  Future<List<Order>> getOrders({String? status, String? customerId}) async {
    try {
      // For demo purposes, use demo service
      final demoService = DemoService();
      return await demoService.simulateGetOrders(status: status);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Order?> getOrderById(String orderId) async {
    try {
      final response = await _dio.get('${AppConstants.ordersEndpoint}/$orderId');
      
      if (response.statusCode == 200) {
        return Order.fromJson(response.data['order']);
      }
      
      return null;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<bool> updateOrderStatus(String orderId, String status, {String? notes}) async {
    try {
      final response = await _dio.put('${AppConstants.ordersEndpoint}/$orderId/status', data: {
        'status': status,
        if (notes != null) 'notes': notes,
      });
      
      return response.statusCode == 200;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<bool> assignOrderToAgent(String orderId, String agentId) async {
    try {
      final response = await _dio.put('${AppConstants.ordersEndpoint}/$orderId/assign', data: {
        'agent_id': agentId,
      });
      
      return response.statusCode == 200;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Analytics
  Future<Map<String, dynamic>> getAnalytics() async {
    try {
      // For demo purposes, use demo service
      final demoService = DemoService();
      return await demoService.simulateGetAnalytics();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getOrderAnalytics() async {
    try {
      final response = await _dio.get('${AppConstants.analyticsEndpoint}/orders');
      
      if (response.statusCode == 200) {
        return response.data;
      }
      
      return {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Customers
  Future<List<Map<String, dynamic>>> getCustomers() async {
    try {
      final response = await _dio.get(AppConstants.customersEndpoint);
      
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['customers'] ?? []);
      }
      
      return [];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>?> getCustomerById(String customerId) async {
    try {
      final response = await _dio.get('${AppConstants.customersEndpoint}/$customerId');
      
      if (response.statusCode == 200) {
        return response.data['customer'];
      }
      
      return null;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Products
  Future<List<Map<String, dynamic>>> getProducts() async {
    try {
      final response = await _dio.get(AppConstants.productsEndpoint);
      
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['products'] ?? []);
      }
      
      return [];
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Teja App Integration
  Future<List<Order>> getTejaAppOrders() async {
    try {
      // For demo purposes, use demo service
      final demoService = DemoService();
      return await demoService.simulateGetTejaOrders();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<bool> syncTejaAppOrder(String orderId) async {
    try {
      final response = await _tejaDio.get('/orders/$orderId');
      
      if (response.statusCode == 200) {
        final orderData = response.data['order'];
        // Sync to admin dashboard
        await _dio.post('${AppConstants.ordersEndpoint}/sync', data: orderData);
        return true;
      }
      
      return false;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Notifications
  Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      // For demo purposes, use demo service
      final demoService = DemoService();
      return await demoService.simulateGetNotifications();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<bool> markNotificationAsRead(String notificationId) async {
    try {
      final response = await _dio.put('${AppConstants.notificationsEndpoint}/$notificationId/read');
      return response.statusCode == 200;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Error handling
  Exception _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return Exception('Connection timeout. Please check your internet connection.');
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final message = error.response?.data?['message'] ?? 'Server error occurred.';
          return Exception('Error $statusCode: $message');
        case DioExceptionType.cancel:
          return Exception('Request was cancelled.');
        default:
          return Exception('Network error occurred. Please try again.');
      }
    }
    return Exception('An unexpected error occurred.');
  }
} 