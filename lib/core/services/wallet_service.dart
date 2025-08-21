import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/wallet_transaction.dart';
import 'firebase_service.dart';

class WalletService {
  FirebaseFirestore? _firestore;
  FirebaseService? _firebaseService;
  
  // Stream controllers for real-time updates
  final StreamController<AgentWallet?> _walletController = StreamController<AgentWallet?>.broadcast();
  final StreamController<List<WalletTransaction>> _transactionsController = StreamController<List<WalletTransaction>>.broadcast();
  
  // Streams for UI updates
  Stream<AgentWallet?> get walletStream => _walletController.stream;
  Stream<List<WalletTransaction>> get transactionsStream => _transactionsController.stream;

  void setFirebaseService(FirebaseService firebaseService) {
    _firebaseService = firebaseService;
    _firestore = firebaseService.firestore;
  }

  Future<void> initialize(String agentId) async {
    try {
      print('🔄 Initializing WalletService for agent: $agentId');
      
      if (_firestore == null) {
        print('⚠️ Firestore not available, using demo mode');
        _initializeDemoWallet(agentId);
        return;
      }

      // Load initial wallet data
      await _loadWalletData(agentId);
      await _loadTransactions(agentId);
      
      // Set up real-time listeners
      _setupWalletListener(agentId);
      _setupTransactionsListener(agentId);
      
      print('✅ WalletService initialized successfully');
    } catch (e) {
      print('❌ Error initializing WalletService: $e');
      _initializeDemoWallet(agentId);
    }
  }

  Future<void> _loadWalletData(String agentId) async {
    try {
      final wallet = await getWallet(agentId);
      if (wallet != null) {
        _walletController.add(wallet);
      }
    } catch (e) {
      print('❌ Error loading wallet data: $e');
    }
  }

  Future<void> _loadTransactions(String agentId) async {
    try {
      final transactions = await getTransactions(agentId);
      _transactionsController.add(transactions);
    } catch (e) {
      print('❌ Error loading transactions: $e');
    }
  }

