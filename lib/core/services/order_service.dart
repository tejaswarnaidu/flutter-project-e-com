import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/order.dart' as app_models;
import '../models/wallet_transaction.dart';
import 'notification_service.dart';
import 'firebase_service.dart';

class OrderService {
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;
  OrderService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();
  final FirebaseService _firebaseService = FirebaseService();
  
  // Collections
  static const String tejaOrdersCollection = 'orders'; // Main Teja orders collection
  static const String agentOrdersCollection = 'agent_orders'; // Agent-processed orders
  static const String walletTransactionsCollection = 'wallet_transactions';
  static const String agentWalletsCollection = 'agent_wallets';
  static const String orderNotificationsCollection = 'order_notifications';

  // Constants
  static const double orderPaymentAmount = 5.0; // ₹5 per order
  
  StreamSubscription<QuerySnapshot>? _orderSubscription;
  final StreamController<List<app_models.Order>> _ordersController = StreamController<List<app_models.Order>>.broadcast();
  final StreamController<List<WalletTransaction>> _walletController = StreamController<List<WalletTransaction>>.broadcast();
  
  Stream<List<app_models.Order>> get ordersStream => _ordersController.stream;
  Stream<List<WalletTransaction>> get walletTransactionsStream => _walletController.stream;

  /// Initialize order monitoring service
  Future<void> initialize() async {
    try {
      print('🚀 OrderService: Initializing...');
      
      // Initialize notification service
      await _notificationService.initialize();
      
      // Start listening to new orders from Teja application
      _startOrderListener();
      
      print('✅ OrderService: Initialized successfully');
    } catch (e) {
      print('❌ OrderService initialization error: $e');
    }
  }

  /// Start listening to new orders from Teja Firestore
  void _startOrderListener() {
    try {
      print('🎧 Starting order listener for Teja orders...');
      
      _orderSubscription = _firestore
          .collection(tejaOrdersCollection)
          .where('status', isEqualTo: 'NEW') // Only listen for new orders
          .snapshots()
          .listen(
            (snapshot) async {
              print('📦 Received ${snapshot.docs.length} new orders from Teja');
              
              for (final change in snapshot.docChanges) {
                if (change.type == DocumentChangeType.added) {
                  final orderData = change.doc.data() as Map<String, dynamic>;
                  orderData['id'] = change.doc.id;
                  
                  final order = app_models.Order.fromJson(orderData);
                  await _processNewOrder(order);
                }
              }
              
              // Emit updated orders list
              await _emitOrdersList();
            },
            onError: (error) {
              print('❌ Order listener error: $error');
            },
          );
          
      print('✅ Order listener started successfully');
    } catch (e) {
      print('❌ Error starting order listener: $e');
    }
  }

  /// Process a new order from Teja application
  Future<void> _processNewOrder(app_models.Order order) async {
    try {
      print('🔄 Processing new order: ${order.id}');
      
      // 1. Copy order to agent orders collection
      await _copyOrderToAgentCollection(order);
      
      // 2. Send push notification to agents
      await _sendOrderNotification(order);
      
      // 3. Credit wallet for assigned agent (if any)
      if (order.agentId != null && order.agentId!.isNotEmpty) {
        await _creditAgentWallet(order.agentId!, order.id, orderPaymentAmount);
      }
      
      print('✅ Order processed successfully: ${order.id}');
    } catch (e) {
      print('❌ Error processing new order ${order.id}: $e');
    }
  }

  /// Copy order from Teja collection to agent collection
  Future<void> _copyOrderToAgentCollection(app_models.Order order) async {
    try {
      final agentOrderData = order.toJson();
      agentOrderData['sourceCollection'] = tejaOrdersCollection;
      agentOrderData['processedAt'] = FieldValue.serverTimestamp();
      agentOrderData['agentStatus'] = 'NEW'; // Separate status for agent tracking
      
      await _firestore
          .collection(agentOrdersCollection)
          .doc(order.id)
          .set(agentOrderData);
          
      print('📋 Order copied to agent collection: ${order.id}');
    } catch (e) {
      print('❌ Error copying order to agent collection: $e');
      rethrow;
    }
  }

