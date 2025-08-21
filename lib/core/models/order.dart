import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Order {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final double? customerLatitude;
  final double? customerLongitude;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryCharge;
  final double couponAmount;
  final double totalAmount;
  final String paymentMethod;
  final String transactionId;
  final String status;
  final DateTime orderDate;
  final DateTime? deliveryDate;
  final DateTime? completedAt;
  final String? deliveryNotes;
  final double? deliveryLatitude;
  final double? deliveryLongitude;
  final List<String> deliveryDates;
  final String? notes;
  final String? agentId;
  final String? agentName;

  Order({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    this.customerLatitude,
    this.customerLongitude,
    required this.items,
    required this.subtotal,
    required this.deliveryCharge,
    required this.couponAmount,
    required this.totalAmount,
    required this.paymentMethod,
    required this.transactionId,
    required this.status,
    required this.orderDate,
    this.deliveryDate,
    this.completedAt,
    this.deliveryNotes,
    this.deliveryLatitude,
    this.deliveryLongitude,
    required this.deliveryDates,
    this.notes,
    this.agentId,
    this.agentName,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? json['orderId'] ?? '',
      // Support both field name formats - Firebase vs sample data
      customerId: json['customerId'] ?? json['customer_id'] ?? json['userId'] ?? json['email'] ?? '',
      customerName: json['customerName'] ?? json['customer_name'] ?? json['username'] ?? 'Customer',
      customerPhone: json['customerPhone'] ?? json['customer_phone'] ?? json['phone'] ?? '',
      customerAddress: json['customerAddress'] ?? json['customer_address'] ?? json['deliveryAddress'] ?? '',
      customerLatitude: _parseDouble(json['customerLatitude']),
      customerLongitude: _parseDouble(json['customerLongitude']),
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item))
          .toList() ?? [],
      subtotal: _parseDouble(json['subtotal']),
      deliveryCharge: _parseDouble(json['deliveryCharge'] ?? json['delivery_charge'] ?? 0.0),
      couponAmount: _parseDouble(json['couponAmount'] ?? json['coupon_amount'] ?? 0.0),
      totalAmount: _parseDouble(json['totalAmount'] ?? json['total_amount'] ?? 0.0),
      paymentMethod: json['paymentMethod'] ?? json['payment_method'] ?? 'Cash',
      transactionId: json['transactionId'] ?? json['transaction_id'] ?? '',
      status: json['status'] ?? 'NEW',
      orderDate: _parseDateTime(json['orderDate'] ?? json['order_date'] ?? json['createdAt']),
      deliveryDate: _parseDateTime(json['deliveryDate'] ?? json['delivery_date']),
      completedAt: _parseDateTime(json['completedAt'] ?? json['completed_at']),
      deliveryNotes: json['deliveryNotes'] ?? json['delivery_notes'],
      deliveryLatitude: _parseDouble(json['deliveryLatitude'] ?? json['delivery_latitude']),
      deliveryLongitude: _parseDouble(json['deliveryLongitude'] ?? json['delivery_longitude']),
      deliveryDates: List<String>.from(json['deliveryDates'] ?? json['delivery_dates'] ?? []),
      notes: json['notes'],
      agentId: json['agentId'] ?? json['agent_id'] ?? json['assignedAgentId'],
      agentName: json['agentName'] ?? json['agent_name'] ?? json['deliveryBoyName'],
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
      'customer_id': customerId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_address': customerAddress,
      'customer_latitude': customerLatitude,
      'customer_longitude': customerLongitude,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'delivery_charge': deliveryCharge,
      'coupon_amount': couponAmount,
      'total_amount': totalAmount,
      'payment_method': paymentMethod,
      'transaction_id': transactionId,
      'status': status,
      'order_date': orderDate.toIso8601String(),
      'delivery_date': deliveryDate?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'delivery_notes': deliveryNotes,
      'delivery_latitude': deliveryLatitude,
      'delivery_longitude': deliveryLongitude,
      'delivery_dates': deliveryDates,
      'notes': notes,
      'agent_id': agentId,
      'agent_name': agentName,
    };
  }

  Order copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    double? customerLatitude,
    double? customerLongitude,
    List<OrderItem>? items,
    double? subtotal,
    double? deliveryCharge,
    double? couponAmount,
    double? totalAmount,
    String? paymentMethod,
    String? transactionId,
    String? status,
    DateTime? orderDate,
    DateTime? deliveryDate,
    DateTime? completedAt,
    String? deliveryNotes,
    double? deliveryLatitude,
    double? deliveryLongitude,
    List<String>? deliveryDates,
    String? notes,
    String? agentId,
    String? agentName,
  }) {
    return Order(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      customerLatitude: customerLatitude ?? this.customerLatitude,
      customerLongitude: customerLongitude ?? this.customerLongitude,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      couponAmount: couponAmount ?? this.couponAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionId: transactionId ?? this.transactionId,
      status: status ?? this.status,
      orderDate: orderDate ?? this.orderDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      completedAt: completedAt ?? this.completedAt,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
      deliveryLatitude: deliveryLatitude ?? this.deliveryLatitude,
      deliveryLongitude: deliveryLongitude ?? this.deliveryLongitude,
      deliveryDates: deliveryDates ?? this.deliveryDates,
      notes: notes ?? this.notes,
      agentId: agentId ?? this.agentId,
      agentName: agentName ?? this.agentName,
    );
  }

  Color getStatusColor() {
    switch (status.toUpperCase()) {
      case 'NEW':
        return Colors.orange;
      case 'RUNNING':
        return Colors.blue;
      case 'COMPLETED':
        return Colors.green;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText() {
    switch (status.toUpperCase()) {
      case 'NEW':
        return 'New Order';
      case 'RUNNING':
        return 'In Progress';
      case 'COMPLETED':
        return 'Completed';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }
}

class OrderItem {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  final double originalPrice;
  final String variation;
  final DateTime startDate;
  final int deliveryTime;
  final int quantity;
  final int totalDelivery;

  OrderItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.originalPrice,
    required this.variation,
    required this.startDate,
    required this.deliveryTime,
    required this.quantity,
    required this.totalDelivery,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] ?? '',
      name: json['name'] ?? json['product']?['description'] ?? '',
      imageUrl: json['image_url'] ?? json['imageUrl'] ?? '',
      price: _parseDouble(json['price']),
      originalPrice: _parseDouble(json['original_price'] ?? json['price']),
      variation: json['variation'] ?? json['product']?['category'] ?? '',
      startDate: _parseDateTime(json['start_date']),
      deliveryTime: json['delivery_time'] ?? json['deliveryTime'] ?? 0,
      quantity: _parseInt(json['quantity']),
      totalDelivery: json['total_delivery'] ?? json['totalDelivery'] ?? 0,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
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
      'name': name,
      'image_url': imageUrl,
      'price': price,
      'original_price': originalPrice,
      'variation': variation,
      'start_date': startDate.toIso8601String(),
      'delivery_time': deliveryTime,
      'quantity': quantity,
      'total_delivery': totalDelivery,
    };
  }

  double get totalPrice => price * quantity;
  double get discount => originalPrice - price;
  double get discountPercentage => originalPrice > 0 ? (discount / originalPrice) * 100 : 0;
} 