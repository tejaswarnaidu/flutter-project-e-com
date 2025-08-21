import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../../core/models/order.dart';
import '../../core/constants.dart';
import '../../core/providers/app_provider.dart';

class OrderDetailPage extends StatelessWidget {
  final Order order;

  const OrderDetailPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order.id.substring(0, 8)}'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _openMaps(context),
            icon: const Icon(Icons.directions),
            tooltip: 'Navigate to Customer',
          ),
          IconButton(
            onPressed: () => _callCustomer(),
            icon: const Icon(Icons.phone),
            tooltip: 'Call Customer',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.status.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '₹${order.totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Total Amount',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Customer Details Section
            _buildSection(
              'Customer Details',
              Icons.person,
              [
                _buildDetailRow('Name', order.customerName, Icons.person),
                _buildDetailRow('Phone', order.customerPhone, Icons.phone),
                _buildDetailRow('Email', order.customerId, Icons.email),
                _buildDetailRow('Address', order.customerAddress, Icons.location_on),
              ],
            ),

            // Order Items Section
            _buildSection(
              'Order Items (${order.items.length})',
              Icons.shopping_cart,
              order.items.map((item) => _buildItemCard(item)).toList(),
            ),

            // Payment Details Section
            _buildSection(
              'Payment Details',
              Icons.payment,
              [
                _buildDetailRow('Subtotal', '₹${order.subtotal.toStringAsFixed(2)}', Icons.calculate),
                _buildDetailRow('Delivery Charge', '₹${order.deliveryCharge.toStringAsFixed(2)}', Icons.delivery_dining),
                if (order.couponAmount > 0)
                  _buildDetailRow('Coupon Discount', '-₹${order.couponAmount.toStringAsFixed(2)}', Icons.discount),
                const Divider(),
                _buildDetailRow('Total Amount', '₹${order.totalAmount.toStringAsFixed(2)}', Icons.currency_rupee, isTotal: true),
                _buildDetailRow('Payment Method', order.paymentMethod, Icons.payment),
                _buildDetailRow('Transaction ID', order.transactionId, Icons.receipt),
              ],
            ),

            // Delivery Details Section
            _buildSection(
              'Delivery Details',
              Icons.local_shipping,
              [
                _buildDetailRow('Order Date', _formatDate(order.orderDate), Icons.calendar_today),
                if (order.deliveryDate != null)
                  _buildDetailRow('Delivery Date', _formatDate(order.deliveryDate!), Icons.schedule),
                if (order.deliveryDates.isNotEmpty)
                  _buildDetailRow('Delivery Schedule', order.deliveryDates.join(', '), Icons.date_range),
                if (order.notes != null && order.notes!.isNotEmpty)
                  _buildDetailRow('Notes', order.notes!, Icons.note),
              ],
            ),

            const SizedBox(height: 100), // Space for FAB
          ],
        ),
      ),
      floatingActionButton: _buildActionButtons(context),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppConstants.primaryColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.primaryColor,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: isTotal ? AppConstants.primaryColor : Colors.black87,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(OrderItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          // Item Image Placeholder
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.local_drink,
              color: AppConstants.primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          
          // Item Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (item.variation.isNotEmpty)
                  Text(
                    item.variation,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Qty: ${item.quantity}',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '₹${item.price.toStringAsFixed(2)} each',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Item Total
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${item.totalPrice.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppConstants.primaryColor,
                ),
              ),
              if (item.discount > 0)
                Text(
                  '-₹${item.discount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final status = order.status.toLowerCase();
    
    if (status == 'new') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          FloatingActionButton.extended(
            onPressed: () => _handleOrderAction(context, 'accept'),
            backgroundColor: Colors.green,
            icon: const Icon(Icons.check_circle, color: Colors.white),
            label: const Text('Accept', style: TextStyle(color: Colors.white)),
            heroTag: 'accept',
          ),
          FloatingActionButton.extended(
            onPressed: () => _handleOrderAction(context, 'reject'),
            backgroundColor: Colors.red,
            icon: const Icon(Icons.cancel, color: Colors.white),
            label: const Text('Reject', style: TextStyle(color: Colors.white)),
            heroTag: 'reject',
          ),
        ],
      );
    } else if (status == 'running') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          FloatingActionButton.extended(
            onPressed: () => _handleOrderAction(context, 'complete'),
            backgroundColor: Colors.green,
            icon: const Icon(Icons.check_circle_outline, color: Colors.white),
            label: const Text('Complete', style: TextStyle(color: Colors.white)),
            heroTag: 'complete',
          ),
          FloatingActionButton.extended(
            onPressed: () => _openMaps(context),
            backgroundColor: Colors.blue,
            icon: const Icon(Icons.directions, color: Colors.white),
            label: const Text('Navigate', style: TextStyle(color: Colors.white)),
            heroTag: 'navigate',
          ),
        ],
      );
    } else {
      return FloatingActionButton.extended(
        onPressed: () => _openMaps(context),
        backgroundColor: Colors.blue,
        icon: const Icon(Icons.directions, color: Colors.white),
        label: const Text('Navigate', style: TextStyle(color: Colors.white)),
      );
    }
  }

  Future<void> _handleOrderAction(BuildContext context, String action) async {
    final provider = context.read<AppProvider>();
    bool success = false;
    
    try {
      if (action == 'accept') {
        success = await provider.updateOrderStatus(order.id, 'RUNNING');
      } else if (action == 'reject') {
        success = await provider.updateOrderStatus(order.id, 'CANCELLED');
      } else if (action == 'complete') {
        success = await provider.updateOrderStatus(order.id, 'COMPLETED');
      }

      if (success && context.mounted) {
        String message;
        Color backgroundColor;
        
        switch (action) {
          case 'accept':
            message = 'Order accepted successfully!';
            backgroundColor = Colors.green;
            break;
          case 'reject':
            message = 'Order rejected successfully!';
            backgroundColor = Colors.red;
            break;
          case 'complete':
            message = 'Order completed successfully!';
            backgroundColor = Colors.green;
            break;
          default:
            message = 'Order updated successfully!';
            backgroundColor = Colors.blue;
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: backgroundColor,
          ),
        );
        Navigator.pop(context);
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to ${action} order. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _openMaps(BuildContext context) async {
    final address = Uri.encodeComponent(order.customerAddress);
    final url = 'https://www.google.com/maps/search/?api=1&query=$address';
    
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } else {
        _showErrorSnackbar(context, 'Could not open maps');
      }
    } catch (e) {
      _showErrorSnackbar(context, 'Error opening maps: $e');
    }
  }

  void _callCustomer() async {
    final phone = order.customerPhone.replaceAll(RegExp(r'[^\d+]'), '');
    final url = 'tel:$phone';
    
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      }
    } catch (e) {
      // Handle error silently - phone dialing might not be available
    }
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return Colors.blue;
      case 'running':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}