  /// Send push notification for new order
  Future<void> _sendOrderNotification(app_models.Order order) async {
    try {
      final title = 'New Order Received!';
      final body = 'Order #${order.id.substring(0, 8)} - ₹${order.totalAmount.toStringAsFixed(2)}';
      
      // Send local notification
      await _notificationService.showNotification(
        title: title,
        body: body,
        payload: order.id,
      );
      
      // Store notification in Firestore for history
      await _storeNotificationRecord(order, title, body);
      
      print('🔔 Notification sent for order: ${order.id}');
    } catch (e) {
      print('❌ Error sending notification: $e');
    }
  }

  /// Store notification record in Firestore
  Future<void> _storeNotificationRecord(app_models.Order order, String title, String body) async {
    try {
      await _firestore
          .collection(orderNotificationsCollection)
          .add({
        'orderId': order.id,
        'agentId': order.agentId,
        'title': title,
        'body': body,
        'type': 'NEW_ORDER',
        'status': 'SENT',
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
    } catch (e) {
      print('❌ Error storing notification record: $e');
    }
  }

  /// Credit agent wallet for order
  Future<void> _creditAgentWallet(String agentId, String orderId, double amount) async {
    try {
      print('💰 Crediting ₹$amount to agent $agentId for order $orderId');
      
      // Create wallet transaction
      final transaction = WalletTransaction(
        id: _generateTransactionId(),
        agentId: agentId,
        orderId: orderId,
        amount: amount,
        type: 'order_payment',
        description: 'Order Payment Credit',
        timestamp: DateTime.now(),
        status: 'completed',
        metadata: {
          'orderAmount': amount,
          'source': 'teja_order',
        },
      );
      
      // Use Firestore transaction to ensure atomic updates
      await _firestore.runTransaction((firestoreTransaction) async {
        // 1. Add transaction record
        final transactionRef = _firestore
            .collection(walletTransactionsCollection)
            .doc(transaction.id);
        firestoreTransaction.set(transactionRef, transaction.toJson());
        
        // 2. Update agent wallet
        final walletRef = _firestore
            .collection(agentWalletsCollection)
            .doc(agentId);
            
        final walletDoc = await firestoreTransaction.get(walletRef);
        
        if (walletDoc.exists) {
          // Update existing wallet
          final currentWallet = AgentWallet.fromJson(walletDoc.data()!);
          final updatedWallet = AgentWallet(
            agentId: agentId,
            balance: currentWallet.balance + amount,
            totalEarned: currentWallet.totalEarned + amount,
            totalWithdrawn: currentWallet.totalWithdrawn,
            lastUpdated: DateTime.now(),
          );
          firestoreTransaction.update(walletRef, updatedWallet.toJson());
        } else {
          // Create new wallet
          final newWallet = AgentWallet(
            agentId: agentId,
            balance: amount,
            totalEarned: amount,
            totalWithdrawn: 0.0,
            lastUpdated: DateTime.now(),
          );
          firestoreTransaction.set(walletRef, newWallet.toJson());
        }
      });
      
      print('✅ Wallet credited successfully: ₹$amount to $agentId');
      
      // Emit updated wallet transactions
      await _emitWalletTransactions(agentId);
      
    } catch (e) {
      print('❌ Error crediting agent wallet: $e');
      rethrow;
    }
  }

  /// Generate unique transaction ID
  String _generateTransactionId() {
    return 'TXN_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecond}';
  }

  /// Get all orders from Teja application
  Future<List<app_models.Order>> fetchTejaOrders() async {
    try {
      print('📥 Fetching orders from Teja application...');
      
      final snapshot = await _firestore
          .collection(tejaOrdersCollection)
          .orderBy('createdAt', descending: true)
          .limit(100) // Limit to recent 100 orders
          .get();
      
      final orders = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return app_models.Order.fromJson(data);
      }).toList();
      
      print('✅ Fetched ${orders.length} orders from Teja');
      return orders;
    } catch (e) {
      print('❌ Error fetching Teja orders: $e');
      return [];
    }
  }

