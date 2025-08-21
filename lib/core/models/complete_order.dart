import 'package:cloud_firestore/cloud_firestore.dart';

class CompleteOrder {
  final String id;
  final String orderId;
  final OrderInvoice invoice;
  final ShippingDetails shipping;
  final PaymentDetails payment;
  final List<CompleteOrderItem> items;
  final OrderCustomer customer;
  final OrderAgent agent;
  final OrderStatus orderStatus;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;
  final Map<String, dynamic>? metadata;

  CompleteOrder({
    required this.id,
    required this.orderId,
    required this.invoice,
    required this.shipping,
    required this.payment,
    required this.items,
    required this.customer,
    required this.agent,
    required this.orderStatus,
    required this.createdAt,
    this.updatedAt,
    this.completedAt,
    this.metadata,
  });

  factory CompleteOrder.fromJson(Map<String, dynamic> json) {
    return CompleteOrder(
      id: json['id'] ?? '',
      orderId: json['order_id'] ?? '',
      invoice: OrderInvoice.fromJson(json['invoice'] ?? {}),
      shipping: ShippingDetails.fromJson(json['shipping'] ?? {}),
      payment: PaymentDetails.fromJson(json['payment'] ?? {}),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => CompleteOrderItem.fromJson(item))
          .toList(),
      customer: OrderCustomer.fromJson(json['customer'] ?? {}),
      agent: OrderAgent.fromJson(json['agent'] ?? {}),
      orderStatus: OrderStatus.fromJson(json['order_status'] ?? {}),
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
      completedAt: _parseDateTime(json['completed_at']),
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'invoice': invoice.toJson(),
      'shipping': shipping.toJson(),
      'payment': payment.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'customer': customer.toJson(),
      'agent': agent.toJson(),
      'order_status': orderStatus.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'metadata': metadata,
    };
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}

class OrderInvoice {
  final String invoiceNumber;
  final String invoiceId;
  final DateTime invoiceDate;
  final double subtotal;
  final double taxAmount;
  final double discountAmount;
  final double deliveryCharge;
  final double totalAmount;
  final String currency;
  final List<InvoiceLineItem> lineItems;

  OrderInvoice({
    required this.invoiceNumber,
    required this.invoiceId,
    required this.invoiceDate,
    required this.subtotal,
    required this.taxAmount,
    required this.discountAmount,
    required this.deliveryCharge,
    required this.totalAmount,
    required this.currency,
    required this.lineItems,
  });

