import 'package:cloud_firestore/cloud_firestore.dart';

class AgentEarnings {
  final String id;
  final String agentId;
  final String agentName;
  final double totalEarnings;
  final double todayEarnings;
  final double weekEarnings;
  final double monthEarnings;
  final double availableBalance;
  final double withdrawnAmount;
  final double pendingAmount;
  final int completedOrders;
  final int todayOrders;
  final double commissionRate;
  final double bonusAmount;
  final DateTime lastUpdated;
  final List<EarningTransaction> transactions;

  AgentEarnings({
    required this.id,
    required this.agentId,
    required this.agentName,
    required this.totalEarnings,
    required this.todayEarnings,
    required this.weekEarnings,
    required this.monthEarnings,
    required this.availableBalance,
    required this.withdrawnAmount,
    required this.pendingAmount,
    required this.completedOrders,
    required this.todayOrders,
    required this.commissionRate,
    required this.bonusAmount,
    required this.lastUpdated,
    required this.transactions,
  });

  factory AgentEarnings.fromJson(Map<String, dynamic> json) {
    return AgentEarnings(
      id: json['id'] ?? '',
      agentId: json['agent_id'] ?? '',
      agentName: json['agent_name'] ?? '',
      totalEarnings: _parseDouble(json['total_earnings']),
      todayEarnings: _parseDouble(json['today_earnings']),
      weekEarnings: _parseDouble(json['week_earnings']),
      monthEarnings: _parseDouble(json['month_earnings']),
      availableBalance: _parseDouble(json['available_balance']),
      withdrawnAmount: _parseDouble(json['withdrawn_amount']),
      pendingAmount: _parseDouble(json['pending_amount']),
      completedOrders: json['completed_orders'] ?? 0,
      todayOrders: json['today_orders'] ?? 0,
      commissionRate: _parseDouble(json['commission_rate']),
      bonusAmount: _parseDouble(json['bonus_amount']),
      lastUpdated: _parseDateTime(json['last_updated']),
      transactions: (json['transactions'] as List<dynamic>? ?? [])
          .map((item) => EarningTransaction.fromJson(item))
          .toList(),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'agent_id': agentId,
      'agent_name': agentName,
      'total_earnings': totalEarnings,
      'today_earnings': todayEarnings,
      'week_earnings': weekEarnings,
      'month_earnings': monthEarnings,
      'available_balance': availableBalance,
      'withdrawn_amount': withdrawnAmount,
      'pending_amount': pendingAmount,
      'completed_orders': completedOrders,
      'today_orders': todayOrders,
      'commission_rate': commissionRate,
      'bonus_amount': bonusAmount,
      'last_updated': lastUpdated.toIso8601String(),
      'transactions': transactions.map((t) => t.toJson()).toList(),
    };
  }
}

class EarningTransaction {
  final String id;
  final String orderId;
  final String type; // 'commission', 'bonus', 'withdrawal', 'adjustment'
  final double amount;
  final String status; // 'completed', 'pending', 'cancelled'
  final DateTime createdAt;
  final String? description;
  final Map<String, dynamic>? metadata;

  EarningTransaction({
    required this.id,
    required this.orderId,
    required this.type,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.description,
    this.metadata,
  });

  factory EarningTransaction.fromJson(Map<String, dynamic> json) {
    return EarningTransaction(
      id: json['id'] ?? '',
      orderId: json['order_id'] ?? '',
      type: json['type'] ?? '',
      amount: AgentEarnings._parseDouble(json['amount']),
      status: json['status'] ?? '',
      createdAt: AgentEarnings._parseDateTime(json['created_at']),
      description: json['description'],
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'type': type,
      'amount': amount,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'description': description,
      'metadata': metadata,
    };
  }
}

class WithdrawalRequest {
  final String id;
  final String agentId;
  final double amount;
  final String status; // 'pending', 'approved', 'rejected', 'processed'
  final String paymentMethod; // 'bank_transfer', 'upi', 'cash'
  final Map<String, dynamic> paymentDetails;
  final DateTime requestedAt;
  final DateTime? processedAt;
  final String? remarks;
  final String? adminId;

  WithdrawalRequest({
    required this.id,
    required this.agentId,
    required this.amount,
    required this.status,
    required this.paymentMethod,
    required this.paymentDetails,
    required this.requestedAt,
    this.processedAt,
    this.remarks,
    this.adminId,
  });

  factory WithdrawalRequest.fromJson(Map<String, dynamic> json) {
    return WithdrawalRequest(
      id: json['id'] ?? '',
      agentId: json['agent_id'] ?? '',
      amount: AgentEarnings._parseDouble(json['amount']),
      status: json['status'] ?? '',
      paymentMethod: json['payment_method'] ?? '',
      paymentDetails: json['payment_details'] ?? {},
      requestedAt: AgentEarnings._parseDateTime(json['requested_at']),
      processedAt: AgentEarnings._parseDateTime(json['processed_at']),
      remarks: json['remarks'],
      adminId: json['admin_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'agent_id': agentId,
      'amount': amount,
      'status': status,
      'payment_method': paymentMethod,
      'payment_details': paymentDetails,
      'requested_at': requestedAt.toIso8601String(),
      'processed_at': processedAt?.toIso8601String(),
      'remarks': remarks,
      'admin_id': adminId,
    };
  }
}

