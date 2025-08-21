import 'dart:async';
import 'package:flutter/material.dart';
import 'firebase_service.dart';
import 'order_service.dart';
import 'wallet_service.dart';
import 'notification_service.dart';

class AppInitializationService {
  static final AppInitializationService _instance = AppInitializationService._internal();
  factory AppInitializationService() => _instance;
  AppInitializationService._internal();

  final FirebaseService _firebaseService = FirebaseService();
  final OrderService _orderService = OrderService();
  final WalletService _walletService = WalletService();
  final NotificationService _notificationService = NotificationService();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Initialize all app services
  Future<void> initialize() async {
    if (_isInitialized) {
      print('⚠️ App services already initialized');
      return;
    }

    try {
      print('🚀 Initializing Daily Milk Agent App...');
      
      // 1. Initialize Firebase first
      print('1️⃣ Initializing Firebase...');
      await _firebaseService.initialize();
      
      // 2. Initialize notification service
      print('2️⃣ Initializing Notifications...');
      await _notificationService.initialize();
      _notificationService.setFirebaseService(_firebaseService);
      
      // 3. Initialize order service (will start listening to Teja orders)
      print('3️⃣ Initializing Order Service...');
      await _orderService.initialize();
      
      // 4. Initialize wallet service for current agent
      print('4️⃣ Initializing Wallet Service...');
      final agentId = await _getCurrentAgentId();
      if (agentId != null) {
        await _walletService.initialize(agentId);
      }
      
      // 5. Perform initial data sync
      print('5️⃣ Performing initial data sync...');
      await _performInitialSync();
      
      _isInitialized = true;
      print('✅ Daily Milk Agent App initialized successfully!');
      
    } catch (e) {
      print('❌ Error initializing app: $e');
      print('Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  /// Get current agent ID (you should implement this based on your auth system)
  Future<String?> _getCurrentAgentId() async {
    try {
      // For now, return a default agent ID
      // TODO: Implement proper agent ID retrieval from auth
      return 'current_agent';
    } catch (e) {
      print('Error getting current agent ID: $e');
      return null;
    }
  }

  /// Perform initial data synchronization
  Future<void> _performInitialSync() async {
    try {
      // Sync all Teja orders to agent collection (one-time)
      await _orderService.syncAllTejaOrders();
      
      // Create test wallet credit to verify system works
      final agentId = await _getCurrentAgentId();
      if (agentId != null) {
        // await _orderService.testWalletCredit(agentId); // Uncomment for testing
      }
      
      print('✅ Initial data sync completed');
    } catch (e) {
      print('❌ Error in initial sync: $e');
    }
  }

  /// Restart services (useful for debugging or reinitialization)
  Future<void> restart() async {
    try {
      print('🔄 Restarting app services...');
      
      // Dispose current services
      _orderService.dispose();
      _walletService.dispose();
      
      // Reset initialization flag
      _isInitialized = false;
      
      // Reinitialize
      await initialize();
      
      print('✅ App services restarted successfully');
    } catch (e) {
      print('❌ Error restarting services: $e');
    }
  }

  /// Show initialization status notification
  Future<void> showStatusNotification() async {
    try {
      if (_isInitialized) {
        await _notificationService.showNotification(
          title: '✅ Daily Milk Agent Ready',
          body: 'All systems initialized. You will receive notifications for new orders.',
        );
      } else {
        await _notificationService.showNotification(
          title: '⚠️ Service Initialization',
          body: 'App is still initializing. Please wait...',
        );
      }
    } catch (e) {
      print('Error showing status notification: $e');
    }
  }

  /// Credit wallet for testing purposes
  Future<void> testWalletCredit() async {
    try {
      final agentId = await _getCurrentAgentId();
      if (agentId != null) {
        await _orderService.testWalletCredit(agentId);
        await _notificationService.showNotification(
          title: '💰 Test Wallet Credit',
          body: '₹5 has been credited to your wallet for testing.',
        );
      }
    } catch (e) {
      print('Error in test wallet credit: $e');
    }
  }

  /// Get service instances
  FirebaseService get firebaseService => _firebaseService;
  OrderService get orderService => _orderService;
  WalletService get walletService => _walletService;
  NotificationService get notificationService => _notificationService;

  /// Dispose all services
  void dispose() {
    _orderService.dispose();
    _walletService.dispose();
    _notificationService.dispose();
    _isInitialized = false;
  }
}




