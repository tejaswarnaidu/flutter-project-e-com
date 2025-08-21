import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../constants.dart';
import '../models/order.dart' as app_models;
import '../models/complete_order.dart';
import '../services/firebase_service.dart';
import '../services/order_management_service.dart';
import '../services/notification_service.dart';
import '../services/earnings_service.dart';
import '../services/order_service.dart';
import '../services/wallet_service.dart';
import '../services/app_initialization_service.dart';
import '../services/enhanced_order_service.dart';
import '../models/mock_user_credential.dart';
import '../models/agent_earnings.dart';
import '../models/wallet_transaction.dart';

class AppProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final OrderManagementService _orderManagementService = OrderManagementService();
  final NotificationService _notificationService = NotificationService();
  final EarningsService _earningsService = EarningsService();
  final OrderService _orderService = OrderService();
  final WalletService _walletService = WalletService();
  final AppInitializationService _appInitService = AppInitializationService();
  late final EnhancedOrderService _enhancedOrderService;
  
  // Make services accessible
  FirebaseService get firebaseService => _firebaseService;
  OrderManagementService get orderManagementService => _orderManagementService;
  NotificationService get notificationService => _notificationService;
  EarningsService get earningsService => _earningsService;
  OrderService get orderService => _orderService;
  WalletService get walletService => _walletService;
  AppInitializationService get appInitService => _appInitService;
  EnhancedOrderService get enhancedOrderService => _enhancedOrderService;

  // State variables
  bool _isLoading = false;
  bool _isAuthenticated = false;
  bool _isInitialized = false;
  Map<String, dynamic>? _userData;
  List<app_models.Order> _orders = [];
  List<app_models.Order> _newOrders = [];
  List<app_models.Order> _runningOrders = [];
  List<app_models.Order> _completedOrders = [];
  List<CompleteOrder> _completeOrders = [];
  Map<String, dynamic> _analytics = {};
  List<Map<String, dynamic>> _notifications = [];
  bool _isRealtimeConnected = false;
  AgentEarnings? _agentEarnings;
  List<EarningTransaction> _earningTransactions = [];
  List<WithdrawalRequest> _withdrawalRequests = [];
  
  // Wallet state
  AgentWallet? _agentWallet;
  List<WalletTransaction> _walletTransactions = [];

  // Constructor that starts initialization safely
  AppProvider() {
    // Initialize asynchronously without blocking the constructor
    _initializeAsync();
  }

  // Getters
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get isInitialized => _isInitialized;
  Map<String, dynamic>? get userData => _userData;
  List<app_models.Order> get orders => _orders;
  List<app_models.Order> get newOrders => _newOrders;
  List<app_models.Order> get runningOrders => _runningOrders;
  List<app_models.Order> get completedOrders => _completedOrders;
  List<CompleteOrder> get completeOrders => _completeOrders;
  Map<String, dynamic> get analytics => _analytics;
  List<Map<String, dynamic>> get notifications => _notifications;
  bool get isRealtimeConnected => _isRealtimeConnected;
  AgentEarnings? get agentEarnings => _agentEarnings;
  List<EarningTransaction> get earningTransactions => _earningTransactions;
  List<WithdrawalRequest> get withdrawalRequests => _withdrawalRequests;
  
  // Wallet getters
  AgentWallet? get agentWallet => _agentWallet;
  List<WalletTransaction> get walletTransactions => _walletTransactions;

  // Safe asynchronous initialization that doesn't block provider creation
  Future<void> _initializeAsync() async {
    try {
      await initialize();
    } catch (e) {
      print('Provider async initialization error: $e');
      // Don't rethrow - this prevents the provider from being created
    }
  }

  // Initialize the provider
  Future<void> initialize() async {
    try {
      print('=== APP PROVIDER INITIALIZATION START ===');
      _setLoading(true);
      
      // Initialize Firebase service
      print('🔄 Initializing Firebase service...');
      await _firebaseService.initialize();
      print('✅ Firebase service initialized');
      
      // Initialize other services
      print('🔄 Initializing other services...');
      _walletService.setFirebaseService(_firebaseService);
      _notificationService.setFirebaseService(_firebaseService);
      _earningsService.setFirebaseService(_firebaseService);
      _orderManagementService.setFirebaseService(_firebaseService);
      _orderManagementService.setEarningsService(_earningsService);
      _orderManagementService.setNotificationService(_notificationService);
      
      // Initialize enhanced order service
      _enhancedOrderService = EnhancedOrderService(_firebaseService, _notificationService);
      // EnhancedOrderService initializes itself in constructor
      print('✅ Other services initialized');
      
      // Initialize legacy services
      print('🔄 Initializing legacy services...');
      await _earningsService.initialize();
      await _orderManagementService.initialize();
      print('✅ Legacy services initialized');
      
      // Set up real-time monitoring
      print('🔄 Setting up real-time monitoring...');
      _setupOrderMonitoring();
      _setupEarningsMonitoring();
      _setupWalletMonitoring();
      print('✅ Real-time monitoring set up');
      
      // Check authentication status
      print('🔄 Checking authentication status...');
      await _checkAuthStatus();
      print('✅ Authentication status checked');
      
      if (_isAuthenticated) {
        print('🔄 User is authenticated, loading data...');
        // Load data with delay to prevent blocking UI
        Future.microtask(() async {
          await _loadInitialData();
          await _loadEarningsData();
          await _loadWalletData();
        });
      } else {
        print('ℹ️ User is not authenticated');
      }
      
      print('=== APP PROVIDER INITIALIZATION COMPLETE ===');
    } catch (e) {
      print('❌ Provider initialization error: $e');
      print('Stack trace: ${StackTrace.current}');
    } finally {
      _setLoading(false);
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Authentication
  Future<void> _checkAuthStatus() async {
    try {
      _isAuthenticated = _firebaseService.isAuthenticated;
      if (_isAuthenticated) {
        final user = _firebaseService.currentUser;
        _userData = {
          'id': user?.uid,
          'email': user?.email,
          'displayName': user?.displayName,
        };
        notifyListeners();
      }
    } catch (e) {
      print('Auth status check error: $e');
      _isAuthenticated = false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      print('AppProvider: Starting real data login for $email');
      _setLoading(true);
      
      // Only authenticate with real stored data (Firestore or local storage)
      final credential = await _firebaseService.signInWithEmailAndPassword(email, password);
      if (credential != null) {
        // Extract user info from mock credential or real credential
        final user = credential.user;
        String userId;
        String displayName;
        
        if (credential is MockUserCredential) {
          // For local/Firestore accounts, extract from stored data by email
          print('🔍 AppProvider: Getting profile for Firestore user: $email');
          final profile = await _firebaseService.getUserProfileByEmail(email);
          
          if (profile != null) {
            userId = profile.id;
            displayName = profile.name;
            
            // Store the complete profile data
            _userData = {
              'id': profile.id,
              'email': profile.email,
              'displayName': profile.name,
              'mobile': profile.mobile,
              'address': profile.address,
              'agentId': profile.agentId,
              'employmentStatus': profile.employmentStatus,
              'isAvailable': profile.isAvailable,
              'onlineStatus': profile.onlineStatus,
              'stats': profile.stats,
              'joiningDate': profile.joiningDate?.toIso8601String(),
              'lastLoginDate': profile.lastLoginDate?.toIso8601String(),
            };
            
            print('✅ AppProvider: Complete profile loaded: ${profile.name}');
            print('📊 User Details:');
            print('   ID: ${profile.id}');
            print('   Name: ${profile.name}');
            print('   Email: ${profile.email}');
            print('   Mobile: ${profile.mobile}');
            print('   Address: ${profile.address}');
            print('   Agent ID: ${profile.agentId}');
            print('   Stats: ${profile.stats}');
          } else {
            // Fallback if profile not found
            userId = 'unknown_id';
            displayName = email.split('@')[0];
            _userData = {
              'id': userId,
              'email': email,
              'displayName': displayName,
            };
            print('⚠️ AppProvider: Profile not found, using fallback data');
          }
        } else {
          // For real Firebase Auth
          userId = user?.uid ?? 'unknown_id';
          displayName = user?.displayName ?? email.split('@')[0];
          _userData = {
            'id': userId,
            'email': email,
            'displayName': displayName,
          };
        }
        
        _isAuthenticated = true;
        
        // Load all initial data after successful authentication
        print('🔄 AppProvider: Loading initial data after login...');
        await _loadInitialData();
        await _loadEarningsData();
        await _loadWalletData();
        
        _setLoading(false);
        notifyListeners();
        print('AppProvider: ✅ Login successful for real account: $displayName');
        return true;
      }
      
      // Login failed - no valid account found
      _setLoading(false);
      notifyListeners();
      print('AppProvider: ❌ Login failed - invalid credentials or account not found');
      return false;
    } catch (e) {
      _setLoading(false);
      notifyListeners();
      print('AppProvider: ❌ Login error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _firebaseService.signOut();
    } catch (e) {
      print('Logout error: $e');
    } finally {
      _isAuthenticated = false;
      _userData = null;
      _orders.clear();
      _newOrders.clear();
      _runningOrders.clear();
      _completedOrders.clear();
      _analytics.clear();
      _notifications.clear();
      _isRealtimeConnected = false;
      _agentEarnings = null;
      _earningTransactions.clear();
      _withdrawalRequests.clear();
      notifyListeners();
    }
  }

  // Earnings data loading methods
  Future<void> _loadAgentEarnings() async {
    try {
      final earnings = await _earningsService.getAgentEarnings();
      _agentEarnings = earnings;
      notifyListeners();
    } catch (e) {
      print('Error loading agent earnings: $e');
    }
  }

  Future<void> _loadEarningTransactions() async {
    try {
      final transactions = await _earningsService.getEarningTransactions();
      _earningTransactions = transactions;
      notifyListeners();
    } catch (e) {
      print('Error loading earning transactions: $e');
    }
  }

  Future<void> _loadWithdrawalRequests() async {
    try {
      final requests = await _earningsService.getWithdrawalRequests();
      _withdrawalRequests = requests;
      notifyListeners();
    } catch (e) {
      print('Error loading withdrawal requests: $e');
    }
  }

  // Public earnings methods
  Future<void> refreshEarnings() async {
    await _loadEarningsData();
  }

  Future<bool> requestWithdrawal({
    required double amount,
    required String paymentMethod,
    required Map<String, dynamic> paymentDetails,
    String? remarks,
  }) async {
    try {
      final success = await _earningsService.requestWithdrawal(
        amount: amount,
        paymentMethod: paymentMethod,
        paymentDetails: paymentDetails,
        remarks: remarks,
      );
      
      if (success) {
        await _loadEarningsData();
        await _notificationService.sendCustomNotification(
          title: 'Withdrawal Requested',
          message: 'Your withdrawal request of ₹$amount has been submitted',
        );
      }
      
      return success;
    } catch (e) {
      print('Error requesting withdrawal: $e');
      return false;
    }
  }

  Future<bool> addBonus(double amount, String description) async {
    try {
      final success = await _earningsService.addBonus(amount, description);
      if (success) {
        await _loadEarningsData();
      }
      return success;
    } catch (e) {
      print('Error adding bonus: $e');
      return false;
    }
  }



  // Data loading
  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadOrders(),
      _loadCompleteOrders(),
      _loadAnalytics(),
      _loadNotifications(),
    ]);
  }

  Future<void> _loadEarningsData() async {
    await Future.wait([
      _loadAgentEarnings(),
      _loadEarningTransactions(),
      _loadWithdrawalRequests(),
    ]);
  }

  Future<void> _loadWalletData() async {
    try {
      print('🔄 Loading wallet data...');
      final wallet = await _walletService.getWallet('current_agent');
      _agentWallet = wallet;
      
      final transactions = await _walletService.getTransactions('current_agent');
      _walletTransactions = transactions;
      
      notifyListeners();
      print('✅ Wallet data loaded successfully');
    } catch (e) {
      print('❌ Error loading wallet data: $e');
    }
  }

  Future<void> _loadOrders() async {
    try {
      _setLoading(true);
      // Use enhanced order service for real-time updates
      _enhancedOrderService.ordersStream.listen((orders) {
        _orders = orders;
        _categorizeOrders();
        notifyListeners();
      });
      
      // Load initial orders
      final orders = await _firebaseService.getOrders();
      _orders = orders;
      _categorizeOrders();
      notifyListeners();
    } catch (e) {
      print('Error loading orders: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadCompleteOrders() async {
    try {
      // Load completed orders directly from Firestore
      final completedOrders = await _firebaseService.getAllCompleteOrders();
      _completeOrders = completedOrders;
      
      // Sort by completion date (most recent first)
      _completeOrders.sort((a, b) => (b.completedAt ?? DateTime.now()).compareTo(a.completedAt ?? DateTime.now()));
      
      notifyListeners();
      
      // Also listen to real-time updates from enhanced service
      _enhancedOrderService.completedOrderStream.listen((completeOrder) {
        // Check if order already exists
        final existingIndex = _completeOrders.indexWhere((order) => order.orderId == completeOrder.orderId);
        if (existingIndex != -1) {
          // Update existing order
          _completeOrders[existingIndex] = completeOrder;
        } else {
          // Add new order
          _completeOrders.add(completeOrder);
        }
        
        // Re-sort after adding/updating
        _completeOrders.sort((a, b) => (b.completedAt ?? DateTime.now()).compareTo(a.completedAt ?? DateTime.now()));
        notifyListeners();
      });
    } catch (e) {
      print('Error loading complete orders: $e');
    }
  }

  Future<void> _loadAnalytics() async {
    try {
      final analytics = await _firebaseService.getAnalytics();
      _analytics = analytics;
      notifyListeners();
    } catch (e) {
      print('Error loading analytics: $e');
    }
  }

  Future<void> _loadNotifications() async {
    try {
      final notifications = await _firebaseService.getNotifications();
      _notifications = notifications;
      notifyListeners();
    } catch (e) {
      print('Error loading notifications: $e');
    }
  }

  // Public methods for UI
  Future<void> loadOrders() async {
    await _loadOrders();
  }

  Future<void> loadNotifications() async {
    await _loadNotifications();
  }

  Future<void> refreshData() async {
    await Future.wait([
      _loadOrders(),
      _loadCompleteOrders(),
      _loadAnalytics(),
      _loadNotifications(),
      _loadEarningsData(),
    ]);
  }

  Future<void> refreshAnalytics() async {
    await _loadAnalytics();
  }

  Future<void> refreshCompleteOrders() async {
    await _loadCompleteOrders();
  }

  // Order management
  void _categorizeOrders() {
    _newOrders = _orders.where((order) => order.status.toUpperCase() == 'NEW').toList();
    _runningOrders = _orders.where((order) => order.status.toUpperCase() == 'RUNNING').toList();
    _completedOrders = _orders.where((order) => order.status.toUpperCase() == 'COMPLETED').toList();
  }

  // Set up real-time order monitoring
  void _setupOrderMonitoring() {
    // Listen to order updates
    _orderManagementService.ordersStream.listen((orders) {
      _orders = orders;
      _categorizeOrders();
      notifyListeners();
    });
    
    // Listen to order status changes
    _orderManagementService.orderStatusStream.listen((order) {
      print('📱 Order status changed: ${order.id} -> ${order.status}');
      notifyListeners();
    });
  }

  // Set up real-time earnings monitoring
  void _setupEarningsMonitoring() {
    _earningsService.watchAgentEarnings().listen((earnings) {
      _agentEarnings = earnings;
      notifyListeners();
    });
  }

  Future<bool> updateOrderStatus(String orderId, String status, {String? notes}) async {
    try {
      await _firebaseService.updateOrderStatus(orderId, status, notes: notes);
      await _loadOrders(); // Refresh orders
      return true;
    } catch (e) {
      print('Error updating order status: $e');
      return false;
    }
  }

  // Enhanced Order Management Methods
  Future<bool> acceptOrder(String orderId) async {
    try {
      final success = await _enhancedOrderService.acceptOrder(orderId);
      if (success) {
        await _notificationService.sendCustomNotification(
          title: 'Order Accepted',
          message: 'Order #${orderId.substring(0, 8)} has been accepted',
          orderId: orderId,
        );
      }
      return success;
    } catch (e) {
      print('Error accepting order: $e');
      return false;
    }
  }

  Future<bool> rejectOrder(String orderId, {String? reason}) async {
    try {
      final success = await _orderManagementService.rejectOrder(orderId, reason: reason);
      if (success) {
        await _loadOrders();
        await _notificationService.sendCustomNotification(
          title: 'Order Rejected',
          message: 'Order #${orderId.substring(0, 8)} has been rejected',
          orderId: orderId,
        );
      }
      return success;
    } catch (e) {
      print('Error rejecting order: $e');
      return false;
    }
  }

  Future<bool> pickupOrder(String orderId) async {
    try {
      final success = await _enhancedOrderService.pickupOrder(orderId);
      return success;
    } catch (e) {
      print('Error picking up order: $e');
      return false;
    }
  }

  Future<bool> startDelivery(String orderId) async {
    try {
      final success = await _enhancedOrderService.startDelivery(orderId);
      return success;
    } catch (e) {
      print('Error starting delivery: $e');
      return false;
    }
  }

  Future<bool> completeOrder(String orderId, {String? deliveryNotes}) async {
    try {
      final success = await _enhancedOrderService.completeOrder(orderId);
      return success;
    } catch (e) {
      print('Error completing order: $e');
      return false;
    }
  }

  Future<bool> cancelOrder(String orderId, {String? reason}) async {
    try {
      final success = await _enhancedOrderService.cancelOrder(orderId);
      return success;
    } catch (e) {
      print('Error cancelling order: $e');
      return false;
    }
  }

  // Batch Operations
  Future<bool> acceptMultipleOrders(List<String> orderIds) async {
    try {
      final success = await _orderManagementService.acceptMultipleOrders(orderIds);
      if (success) {
        await _loadOrders();
        await _notificationService.sendCustomNotification(
          title: 'Multiple Orders Accepted',
          message: '${orderIds.length} orders have been accepted',
        );
      }
      return success;
    } catch (e) {
      print('Error accepting multiple orders: $e');
      return false;
    }
  }

  Future<bool> completeMultipleOrders(List<String> orderIds) async {
    try {
      final success = await _orderManagementService.completeMultipleOrders(orderIds);
      if (success) {
        await _loadOrders();
      }
      return success;
    } catch (e) {
      print('Error completing multiple orders: $e');
      return false;
    }
  }

  Future<bool> assignOrderToAgent(String orderId, String agentId) async {
    try {
      await _firebaseService.updateOrder(orderId, {'assignedAgentId': agentId});
      await _loadOrders(); // Refresh orders
      return true;
    } catch (e) {
      print('Error assigning order: $e');
      return false;
    }
  }

  // Get order by ID
  app_models.Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  // Get complete order by ID
  CompleteOrder? getCompleteOrderById(String orderId) {
    try {
      return _completeOrders.firstWhere((order) => order.orderId == orderId);
    } catch (e) {
      return null;
    }
  }





  // Notifications
  Future<bool> markNotificationAsRead(String notificationId) async {
    try {
      await _firebaseService.markNotificationAsRead(notificationId);
      final index = _notifications.indexWhere((n) => n['id'] == notificationId);
      if (index != -1) {
        _notifications[index]['read'] = true;
        notifyListeners();
      }
      return true;
    } catch (e) {
      print('Error marking notification as read: $e');
      return false;
    }
  }

  // Teja App Integration
  Future<List<app_models.Order>> getTejaAppOrders() async {
    try {
      return await _firebaseService.getTejaOrders();
    } catch (e) {
      print('Error getting Teja app orders: $e');
      return [];
    }
  }

  Future<bool> syncTejaAppOrder(String orderId) async {
    try {
      await _firebaseService.syncTejaOrderToMain(orderId);
      await _loadOrders(); // Refresh orders after sync
      return true;
    } catch (e) {
      print('Error syncing Teja app order: $e');
      return false;
    }
  }

  // Utility methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }



  // Wallet data loading methods
  // Set up real-time wallet monitoring
  void _setupWalletMonitoring() {
    try {
      // Monitor wallet changes
      _walletService.walletStream.listen((wallet) {
        _agentWallet = wallet;
        notifyListeners();
      });
      
      _walletService.transactionsStream.listen((transactions) {
        _walletTransactions = transactions;
        notifyListeners();
      });
    } catch (e) {
      print('Error setting up wallet monitoring: $e');
    }
  }

  // Public wallet methods
  Future<void> refreshWallet() async {
    await _loadWalletData();
  }

  Future<bool> creditWallet({
    required String orderId,
    required double amount,
    String description = 'Order Payment Credit',
  }) async {
    try {
      final success = await _walletService.creditWallet(
        'current_agent',
        5.0,
        'Order completion bonus',
        orderId: orderId,
      );
      
      if (success) {
        await _loadWalletData();
      }
      
      return success;
    } catch (e) {
      print('Error crediting wallet: $e');
      return false;
    }
  }

  @override
  void dispose() {
    _appInitService.dispose();
    super.dispose();
  }
} 