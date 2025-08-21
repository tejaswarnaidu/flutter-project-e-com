import 'package:flutter/material.dart';

class AppConstants {
  // API Configuration
  static const String baseUrl = 'https://dailymilk-admin-api.com/api/v1';
  static const String tejaAppBaseUrl = 'https://teja-app-api.com/api/v1';
  static const String websocketUrl = 'wss://dailymilk-admin-api.com/ws';
  
  // API Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String ordersEndpoint = '/orders';
  static const String productsEndpoint = '/products';
  static const String customersEndpoint = '/customers';
  static const String analyticsEndpoint = '/analytics';
  static const String notificationsEndpoint = '/notifications';
  
  // Colors
  static const Color primaryColor = Color(0xFFE53935);
  static const Color secondaryColor = Color(0xFFFF6B6B);
  static const Color accentColor = Color(0xFF4CAF50);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color cardColor = Colors.white;
  static const Color textPrimaryColor = Color(0xFF212121);
  static const Color textSecondaryColor = Color(0xFF757575);
  
  // Order Status
  static const String statusNew = 'NEW';
  static const String statusRunning = 'RUNNING';
  static const String statusCompleted = 'COMPLETED';
  static const String statusCancelled = 'CANCELLED';
  
  // Payment Methods
  static const String paymentCash = 'Cash On Delivery';
  static const String paymentOnline = 'Online Payment';
  static const String paymentRazorpay = 'Razorpay';
  
  // Shared Preferences Keys
  static const String tokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String isLoggedInKey = 'is_logged_in';
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const double cardElevation = 4.0;
  
  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String displayDateFormat = 'dd MMM yyyy';
  static const String displayTimeFormat = 'HH:mm';
}