  factory OrderInvoice.fromJson(Map<String, dynamic> json) {
    return OrderInvoice(
      invoiceNumber: json['invoice_number'] ?? '',
      invoiceId: json['invoice_id'] ?? '',
      invoiceDate: CompleteOrder._parseDateTime(json['invoice_date']),
      subtotal: _parseDouble(json['subtotal']),
      taxAmount: _parseDouble(json['tax_amount']),
      discountAmount: _parseDouble(json['discount_amount']),
      deliveryCharge: _parseDouble(json['delivery_charge']),
      totalAmount: _parseDouble(json['total_amount']),
      currency: json['currency'] ?? 'INR',
      lineItems: (json['line_items'] as List<dynamic>? ?? [])
          .map((item) => InvoiceLineItem.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'invoice_number': invoiceNumber,
      'invoice_id': invoiceId,
      'invoice_date': invoiceDate.toIso8601String(),
      'subtotal': subtotal,
      'tax_amount': taxAmount,
      'discount_amount': discountAmount,
      'delivery_charge': deliveryCharge,
      'total_amount': totalAmount,
      'currency': currency,
      'line_items': lineItems.map((item) => item.toJson()).toList(),
    };
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class InvoiceLineItem {
  final String productId;
  final String productName;
  final String description;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final double taxRate;
  final double taxAmount;

  InvoiceLineItem({
    required this.productId,
    required this.productName,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.taxRate,
    required this.taxAmount,
  });

  factory InvoiceLineItem.fromJson(Map<String, dynamic> json) {
    return InvoiceLineItem(
      productId: json['product_id'] ?? '',
      productName: json['product_name'] ?? '',
      description: json['description'] ?? '',
      quantity: json['quantity'] ?? 0,
      unitPrice: OrderInvoice._parseDouble(json['unit_price']),
      totalPrice: OrderInvoice._parseDouble(json['total_price']),
      taxRate: OrderInvoice._parseDouble(json['tax_rate']),
      taxAmount: OrderInvoice._parseDouble(json['tax_amount']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'tax_rate': taxRate,
      'tax_amount': taxAmount,
    };
  }
}

class ShippingDetails {
  final String shippingId;
  final String shippingMethod;
  final String trackingNumber;
  final ShippingAddress fromAddress;
  final ShippingAddress toAddress;
  final DateTime estimatedDelivery;
  final DateTime? actualDelivery;
  final String status; // 'pending', 'shipped', 'in_transit', 'delivered'
  final List<ShippingEvent> events;
  final double weight;
  final Map<String, double> dimensions; // length, width, height
  final String notes;

  ShippingDetails({
    required this.shippingId,
    required this.shippingMethod,
    required this.trackingNumber,
    required this.fromAddress,
    required this.toAddress,
    required this.estimatedDelivery,
    this.actualDelivery,
    required this.status,
    required this.events,
    required this.weight,
    required this.dimensions,
    required this.notes,
  });

  factory ShippingDetails.fromJson(Map<String, dynamic> json) {
    return ShippingDetails(
      shippingId: json['shipping_id'] ?? '',
      shippingMethod: json['shipping_method'] ?? '',
      trackingNumber: json['tracking_number'] ?? '',
      fromAddress: ShippingAddress.fromJson(json['from_address'] ?? {}),
      toAddress: ShippingAddress.fromJson(json['to_address'] ?? {}),
      estimatedDelivery: CompleteOrder._parseDateTime(json['estimated_delivery']),
      actualDelivery: CompleteOrder._parseDateTime(json['actual_delivery']),
      status: json['status'] ?? 'pending',
      events: (json['events'] as List<dynamic>? ?? [])
          .map((event) => ShippingEvent.fromJson(event))
          .toList(),
      weight: OrderInvoice._parseDouble(json['weight']),
      dimensions: Map<String, double>.from(json['dimensions'] ?? {}),
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shipping_id': shippingId,
      'shipping_method': shippingMethod,
      'tracking_number': trackingNumber,
      'from_address': fromAddress.toJson(),
      'to_address': toAddress.toJson(),
      'estimated_delivery': estimatedDelivery.toIso8601String(),
      'actual_delivery': actualDelivery?.toIso8601String(),
      'status': status,
      'events': events.map((event) => event.toJson()).toList(),
      'weight': weight,
      'dimensions': dimensions,
      'notes': notes,
    };
  }
}

class ShippingAddress {
  final String name;
  final String company;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final String phone;
  final double? latitude;
  final double? longitude;

  ShippingAddress({
    required this.name,
    required this.company,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.phone,
    this.latitude,
    this.longitude,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    return ShippingAddress(
      name: json['name'] ?? '',
      company: json['company'] ?? '',
      addressLine1: json['address_line_1'] ?? '',
      addressLine2: json['address_line_2'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      postalCode: json['postal_code'] ?? '',
      country: json['country'] ?? '',
      phone: json['phone'] ?? '',
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'company': company,
      'address_line_1': addressLine1,
      'address_line_2': addressLine2,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'country': country,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class ShippingEvent {
  final String eventId;
  final DateTime timestamp;
  final String status;
  final String description;
  final String location;

  ShippingEvent({
    required this.eventId,
    required this.timestamp,
    required this.status,
    required this.description,
    required this.location,
  });

  factory ShippingEvent.fromJson(Map<String, dynamic> json) {
    return ShippingEvent(
      eventId: json['event_id'] ?? '',
      timestamp: CompleteOrder._parseDateTime(json['timestamp']),
      status: json['status'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'event_id': eventId,
      'timestamp': timestamp.toIso8601String(),
      'status': status,
      'description': description,
      'location': location,
    };
  }
}

class PaymentDetails {
  final String paymentId;
  final String transactionId;
  final String paymentMethod; // 'cash', 'card', 'upi', 'online'
  final String paymentStatus; // 'pending', 'processing', 'completed', 'failed', 'refunded'
  final double amount;
  final String currency;
  final DateTime paymentDate;
  final PaymentGateway? gateway;
  final Map<String, dynamic>? paymentMethodDetails;
  final String? refundId;
  final double? refundAmount;
  final DateTime? refundDate;

  PaymentDetails({
    required this.paymentId,
    required this.transactionId,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.amount,
    required this.currency,
    required this.paymentDate,
    this.gateway,
    this.paymentMethodDetails,
    this.refundId,
    this.refundAmount,
    this.refundDate,
  });

  factory PaymentDetails.fromJson(Map<String, dynamic> json) {
    return PaymentDetails(
      paymentId: json['payment_id'] ?? '',
      transactionId: json['transaction_id'] ?? '',
      paymentMethod: json['payment_method'] ?? '',
      paymentStatus: json['payment_status'] ?? '',
      amount: OrderInvoice._parseDouble(json['amount']),
      currency: json['currency'] ?? 'INR',
      paymentDate: CompleteOrder._parseDateTime(json['payment_date']),
      gateway: json['gateway'] != null ? PaymentGateway.fromJson(json['gateway']) : null,
      paymentMethodDetails: json['payment_method_details'],
      refundId: json['refund_id'],
      refundAmount: json['refund_amount']?.toDouble(),
      refundDate: CompleteOrder._parseDateTime(json['refund_date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'payment_id': paymentId,
      'transaction_id': transactionId,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'amount': amount,
      'currency': currency,
      'payment_date': paymentDate.toIso8601String(),
      'gateway': gateway?.toJson(),
      'payment_method_details': paymentMethodDetails,
      'refund_id': refundId,
      'refund_amount': refundAmount,
      'refund_date': refundDate?.toIso8601String(),
    };
  }
}

class PaymentGateway {
  final String gatewayName;
  final String gatewayTransactionId;
  final String gatewayStatus;
  final Map<String, dynamic>? gatewayResponse;

  PaymentGateway({
    required this.gatewayName,
    required this.gatewayTransactionId,
    required this.gatewayStatus,
    this.gatewayResponse,
  });

  factory PaymentGateway.fromJson(Map<String, dynamic> json) {
    return PaymentGateway(
      gatewayName: json['gateway_name'] ?? '',
      gatewayTransactionId: json['gateway_transaction_id'] ?? '',
      gatewayStatus: json['gateway_status'] ?? '',
      gatewayResponse: json['gateway_response'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gateway_name': gatewayName,
      'gateway_transaction_id': gatewayTransactionId,
      'gateway_status': gatewayStatus,
      'gateway_response': gatewayResponse,
    };
  }
}

class CompleteOrderItem {
  final String itemId;
  final String productId;
  final String productName;
  final String productSku;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? variant;
  final Map<String, dynamic>? attributes;

  CompleteOrderItem({
    required this.itemId,
    required this.productId,
    required this.productName,
    required this.productSku,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.variant,
    this.attributes,
  });

  factory CompleteOrderItem.fromJson(Map<String, dynamic> json) {
    return CompleteOrderItem(
      itemId: json['item_id'] ?? '',
      productId: json['product_id'] ?? '',
      productName: json['product_name'] ?? '',
      productSku: json['product_sku'] ?? '',
      quantity: json['quantity'] ?? 0,
      unitPrice: OrderInvoice._parseDouble(json['unit_price']),
      totalPrice: OrderInvoice._parseDouble(json['total_price']),
      variant: json['variant'],
      attributes: json['attributes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'product_id': productId,
      'product_name': productName,
      'product_sku': productSku,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'variant': variant,
      'attributes': attributes,
    };
  }
}

class OrderCustomer {
  final String customerId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final ShippingAddress customerAddress;

  OrderCustomer({
    required this.customerId,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.customerAddress,
  });

  factory OrderCustomer.fromJson(Map<String, dynamic> json) {
    return OrderCustomer(
      customerId: json['customer_id'] ?? '',
      customerName: json['customer_name'] ?? '',
      customerEmail: json['customer_email'] ?? '',
      customerPhone: json['customer_phone'] ?? '',
      customerAddress: ShippingAddress.fromJson(json['customer_address'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'customer_name': customerName,
      'customer_email': customerEmail,
      'customer_phone': customerPhone,
      'customer_address': customerAddress.toJson(),
    };
  }
}

class OrderAgent {
  final String agentId;
  final String agentName;
  final String agentPhone;
  final String agentEmail;
  final String vehicleNumber;
  final String vehicleType;

  OrderAgent({
    required this.agentId,
    required this.agentName,
    required this.agentPhone,
    required this.agentEmail,
    required this.vehicleNumber,
    required this.vehicleType,
  });

  factory OrderAgent.fromJson(Map<String, dynamic> json) {
    return OrderAgent(
      agentId: json['agent_id'] ?? '',
      agentName: json['agent_name'] ?? '',
      agentPhone: json['agent_phone'] ?? '',
      agentEmail: json['agent_email'] ?? '',
      vehicleNumber: json['vehicle_number'] ?? '',
      vehicleType: json['vehicle_type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'agent_id': agentId,
      'agent_name': agentName,
      'agent_phone': agentPhone,
      'agent_email': agentEmail,
      'vehicle_number': vehicleNumber,
      'vehicle_type': vehicleType,
    };
  }
}

class OrderStatus {
  final String currentStatus;
  final List<StatusHistory> statusHistory;
  final String? notes;
  final DateTime lastUpdated;

  OrderStatus({
    required this.currentStatus,
    required this.statusHistory,
    this.notes,
    required this.lastUpdated,
  });

  factory OrderStatus.fromJson(Map<String, dynamic> json) {
    return OrderStatus(
      currentStatus: json['current_status'] ?? '',
      statusHistory: (json['status_history'] as List<dynamic>? ?? [])
          .map((status) => StatusHistory.fromJson(status))
          .toList(),
      notes: json['notes'],
      lastUpdated: CompleteOrder._parseDateTime(json['last_updated']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_status': currentStatus,
      'status_history': statusHistory.map((status) => status.toJson()).toList(),
      'notes': notes,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }
}

class StatusHistory {
  final String status;
  final DateTime timestamp;
  final String? notes;
  final String? updatedBy;

  StatusHistory({
    required this.status,
    required this.timestamp,
    this.notes,
    this.updatedBy,
  });

  factory StatusHistory.fromJson(Map<String, dynamic> json) {
    return StatusHistory(
      status: json['status'] ?? '',
      timestamp: CompleteOrder._parseDateTime(json['timestamp']),
      notes: json['notes'],
      updatedBy: json['updated_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
      'updated_by': updatedBy,
    };
  }
}