  /// Get agent's processed orders
  Future<List<app_models.Order>> getAgentOrders({String? status}) async {
    try {
      Query query = _firestore.collection(agentOrdersCollection);
      
      if (status != null) {
        query = query.where('status', isEqualTo: status);
      }
      
      query = query.orderBy('processedAt', descending: true);
      
      final snapshot = await query.get();
      
      final orders = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return app_models.Order.fromJson(data);
      }).toList();
      
      return orders;
    } catch (e) {
      print('❌ Error fetching agent orders: $e');
      return [];
    }
  }

  /// Get agent wallet balance and transactions
  Future<AgentWallet?> getAgentWallet(String agentId) async {
    try {
      final doc = await _firestore
          .collection(agentWalletsCollection)
          .doc(agentId)
          .get();
      
      if (doc.exists) {
        return AgentWallet.fromJson(doc.data()!);
      }
      
      // Return empty wallet if not found
      return AgentWallet(
        agentId: agentId,
        balance: 0.0,
        totalEarned: 0.0,
        totalWithdrawn: 0.0,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      print('❌ Error fetching agent wallet: $e');
      return null;
    }
  }

  /// Get agent wallet transactions
  Future<List<WalletTransaction>> getWalletTransactions(String agentId) async {
    try {
      final snapshot = await _firestore
          .collection(walletTransactionsCollection)
          .where('agentId', isEqualTo: agentId)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return WalletTransaction.fromJson(data);
      }).toList();
    } catch (e) {
      print('❌ Error fetching wallet transactions: $e');
      return [];
    }
  }

  /// Update order status
  Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      print('🔄 Updating order $orderId status to $status');
      
      // Update in both collections
      final batch = _firestore.batch();
      
      // Update in Teja orders collection
      final tejaOrderRef = _firestore.collection(tejaOrdersCollection).doc(orderId);
      batch.update(tejaOrderRef, {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      // Update in agent orders collection
      final agentOrderRef = _firestore.collection(agentOrdersCollection).doc(orderId);
      batch.update(agentOrderRef, {
        'status': status,
        'agentStatus': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      await batch.commit();
      
      print('✅ Order status updated successfully');
      return true;
    } catch (e) {
      print('❌ Error updating order status: $e');
      return false;
    }
  }

  /// Emit updated orders list
  Future<void> _emitOrdersList() async {
    try {
      final orders = await getAgentOrders();
      _ordersController.add(orders);
    } catch (e) {
      print('❌ Error emitting orders list: $e');
    }
  }

  /// Emit updated wallet transactions
  Future<void> _emitWalletTransactions(String agentId) async {
    try {
      final transactions = await getWalletTransactions(agentId);
      _walletController.add(transactions);
    } catch (e) {
      print('❌ Error emitting wallet transactions: $e');
    }
  }

  /// Sync all Teja orders to agent collection (one-time sync)
  Future<void> syncAllTejaOrders() async {
    try {
      print('🔄 Starting full sync of Teja orders...');
      
      final orders = await fetchTejaOrders();
      
      for (final order in orders) {
        await _copyOrderToAgentCollection(order);
        
        // Credit wallet for orders with assigned agents
        if (order.agentId != null && order.agentId!.isNotEmpty) {
          // Check if transaction already exists
          final existingTransactions = await _firestore
              .collection(walletTransactionsCollection)
              .where('orderId', isEqualTo: order.id)
              .where('agentId', isEqualTo: order.agentId!)
              .get();
          
          if (existingTransactions.docs.isEmpty) {
            await _creditAgentWallet(order.agentId!, order.id, orderPaymentAmount);
          }
        }
      }
      
      print('✅ Full sync completed for ${orders.length} orders');
    } catch (e) {
      print('❌ Error in full sync: $e');
    }
  }

  /// Test wallet credit (for testing purposes)
  Future<void> testWalletCredit(String agentId) async {
    try {
      final testOrderId = 'TEST_ORDER_${DateTime.now().millisecondsSinceEpoch}';
      await _creditAgentWallet(agentId, testOrderId, orderPaymentAmount);
      print('✅ Test wallet credit completed');
    } catch (e) {
      print('❌ Error in test wallet credit: $e');
    }
  }

  /// Dispose resources
  void dispose() {
    _orderSubscription?.cancel();
    _ordersController.close();
    _walletController.close();
  }
}
