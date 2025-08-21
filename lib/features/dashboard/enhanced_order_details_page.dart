import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/providers/app_provider.dart';
import '../../core/models/order.dart' as app_models;
import '../../core/models/complete_order.dart';
import '../../widgets/enhanced_order_card.dart';

class EnhancedOrderDetailsPage extends StatefulWidget {
  final String orderId;
  final bool isCompletedOrder;

  const EnhancedOrderDetailsPage({
    super.key,
    required this.orderId,
    this.isCompletedOrder = false,
  });

  @override
  State<EnhancedOrderDetailsPage> createState() => _EnhancedOrderDetailsPageState();
}

class _EnhancedOrderDetailsPageState extends State<EnhancedOrderDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadOrderData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadOrderData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate loading time
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: Text(
          widget.isCompletedOrder ? 'Complete Order Details' : 'Order Details',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppConstants.primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrderData,
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (_isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppConstants.primaryColor,
              ),
            );
          }

          if (widget.isCompletedOrder) {
            return _buildCompleteOrderDetails(provider);
          } else {
            return _buildRegularOrderDetails(provider);
          }
        },
      ),
    );
  }

  Widget _buildCompleteOrderDetails(AppProvider provider) {
    final completeOrder = provider.getCompleteOrderById(widget.orderId);
    
    if (completeOrder == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Complete order not found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildOrderHeader(completeOrder),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildOrderInfoTab(completeOrder),
              _buildInvoiceTab(completeOrder),
              _buildShippingTab(completeOrder),
              _buildPaymentTab(completeOrder),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegularOrderDetails(AppProvider provider) {
    final order = provider.getOrderById(widget.orderId);
    
    if (order == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Order not found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildOrderHeader(order),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
                              _buildRegularOrderInfoTab(order),
              _buildItemsTab(order),
              _buildCustomerTab(order),
              _buildStatusTab(order),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderHeader(dynamic order) {
    final isCompleteOrder = order is CompleteOrder;
    final orderId = isCompleteOrder ? order.orderId : order.id;
    final status = isCompleteOrder ? order.orderStatus.currentStatus : order.status;
    final totalAmount = isCompleteOrder ? order.invoice.totalAmount : order.totalAmount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${orderId.substring(0, 8)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.primaryColor,
                    ),
                  ),
                  Text(
                    'Total Amount',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          TabBar(
            controller: _tabController,
            indicatorColor: AppConstants.primaryColor,
            labelColor: AppConstants.primaryColor,
            unselectedLabelColor: Colors.grey,
            tabs: [
              if (isCompleteOrder) ...[
                const Tab(text: 'Order Info'),
                const Tab(text: 'Invoice'),
                const Tab(text: 'Shipping'),
                const Tab(text: 'Payment'),
              ] else ...[
                const Tab(text: 'Order Info'),
                const Tab(text: 'Items'),
                const Tab(text: 'Customer'),
                const Tab(text: 'Status'),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfoTab(CompleteOrder order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            'Order Information',
            [
              _buildInfoRow('Order ID', order.orderId),
              _buildInfoRow('Invoice Number', order.invoice.invoiceNumber),
              _buildInfoRow('Order Date', _formatDate(order.createdAt)),
              _buildInfoRow('Completed Date', _formatDate(order.completedAt)),
              _buildInfoRow('Status', order.orderStatus.currentStatus),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Agent Information',
            [
              _buildInfoRow('Agent ID', order.agent.agentId),
              _buildInfoRow('Agent Name', order.agent.agentName),
              _buildInfoRow('Phone', order.agent.agentPhone),
              _buildInfoRow('Email', order.agent.agentEmail),
              _buildInfoRow('Vehicle', '${order.agent.vehicleType} - ${order.agent.vehicleNumber}'),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Delivery Information',
            [
              _buildInfoRow('Estimated Delivery', _formatDate(order.shipping.estimatedDelivery)),
              _buildInfoRow('Actual Delivery', _formatDate(order.shipping.actualDelivery)),
              _buildInfoRow('Delivery Notes', order.shipping.notes),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRegularOrderInfoTab(app_models.Order order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            'Order Information',
            [
              _buildInfoRow('Order ID', order.id),
              _buildInfoRow('Order Date', _formatDate(order.orderDate)),
              _buildInfoRow('Status', order.status),
              _buildInfoRow('Payment Method', order.paymentMethod),
              _buildInfoRow('Transaction ID', order.transactionId),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Amount Details',
            [
              _buildInfoRow('Subtotal', '₹${order.subtotal.toStringAsFixed(2)}'),
              _buildInfoRow('Delivery Charge', '₹${order.deliveryCharge.toStringAsFixed(2)}'),
              _buildInfoRow('Coupon Discount', '₹${order.couponAmount.toStringAsFixed(2)}'),
              _buildInfoRow('Total Amount', '₹${order.totalAmount.toStringAsFixed(2)}'),
            ],
          ),
          if (order.agentId != null) ...[
            const SizedBox(height: 16),
            _buildInfoCard(
              'Agent Information',
              [
                _buildInfoRow('Agent ID', order.agentId!),
                _buildInfoRow('Agent Name', order.agentName ?? 'Not assigned'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInvoiceTab(CompleteOrder order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            'Invoice Details',
            [
              _buildInfoRow('Invoice Number', order.invoice.invoiceNumber),
              _buildInfoRow('Invoice ID', order.invoice.invoiceId),
              _buildInfoRow('Invoice Date', _formatDate(order.invoice.invoiceDate)),
              _buildInfoRow('Currency', order.invoice.currency),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Amount Breakdown',
            [
              _buildInfoRow('Subtotal', '₹${order.invoice.subtotal.toStringAsFixed(2)}'),
              _buildInfoRow('Tax Amount', '₹${order.invoice.taxAmount.toStringAsFixed(2)}'),
              _buildInfoRow('Discount', '₹${order.invoice.discountAmount.toStringAsFixed(2)}'),
              _buildInfoRow('Delivery Charge', '₹${order.invoice.deliveryCharge.toStringAsFixed(2)}'),
              _buildInfoRow('Total Amount', '₹${order.invoice.totalAmount.toStringAsFixed(2)}'),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Invoice Items',
            order.invoice.lineItems.map((item) => _buildInvoiceItemRow(item)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildShippingTab(CompleteOrder order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            'Shipping Information',
            [
              _buildInfoRow('Shipping ID', order.shipping.shippingId),
              _buildInfoRow('Shipping Method', order.shipping.shippingMethod),
              _buildInfoRow('Tracking Number', order.shipping.trackingNumber),
              _buildInfoRow('Delivery Status', order.shipping.status),
              _buildInfoRow('Estimated Delivery', _formatDate(order.shipping.estimatedDelivery)),
              _buildInfoRow('Actual Delivery', _formatDate(order.shipping.actualDelivery)),
              _buildInfoRow('Delivery Notes', order.shipping.notes),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'From Address',
            [
              _buildInfoRow('Name', order.shipping.fromAddress.name),
              _buildInfoRow('Company', order.shipping.fromAddress.company),
              _buildInfoRow('Address', '${order.shipping.fromAddress.addressLine1} ${order.shipping.fromAddress.addressLine2}'),
              _buildInfoRow('City', order.shipping.fromAddress.city),
              _buildInfoRow('State', order.shipping.fromAddress.state),
              _buildInfoRow('ZIP Code', order.shipping.fromAddress.postalCode),
              _buildInfoRow('Country', order.shipping.fromAddress.country),
              _buildInfoRow('Phone', order.shipping.fromAddress.phone),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'To Address',
            [
              _buildInfoRow('Name', order.shipping.toAddress.name),
              _buildInfoRow('Company', order.shipping.toAddress.company),
              _buildInfoRow('Address', '${order.shipping.toAddress.addressLine1} ${order.shipping.toAddress.addressLine2}'),
              _buildInfoRow('City', order.shipping.toAddress.city),
              _buildInfoRow('State', order.shipping.toAddress.state),
              _buildInfoRow('ZIP Code', order.shipping.toAddress.postalCode),
              _buildInfoRow('Country', order.shipping.toAddress.country),
              _buildInfoRow('Phone', order.shipping.toAddress.phone),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTab(CompleteOrder order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            'Payment Information',
            [
              _buildInfoRow('Payment ID', order.payment.paymentId),
              _buildInfoRow('Payment Method', order.payment.paymentMethod),
              _buildInfoRow('Amount', '₹${order.payment.amount.toStringAsFixed(2)}'),
              _buildInfoRow('Currency', order.payment.currency),
              _buildInfoRow('Status', order.payment.paymentStatus),
              _buildInfoRow('Transaction Date', _formatDate(order.payment.paymentDate)),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Gateway Information',
            [
              _buildInfoRow('Gateway', order.payment.gateway?.gatewayName ?? 'N/A'),
              _buildInfoRow('Gateway Transaction ID', order.payment.gateway?.gatewayTransactionId ?? 'N/A'),
              _buildInfoRow('Refund Amount', '₹${(order.payment.refundAmount ?? 0.0).toStringAsFixed(2)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemsTab(app_models.Order order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Items (${order.items.length})',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimaryColor,
            ),
          ),
          const SizedBox(height: 16),
          ...order.items.map((item) => _buildOrderItemCard(item)).toList(),
        ],
      ),
    );
  }

  Widget _buildCustomerTab(app_models.Order order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            'Customer Information',
            [
              _buildInfoRow('Customer ID', order.customerId),
              _buildInfoRow('Name', order.customerName),
              _buildInfoRow('Phone', order.customerPhone),
              _buildInfoRow('Address', order.customerAddress),
            ],
          ),
          if (order.customerLatitude != null && order.customerLongitude != null) ...[
            const SizedBox(height: 16),
            _buildInfoCard(
              'Location Information',
              [
                _buildInfoRow('Latitude', order.customerLatitude.toString()),
                _buildInfoRow('Longitude', order.customerLongitude.toString()),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusTab(app_models.Order order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            'Status Information',
            [
              _buildInfoRow('Current Status', order.status),
              _buildInfoRow('Order Date', _formatDate(order.orderDate)),
              _buildInfoRow('Delivery Date', _formatDate(order.deliveryDate)),
              _buildInfoRow('Completed Date', _formatDate(order.completedAt)),
              _buildInfoRow('Delivery Notes', order.deliveryNotes ?? 'No notes'),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Delivery Information',
            [
              _buildInfoRow('Delivery Charge', '₹${order.deliveryCharge.toStringAsFixed(2)}'),
              _buildInfoRow('Delivery Dates', order.deliveryDates.join(', ')),
              if (order.deliveryLatitude != null && order.deliveryLongitude != null) ...[
                _buildInfoRow('Delivery Latitude', order.deliveryLatitude.toString()),
                _buildInfoRow('Delivery Longitude', order.deliveryLongitude.toString()),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimaryColor,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppConstants.textPrimaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceItemRow(InvoiceLineItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.productName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
              ),
              Text(
                '₹${item.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            item.description,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Qty: ${item.quantity}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Price: ₹${item.unitPrice.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Tax: ₹${item.taxAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItemCard(app_models.OrderItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.local_drink,
              color: AppConstants.primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Quantity: ${item.quantity}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${item.price.toStringAsFixed(2)} each',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${(item.price * item.quantity).toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
              ),
              Text(
                'Subtotal',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'NEW':
        return Colors.orange;
      case 'ACCEPTED':
        return Colors.blue;
      case 'PICKED_UP':
        return Colors.purple;
      case 'RUNNING':
        return Colors.indigo;
      case 'COMPLETED':
        return Colors.green;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
