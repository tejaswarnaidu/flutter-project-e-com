import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/agent_earnings.dart';
import '../models/order.dart' as app_models;
import 'firebase_service.dart';

class EarningsService {
  late final FirebaseService _firebaseService;
  
  // Collections
  static const String earningsCollection = 'agent_earnings';
  static const String transactionsCollection = 'earning_transactions';
  static const String withdrawalsCollection = 'withdrawal_requests';

  // Default commission rate (5% of order value)
  static const double defaultCommissionRate = 0.05;

  // Set dependencies
  void setFirebaseService(FirebaseService firebaseService) {
    _firebaseService = firebaseService;
  }

  Future<void> initialize() async {
    print('🔄 Initializing Earnings Service...');
    
    // Create initial earnings record if not exists
    await _createInitialEarningsRecord();
    
    print('✅ Earnings Service initialized successfully');
  }

  Future<void> _createInitialEarningsRecord() async {
    try {
      if (_firebaseService.firestore == null) return;

      // Check if earnings record exists for current agent
      final currentAgentId = _getCurrentAgentId();
      final existingRecord = await _firebaseService.firestore!
          .collection(earningsCollection)
          .doc(currentAgentId)
          .get();

      if (!existingRecord.exists) {
        final initialEarnings = AgentEarnings(
          id: currentAgentId,
          agentId: currentAgentId,
          agentName: 'Current Agent', // Replace with actual agent name
          totalEarnings: 0.0,
          todayEarnings: 0.0,
          weekEarnings: 0.0,
          monthEarnings: 0.0,
          availableBalance: 0.0,
          withdrawnAmount: 0.0,
          pendingAmount: 0.0,
          completedOrders: 0,
          todayOrders: 0,
          commissionRate: defaultCommissionRate,
          bonusAmount: 0.0,
          lastUpdated: DateTime.now(),
          transactions: [],
        );

        await _firebaseService.firestore!
            .collection(earningsCollection)
            .doc(currentAgentId)
            .set(initialEarnings.toJson());

        print('✅ Initial earnings record created for agent: $currentAgentId');
      }
    } catch (e) {
      print('❌ Error creating initial earnings record: $e');
    }
  }

  String _getCurrentAgentId() {
    // Replace with actual agent ID logic
    return _firebaseService.currentUser?.uid ?? 'current_agent';
  }

  // Calculate earnings for order completion
  Future<void> processOrderCompletion(app_models.Order order) async {
    try {
      print('💰 Processing earnings for order: ${order.id}');

      final currentAgentId = _getCurrentAgentId();
      final commission = order.totalAmount * defaultCommissionRate;
      
      // Create earning transaction
      final transaction = EarningTransaction(
        id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
        orderId: order.id,
        type: 'commission',
        amount: commission,
        status: 'completed',
        createdAt: DateTime.now(),
        description: 'Commission for order #${order.id.substring(0, 8)}',
        metadata: {
          'order_total': order.totalAmount,
          'commission_rate': defaultCommissionRate,
          'customer_name': order.customerName,
        },
      );

      // Add transaction to Firestore
      await _firebaseService.firestore!
          .collection(transactionsCollection)
          .doc(transaction.id)
          .set(transaction.toJson());

      // Update agent earnings
      await _updateAgentEarnings(currentAgentId, commission, transaction);

      // Store notification in Firestore for Teja app
      await _storeEarningsNotificationForTeja(order, commission);

      print('✅ Earnings processed: ₹$commission for order ${order.id}');
    } catch (e) {
      print('❌ Error processing order earnings: $e');
    }
  }

