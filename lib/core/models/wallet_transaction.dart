import 'package:cloud_firestore/cloud_firestore.dart';

class WalletTransaction {
  final String id;
  final String agentId;
  final String type; // 'credit', 'debit', 'withdrawal'
  final double amount;
  final String description;
  final DateTime timestamp;
  final String? orderId;
  final String? status; // 'pending', 'completed', 'failed'
  final Map<String, dynamic>? metadata;

  WalletTransaction({
    required this.id,
    required this.agentId,
    required this.type,
    required this.amount,
    required this.description,
    required this.timestamp,
    this.orderId,
    this.status,
    this.metadata,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] ?? '',
      agentId: json['agentId'] ?? '',
      type: json['type'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      description: json['description'] ?? '',
      timestamp: json['timestamp']?.toDate() ?? DateTime.now(),
      orderId: json['orderId'],
      status: json['status'],
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'agentId': agentId,
      'type': type,
      'amount': amount,
      'description': description,
      'timestamp': timestamp,
      'orderId': orderId,
      'status': status,
      'metadata': metadata,
    };
  }

  WalletTransaction copyWith({
    String? id,
    String? agentId,
    String? type,
    double? amount,
    String? description,
    DateTime? timestamp,
    String? orderId,
    String? status,
    Map<String, dynamic>? metadata,
  }) {
    return WalletTransaction(
      id: id ?? this.id,
      agentId: agentId ?? this.agentId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      orderId: orderId ?? this.orderId,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }

  // Getter for transaction ID (for display purposes)
  String get transactionId => id;

  // Getter for formatted date
  String get formattedDate {
    return '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute}';
  }
}

class AgentWallet {
  final String agentId;
  final double balance;
  final double totalEarned;
  final double totalWithdrawn;
  final DateTime lastUpdated;
  final List<WalletTransaction> recentTransactions;

  AgentWallet({
    required this.agentId,
    required this.balance,
    required this.totalEarned,
    required this.totalWithdrawn,
    required this.lastUpdated,
    this.recentTransactions = const [],
  });

  factory AgentWallet.fromJson(Map<String, dynamic> json) {
    return AgentWallet(
      agentId: json['agentId'] ?? '',
      balance: (json['balance'] ?? 0.0).toDouble(),
      totalEarned: (json['totalEarned'] ?? 0.0).toDouble(),
      totalWithdrawn: (json['totalWithdrawn'] ?? 0.0).toDouble(),
      lastUpdated: json['lastUpdated']?.toDate() ?? DateTime.now(),
      recentTransactions: (json['recentTransactions'] as List<dynamic>?)
              ?.map((e) => WalletTransaction.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'agentId': agentId,
      'balance': balance,
      'totalEarned': totalEarned,
      'totalWithdrawn': totalWithdrawn,
      'lastUpdated': lastUpdated,
      'recentTransactions': recentTransactions.map((e) => e.toJson()).toList(),
    };
  }

  AgentWallet copyWith({
    String? agentId,
    double? balance,
    double? totalEarned,
    double? totalWithdrawn,
    DateTime? lastUpdated,
    List<WalletTransaction>? recentTransactions,
  }) {
    return AgentWallet(
      agentId: agentId ?? this.agentId,
      balance: balance ?? this.balance,
      totalEarned: totalEarned ?? this.totalEarned,
      totalWithdrawn: totalWithdrawn ?? this.totalWithdrawn,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      recentTransactions: recentTransactions ?? this.recentTransactions,
    );
  }
}