  Future<AgentWallet?> getWallet(String agentId) async {
    try {
      if (_firestore == null) {
        return _getDemoWallet(agentId);
      }

      final doc = await _firestore!
          .collection('agent_wallets')
          .doc(agentId)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        data['agentId'] = agentId;
        return AgentWallet.fromJson(data);
      } else {
        // Create new wallet if it doesn't exist
        return await _createNewWallet(agentId);
      }
    } catch (e) {
      print('❌ Error getting wallet: $e');
      return _getDemoWallet(agentId);
    }
  }

  Future<List<WalletTransaction>> getTransactions(String agentId) async {
    try {
      if (_firestore == null) {
        return _getDemoTransactions(agentId);
      }

      final querySnapshot = await _firestore!
          .collection('wallet_transactions')
          .where('agentId', isEqualTo: agentId)
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      return querySnapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return WalletTransaction.fromJson(data);
          })
          .toList();
    } catch (e) {
      print('❌ Error getting transactions: $e');
      return _getDemoTransactions(agentId);
    }
  }

  Future<bool> creditWallet(String agentId, double amount, String description, {String? orderId}) async {
    try {
      print('💰 Crediting wallet: $agentId with ₹$amount');
      
      if (_firestore == null) {
        print('⚠️ Firestore not available, using demo mode');
        return true;
      }

      final transaction = WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        agentId: agentId,
        type: 'credit',
        amount: amount,
        description: description,
        timestamp: DateTime.now(),
        orderId: orderId,
        status: 'completed',
      );

      // Add transaction to Firestore
      await _firestore!
          .collection('wallet_transactions')
          .doc(transaction.id)
          .set(transaction.toJson());

      // Update wallet balance
      await _updateWalletBalance(agentId, amount);

      print('✅ Wallet credited successfully');
      return true;
    } catch (e) {
      print('❌ Error crediting wallet: $e');
      return false;
    }
  }

  Future<bool> debitWallet(String agentId, double amount, String description) async {
    try {
      print('💸 Debiting wallet: $agentId with ₹$amount');
      
      if (_firestore == null) {
        print('⚠️ Firestore not available, using demo mode');
        return true;
      }

      final transaction = WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        agentId: agentId,
        type: 'debit',
        amount: amount,
        description: description,
        timestamp: DateTime.now(),
        status: 'completed',
      );

      // Add transaction to Firestore
      await _firestore!
          .collection('wallet_transactions')
          .doc(transaction.id)
          .set(transaction.toJson());

      // Update wallet balance
      await _updateWalletBalance(agentId, -amount);

      print('✅ Wallet debited successfully');
      return true;
    } catch (e) {
      print('❌ Error debiting wallet: $e');
      return false;
    }
  }

  Future<void> _updateWalletBalance(String agentId, double amountChange) async {
    try {
      final walletRef = _firestore!.collection('agent_wallets').doc(agentId);
      
      await _firestore!.runTransaction((transaction) async {
        final walletDoc = await transaction.get(walletRef);
        
        if (walletDoc.exists) {
          final currentBalance = (walletDoc.data()!['balance'] ?? 0.0).toDouble();
          final newBalance = currentBalance + amountChange;
          
          transaction.update(walletRef, {
            'balance': newBalance,
            'lastUpdated': FieldValue.serverTimestamp(),
            if (amountChange > 0) 'totalEarned': FieldValue.increment(amountChange),
          });
        } else {
          // Create new wallet
          transaction.set(walletRef, {
            'agentId': agentId,
            'balance': amountChange > 0 ? amountChange : 0.0,
            'totalEarned': amountChange > 0 ? amountChange : 0.0,
            'totalWithdrawn': 0.0,
            'lastUpdated': FieldValue.serverTimestamp(),
          });
        }
      });
    } catch (e) {
      print('❌ Error updating wallet balance: $e');
    }
  }

  Future<AgentWallet?> _createNewWallet(String agentId) async {
    try {
      final wallet = AgentWallet(
        agentId: agentId,
        balance: 0.0,
        totalEarned: 0.0,
        totalWithdrawn: 0.0,
        lastUpdated: DateTime.now(),
      );

      await _firestore!
          .collection('agent_wallets')
          .doc(agentId)
          .set(wallet.toJson());

      return wallet;
    } catch (e) {
      print('❌ Error creating new wallet: $e');
      return null;
    }
  }

  void _setupWalletListener(String agentId) {
    _firestore!
        .collection('agent_wallets')
        .doc(agentId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data()!;
        data['agentId'] = agentId;
        final wallet = AgentWallet.fromJson(data);
        _walletController.add(wallet);
      }
    });
  }

  void _setupTransactionsListener(String agentId) {
    _firestore!
        .collection('wallet_transactions')
        .where('agentId', isEqualTo: agentId)
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots()
        .listen((snapshot) {
      final transactions = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return WalletTransaction.fromJson(data);
          })
          .toList();
      _transactionsController.add(transactions);
    });
  }

  void _initializeDemoWallet(String agentId) {
    print('🎭 Initializing demo wallet for: $agentId');
    final demoWallet = _getDemoWallet(agentId);
    _walletController.add(demoWallet);
    
    final demoTransactions = _getDemoTransactions(agentId);
    _transactionsController.add(demoTransactions);
  }

  AgentWallet _getDemoWallet(String agentId) {
    return AgentWallet(
      agentId: agentId,
      balance: 1250.0,
      totalEarned: 2500.0,
      totalWithdrawn: 1250.0,
      lastUpdated: DateTime.now(),
    );
  }

  List<WalletTransaction> _getDemoTransactions(String agentId) {
    return [
      WalletTransaction(
        id: 'demo_1',
        agentId: agentId,
        type: 'credit',
        amount: 50.0,
        description: 'Order delivery completed',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        orderId: 'order_123',
        status: 'completed',
      ),
      WalletTransaction(
        id: 'demo_2',
        agentId: agentId,
        type: 'credit',
        amount: 75.0,
        description: 'Order delivery completed',
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        orderId: 'order_124',
        status: 'completed',
      ),
      WalletTransaction(
        id: 'demo_3',
        agentId: agentId,
        type: 'debit',
        amount: 200.0,
        description: 'Withdrawal to bank account',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        status: 'completed',
      ),
    ];
  }

  void dispose() {
    _walletController.close();
    _transactionsController.close();
  }
}