  Future<void> _updateAgentEarnings(String agentId, double commission, EarningTransaction transaction) async {
    try {
      final earningsRef = _firebaseService.firestore!
          .collection(earningsCollection)
          .doc(agentId);

      await _firebaseService.firestore!.runTransaction((txn) async {
        final earningsDoc = await txn.get(earningsRef);
        
        if (earningsDoc.exists) {
          final currentEarnings = AgentEarnings.fromJson(earningsDoc.data()!);
          
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final weekStart = today.subtract(Duration(days: today.weekday - 1));
          final monthStart = DateTime(now.year, now.month, 1);

          // Calculate new earnings
          final newTotalEarnings = currentEarnings.totalEarnings + commission;
          final newAvailableBalance = currentEarnings.availableBalance + commission;
          final newCompletedOrders = currentEarnings.completedOrders + 1;

          // Calculate today's earnings
          double newTodayEarnings = currentEarnings.todayEarnings;
          int newTodayOrders = currentEarnings.todayOrders;
          if (transaction.createdAt.isAfter(today)) {
            newTodayEarnings += commission;
            newTodayOrders += 1;
          }

          // Calculate week's earnings
          double newWeekEarnings = currentEarnings.weekEarnings;
          if (transaction.createdAt.isAfter(weekStart)) {
            newWeekEarnings += commission;
          }

          // Calculate month's earnings
          double newMonthEarnings = currentEarnings.monthEarnings;
          if (transaction.createdAt.isAfter(monthStart)) {
            newMonthEarnings += commission;
          }

          final updatedEarnings = AgentEarnings(
            id: currentEarnings.id,
            agentId: currentEarnings.agentId,
            agentName: currentEarnings.agentName,
            totalEarnings: newTotalEarnings,
            todayEarnings: newTodayEarnings,
            weekEarnings: newWeekEarnings,
            monthEarnings: newMonthEarnings,
            availableBalance: newAvailableBalance,
            withdrawnAmount: currentEarnings.withdrawnAmount,
            pendingAmount: currentEarnings.pendingAmount,
            completedOrders: newCompletedOrders,
            todayOrders: newTodayOrders,
            commissionRate: currentEarnings.commissionRate,
            bonusAmount: currentEarnings.bonusAmount,
            lastUpdated: DateTime.now(),
            transactions: [transaction, ...currentEarnings.transactions],
          );

          txn.set(earningsRef, updatedEarnings.toJson());
        }
      });
    } catch (e) {
      print('❌ Error updating agent earnings: $e');
      rethrow;
    }
  }

  Future<void> _storeEarningsNotificationForTeja(app_models.Order order, double commission) async {
    try {
      await _firebaseService.firestore?.collection('teja_earnings_notifications').add({
        'agent_id': _getCurrentAgentId(),
        'order_id': order.id,
        'commission_amount': commission,
        'order_total': order.totalAmount,
        'customer_name': order.customerName,
        'customer_phone': order.customerPhone,
        'message': 'Agent earned ₹$commission commission for completing order #${order.id.substring(0, 8)}',
        'status': 'DELIVERED',
        'delivered': false,
        'created_at': FieldValue.serverTimestamp(),
      });

      print('💰 Earnings notification stored for Teja app');
    } catch (e) {
      print('❌ Error storing earnings notification for Teja: $e');
    }
  }

