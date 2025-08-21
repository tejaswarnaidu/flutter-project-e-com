import 'package:flutter/material.dart';

import 'features/auth/login_page.dart';
import 'features/auth/signup_page.dart';
import 'features/dashboard/dashboard_page.dart';
import 'features/dashboard/enhanced_dashboard_page.dart';
import 'features/dashboard/real_time_orders_page.dart';
import 'features/dashboard/enhanced_teja_integration_page.dart';
import 'features/dashboard/products_page.dart';
import 'features/maps/maps_page.dart';
import 'features/admin/admin_delivery_dashboard.dart';
import 'features/earnings/earnings_page.dart';
import 'features/earnings/withdrawal_page.dart';
import 'features/wallet/wallet_page.dart';

class Routes {
  static const login = '/login';
  static const signup = '/signup';
  static const dashboard = '/dashboard';
  static const enhancedDashboard = '/enhanced-dashboard';
  static const realtimeOrders = '/realtime-orders';
  static const tejaIntegration = '/teja-integration';
  static const products = '/products';
  static const maps = '/maps';
  static const adminDeliveries = '/admin-deliveries';
  static const earnings = '/earnings';
  static const withdrawal = '/withdrawal';
  static const wallet = '/wallet';

  static Map<String, WidgetBuilder> appRoutes = {
    login: (context) => const LoginPage(),
    signup: (context) => const SignupPage(),
    dashboard: (context) => const DashboardPage(),
    enhancedDashboard: (context) => const EnhancedDashboardPage(),
    realtimeOrders: (context) => const RealTimeOrdersPage(),
    tejaIntegration: (context) => const EnhancedTejaIntegrationPage(),
    products: (context) => const ProductsPage(),
    maps: (context) => const MapsPage(),
    adminDeliveries: (context) => const AdminDeliveryDashboard(),
    earnings: (context) => const EarningsPage(),
    withdrawal: (context) => const WithdrawalPage(),
    wallet: (context) => const WalletPage(),
  };
}
