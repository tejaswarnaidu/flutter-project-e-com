import 'package:flutter/material.dart';

class OrderDetailsPage extends StatelessWidget {
  final String orderId;
  final double subtotal;
  final double deliveryCharge;
  final double couponAmount;
  final double totalAmount;
  final String paymentMethod;
  final String transactionId;
  final String address;

  final List<OrderItem> items;
  final List<String> deliveryDates;

  const OrderDetailsPage({
    super.key,
    required this.orderId,
    required this.subtotal,
    required this.deliveryCharge,
    required this.couponAmount,
    required this.totalAmount,
    required this.paymentMethod,
    required this.transactionId,
    required this.address,
    required this.items,
    required this.deliveryDates,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Orders'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.red,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Products',
            style: TextStyle(
              fontSize: 18,
              color: Colors.red.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...items.map((item) => _buildProductCard(item)).toList(),
          const SizedBox(height: 20),
          Text(
            'Delivery Dates',
            style: TextStyle(
              fontSize: 18,
              color: Colors.red.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: deliveryDates.map((date) => _buildDateChip(date)).toList(),
          ),
          const SizedBox(height: 20),
          _buildOrderItemInfoCard(items.first),
          const SizedBox(height: 20),
          _buildOrderSummaryCard(),
          const SizedBox(height: 20),
          Text(
            'Address',
            style: TextStyle(
              fontSize: 18,
              color: Colors.red.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(address),
        ],
      ),
    );
  }

  Widget _buildProductCard(OrderItem item) {
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: Colors.pink.shade300)),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Image.network(
          item.imageUrl,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        ),
        title: Text(item.name),
      ),
    );
  }

  Widget _buildDateChip(String date) {
    return Chip(
      label: Text(date),
      backgroundColor: Colors.red.shade100,
    );
  }

  Widget _buildOrderItemInfoCard(OrderItem item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Price: ₹${item.price}  (Original ₹${item.originalPrice})',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 6),
            Text('Variation: ${item.variation}'),
            Text('Start Date: ${item.startDate}'),
            Text('Delivery Time: ${item.deliveryTime}'),
            Text('Quantity: ${item.quantity}'),
            Text('Total Delivery: ${item.totalDelivery}'),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryRow('Subtotal', subtotal),
            _buildSummaryRow('Delivery Charge', deliveryCharge),
            _buildSummaryRow('Coupon Amount', couponAmount),
            const Divider(),
            _buildSummaryRow('Total', totalAmount, isBold: true),
            const SizedBox(height: 12),
            Text('Payment Method: $paymentMethod'),
            Text('Transaction ID: $transactionId'),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: isBold
                  ? const TextStyle(fontWeight: FontWeight.bold)
                  : null),
          Text('₹$amount',
              style: isBold
                  ? const TextStyle(fontWeight: FontWeight.bold)
                  : null),
        ],
      ),
    );
  }
}

class OrderItem {
  final String name;
  final String imageUrl;
  final double price;
  final double originalPrice;
  final String variation;
  final String startDate;
  final int deliveryTime;
  final int quantity;
  final int totalDelivery;

  OrderItem({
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
}