  // Get agent earnings
  Future<AgentEarnings?> getAgentEarnings([String? agentId]) async {
    try {
      final targetAgentId = agentId ?? _getCurrentAgentId();
      
      final doc = await _firebaseService.firestore!
          .collection(earningsCollection)
          .doc(targetAgentId)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return AgentEarnings.fromJson(data);
      }
      return null;
    } catch (e) {
      print('❌ Error getting agent earnings: $e');
      return null;
    }
  }

  // Get earning transactions
  Future<List<EarningTransaction>> getEarningTransactions([String? agentId]) async {
    try {
      final targetAgentId = agentId ?? _getCurrentAgentId();
      
      final query = await _firebaseService.firestore!
          .collection(transactionsCollection)
          .where('order_id', isGreaterThan: '') // Filter by agent's orders
          .orderBy('created_at', descending: true)
          .limit(50)
          .get();

      return query.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EarningTransaction.fromJson(data);
      }).toList();
    } catch (e) {
      print('❌ Error getting earning transactions: $e');
      return [];
    }
  }

  // Request withdrawal
  Future<bool> requestWithdrawal({
    required double amount,
    required String paymentMethod,
    required Map<String, dynamic> paymentDetails,
    String? remarks,
  }) async {
    try {
      final currentAgentId = _getCurrentAgentId();
      
      // Check available balance
      final earnings = await getAgentEarnings();
      if (earnings == null || earnings.availableBalance < amount) {
        print('❌ Insufficient balance for withdrawal');
        return false;
      }

      // Create withdrawal request
      final withdrawalRequest = WithdrawalRequest(
        id: 'wd_${DateTime.now().millisecondsSinceEpoch}',
        agentId: currentAgentId,
        amount: amount,
        status: 'pending',
        paymentMethod: paymentMethod,
        paymentDetails: paymentDetails,
        requestedAt: DateTime.now(),
        remarks: remarks,
      );

      // Store withdrawal request
      await _firebaseService.firestore!
          .collection(withdrawalsCollection)
          .doc(withdrawalRequest.id)
          .set(withdrawalRequest.toJson());

      // Update agent earnings (move to pending)
      await _updateEarningsForWithdrawal(currentAgentId, amount);

      // Create notification for admin
      await _createAdminWithdrawalNotification(withdrawalRequest);

      print('✅ Withdrawal request created: ₹$amount');
      return true;
    } catch (e) {
      print('❌ Error requesting withdrawal: $e');
      return false;
    }
  }

  Future<void> _updateEarningsForWithdrawal(String agentId, double amount) async {
    try {
      final earningsRef = _firebaseService.firestore!
          .collection(earningsCollection)
          .doc(agentId);

      await _firebaseService.firestore!.runTransaction((txn) async {
        final earningsDoc = await txn.get(earningsRef);
        
        if (earningsDoc.exists) {
          final currentEarnings = AgentEarnings.fromJson(earningsDoc.data()!);
          
          final updatedEarnings = AgentEarnings(
            id: currentEarnings.id,
            agentId: currentEarnings.agentId,
            agentName: currentEarnings.agentName,
            totalEarnings: currentEarnings.totalEarnings,
            todayEarnings: currentEarnings.todayEarnings,
            weekEarnings: currentEarnings.weekEarnings,
            monthEarnings: currentEarnings.monthEarnings,
            availableBalance: currentEarnings.availableBalance - amount,
            withdrawnAmount: currentEarnings.withdrawnAmount,
            pendingAmount: currentEarnings.pendingAmount + amount,
            completedOrders: currentEarnings.completedOrders,
            todayOrders: currentEarnings.todayOrders,
            commissionRate: currentEarnings.commissionRate,
            bonusAmount: currentEarnings.bonusAmount,
            lastUpdated: DateTime.now(),
            transactions: currentEarnings.transactions,
          );

          txn.set(earningsRef, updatedEarnings.toJson());
        }
      });
    } catch (e) {
      print('❌ Error updating earnings for withdrawal: $e');
      rethrow;
    }
  }

  Future<void> _createAdminWithdrawalNotification(WithdrawalRequest request) async {
    try {
      await _firebaseService.firestore?.collection('admin_notifications').add({
        'type': 'WITHDRAWAL_REQUEST',
        'title': 'Withdrawal Request',
        'message': 'Agent ${request.agentId} requested withdrawal of ₹${request.amount}',
        'withdrawal_id': request.id,
        'amount': request.amount,
        'payment_method': request.paymentMethod,
        'read': false,
        'priority': 'high',
        'created_at': FieldValue.serverTimestamp(),
      });

      print('📢 Admin notification created for withdrawal request');
    } catch (e) {
      print('❌ Error creating admin withdrawal notification: $e');
    }
  }

  // Get withdrawal requests
  Future<List<WithdrawalRequest>> getWithdrawalRequests([String? agentId]) async {
    try {
      final targetAgentId = agentId ?? _getCurrentAgentId();
      
      final query = await _firebaseService.firestore!
          .collection(withdrawalsCollection)
          .where('agent_id', isEqualTo: targetAgentId)
          .orderBy('requested_at', descending: true)
          .get();

      return query.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return WithdrawalRequest.fromJson(data);
      }).toList();
    } catch (e) {
      print('❌ Error getting withdrawal requests: $e');
      return [];
    }
  }

  // Real-time earnings stream
  Stream<AgentEarnings?> watchAgentEarnings([String? agentId]) {
    final targetAgentId = agentId ?? _getCurrentAgentId();
    
    if (_firebaseService.firestore == null) {
      return Stream.value(null);
    }

    return _firebaseService.firestore!
        .collection(earningsCollection)
        .doc(targetAgentId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return AgentEarnings.fromJson(data);
      }
      return null;
    });
  }

  // Add bonus
  Future<bool> addBonus(double amount, String description) async {
    try {
      final currentAgentId = _getCurrentAgentId();
      
      // Create bonus transaction
      final transaction = EarningTransaction(
        id: 'bonus_${DateTime.now().millisecondsSinceEpoch}',
        orderId: 'BONUS',
        type: 'bonus',
        amount: amount,
        status: 'completed',
        createdAt: DateTime.now(),
        description: description,
      );

      // Add transaction to Firestore
      await _firebaseService.firestore!
          .collection(transactionsCollection)
          .doc(transaction.id)
          .set(transaction.toJson());

      // Update agent earnings
      await _updateAgentEarnings(currentAgentId, amount, transaction);

      print('✅ Bonus added: ₹$amount');
      return true;
    } catch (e) {
      print('❌ Error adding bonus: $e');
      return false;
    }
  }

  // Reset daily/weekly/monthly earnings (for scheduled jobs)
  Future<void> resetPeriodicalEarnings() async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final weekStart = today.subtract(Duration(days: today.weekday - 1));
      final monthStart = DateTime(now.year, now.month, 1);

      final query = await _firebaseService.firestore!
          .collection(earningsCollection)
          .get();

      for (final doc in query.docs) {
        final earnings = AgentEarnings.fromJson(doc.data());
        
        // Reset daily earnings at midnight
        double newTodayEarnings = earnings.todayEarnings;
        int newTodayOrders = earnings.todayOrders;
        if (earnings.lastUpdated.isBefore(today)) {
          newTodayEarnings = 0.0;
          newTodayOrders = 0;
        }

        // Reset weekly earnings on Monday
        double newWeekEarnings = earnings.weekEarnings;
        if (earnings.lastUpdated.isBefore(weekStart)) {
          newWeekEarnings = 0.0;
        }

        // Reset monthly earnings on 1st
        double newMonthEarnings = earnings.monthEarnings;
        if (earnings.lastUpdated.isBefore(monthStart)) {
          newMonthEarnings = 0.0;
        }

        // Update if needed
        if (newTodayEarnings != earnings.todayEarnings || 
            newWeekEarnings != earnings.weekEarnings || 
            newMonthEarnings != earnings.monthEarnings) {
          
          final updatedEarnings = AgentEarnings(
            id: earnings.id,
            agentId: earnings.agentId,
            agentName: earnings.agentName,
            totalEarnings: earnings.totalEarnings,
            todayEarnings: newTodayEarnings,
            weekEarnings: newWeekEarnings,
            monthEarnings: newMonthEarnings,
            availableBalance: earnings.availableBalance,
            withdrawnAmount: earnings.withdrawnAmount,
            pendingAmount: earnings.pendingAmount,
            completedOrders: earnings.completedOrders,
            todayOrders: newTodayOrders,
            commissionRate: earnings.commissionRate,
            bonusAmount: earnings.bonusAmount,
            lastUpdated: DateTime.now(),
            transactions: earnings.transactions,
          );

          await _firebaseService.firestore!
              .collection(earningsCollection)
              .doc(doc.id)
              .set(updatedEarnings.toJson());
        }
      }

      print('✅ Periodical earnings reset completed');
    } catch (e) {
      print('❌ Error resetting periodical earnings: $e');
    }
  }

  void dispose() {
    // Cleanup if needed
  }
}

