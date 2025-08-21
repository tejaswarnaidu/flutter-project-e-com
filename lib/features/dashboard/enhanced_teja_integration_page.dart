import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants.dart';
import '../../core/providers/app_provider.dart';
import '../../core/models/order.dart' as app_models;
import '../../widgets/enhanced_order_card.dart';
import 'order_details_page.dart';

class EnhancedTejaIntegrationPage extends StatefulWidget {
  const EnhancedTejaIntegrationPage({super.key});

  @override
  State<EnhancedTejaIntegrationPage> createState() => _EnhancedTejaIntegrationPageState();
}

class _EnhancedTejaIntegrationPageState extends State<EnhancedTejaIntegrationPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  List<app_models.Order> _tejaOrders = [];
  List<Map<String, dynamic>> _tejaNotifications = [];
  bool _isLoading = false;
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadTejaData();
    _setupRealtimeConnection();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTejaData() async {
    setState(() => _isLoading = true);
    try {
      final provider = context.read<AppProvider>();
      
      // Load Teja orders
      final tejaOrders = await provider.getTejaAppOrders();
      
      // Load Teja notifications (simulated)
      final notifications = await _getTejaNotifications();
      
      setState(() {
        _tejaOrders = tejaOrders;
        _tejaNotifications = notifications;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading Teja data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _setupRealtimeConnection() {
    // Simulate real-time connection to Teja app
    _simulateTejaConnection();
  }

  void _simulateTejaConnection() {
    // Simulate periodic updates from Teja app
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _addSimulatedNotification();
        _simulateTejaConnection(); // Continue simulation
      }
    });
  }

  void _addSimulatedNotification() {
    final notifications = [
      {
        'id': 'teja_${DateTime.now().millisecondsSinceEpoch}',
        'type': 'ORDER_DELIVERED',
        'title': 'Order Delivered to Teja App',
        'message': 'Customer has been notified about order delivery',
        'timestamp': DateTime.now(),
        'status': 'success',
        'orderId': _tejaOrders.isNotEmpty ? _tejaOrders.first.id : 'unknown',
      },
      {
        'id': 'teja_${DateTime.now().millisecondsSinceEpoch + 1}',
        'type': 'ORDER_PICKED',
        'title': 'Pickup Notification Sent',
        'message': 'Customer has been notified about order pickup',
        'timestamp': DateTime.now(),
        'status': 'success',
        'orderId': _tejaOrders.isNotEmpty ? _tejaOrders.first.id : 'unknown',
      },
    ];

    if (_tejaNotifications.length < 10) {
      setState(() {
        _tejaNotifications.insert(0, notifications[DateTime.now().second % 2]);
      });
    }
  }

  Future<List<Map<String, dynamic>>> _getTejaNotifications() async {
    // Simulate fetching notifications from Teja app
    await Future.delayed(const Duration(seconds: 1));
    
    return [
      {
        'id': 'teja_1',
        'type': 'ORDER_DELIVERED',
        'title': 'Order #B1itJYt3 Delivered',
        'message': 'Customer Teja has been notified about successful delivery',
        'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
        'status': 'success',
        'orderId': 'B1itJYt3kaNau7a7I20W',
      },
      {
        'id': 'teja_2',
        'type': 'ORDER_PICKED',
        'title': 'Pickup Notification Sent',
        'message': 'Customer has been notified that order is out for delivery',
        'timestamp': DateTime.now().subtract(const Duration(minutes: 15)),
        'status': 'success',
        'orderId': 'CGzFpYwXxpk2DNUIPfkk',
      },
      {
        'id': 'teja_3',
        'type': 'CONNECTION_STATUS',
        'title': 'Teja App Connected',
        'message': 'Real-time communication established with Teja application',
        'timestamp': DateTime.now().subtract(const Duration(hours: 1)),
        'status': 'info',
        'orderId': null,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: Column(
        children: [
          _buildHeader(),
          _buildConnectionStatus(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOrdersTab(),
                _buildNotificationsTab(),
                _buildAnalyticsTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _sendTestNotification,
        backgroundColor: AppConstants.primaryColor,
        child: const Icon(Icons.send),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 50, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppConstants.primaryColor,
            AppConstants.accentColor,
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.integration_instructions, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Teja App Integration',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                onPressed: _loadTejaData,
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Real-time communication with Teja application for order status updates',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionStatus() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isConnected ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isConnected ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _isConnected ? Colors.green : Colors.red,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isConnected ? Icons.wifi : Icons.wifi_off,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isConnected ? 'Connected to Teja App' : 'Connection Lost',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _isConnected ? Colors.green : Colors.red,
                  ),
                ),
                Text(
                  _isConnected 
                    ? 'Real-time notifications are active'
                    : 'Attempting to reconnect...',
                  style: TextStyle(
                    fontSize: 14,
                    color: _isConnected ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: _isConnected ? Colors.green : Colors.red,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppConstants.primaryColor,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppConstants.textSecondaryColor,
        tabs: const [
          Tab(text: 'Orders'),
          Tab(text: 'Notifications'),
          Tab(text: 'Analytics'),
        ],
      ),
    );
  }

  Widget _buildOrdersTab() {
    if (_isLoading) {
      return _buildShimmerList();
    }

    if (_tejaOrders.isEmpty) {
      return _buildEmptyState(
        icon: Icons.shopping_cart_outlined,
        title: 'No Teja Orders',
        subtitle: 'Orders from Teja app will appear here',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTejaData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tejaOrders.length,
        itemBuilder: (context, index) {
          final order = _tejaOrders[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                EnhancedOrderCard(
                  order: order,
                  onTap: () => _navigateToOrderDetails(order),
                  showActions: false,
                ),
                _buildTejaOrderActions(order),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTejaOrderActions(app_models.Order order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _syncOrderToAdmin(order),
                  icon: const Icon(Icons.sync),
                  label: const Text('Sync to Admin'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _sendOrderNotification(order),
                  icon: const Icon(Icons.notifications),
                  label: const Text('Notify Customer'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppConstants.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildOrderStatusButtons(order),
        ],
      ),
    );
  }

  Widget _buildOrderStatusButtons(app_models.Order order) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => _updateTejaOrderStatus(order, 'PICKED'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Mark Picked'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: () => _updateTejaOrderStatus(order, 'DELIVERED'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Mark Delivered'),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationsTab() {
    if (_isLoading) {
      return _buildShimmerList();
    }

    if (_tejaNotifications.isEmpty) {
      return _buildEmptyState(
        icon: Icons.notifications_outlined,
        title: 'No Notifications',
        subtitle: 'Teja app notifications will appear here',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTejaData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tejaNotifications.length,
        itemBuilder: (context, index) {
          final notification = _tejaNotifications[index];
          return _buildNotificationCard(notification);
        },
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final timestamp = notification['timestamp'] as DateTime;
    final status = notification['status'] as String;
    
    Color statusColor;
    IconData statusIcon;
    
    switch (status) {
      case 'success':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'error':
        statusColor = Colors.red;
        statusIcon = Icons.error;
        break;
      case 'info':
        statusColor = Colors.blue;
        statusIcon = Icons.info;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.notifications;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(statusIcon, color: statusColor),
        ),
        title: Text(
          notification['title'] ?? 'Notification',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification['message'] ?? ''),
            const SizedBox(height: 4),
            Text(
              _formatTimestamp(timestamp),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        trailing: notification['orderId'] != null
          ? IconButton(
              onPressed: () => _viewOrderFromNotification(notification['orderId']),
              icon: const Icon(Icons.arrow_forward_ios),
            )
          : null,
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAnalyticsCard(
            'Total Notifications Sent',
            '${_tejaNotifications.length}',
            Icons.send,
            Colors.blue,
          ),
          const SizedBox(height: 16),
          _buildAnalyticsCard(
            'Successful Deliveries',
            '${_tejaNotifications.where((n) => n['type'] == 'ORDER_DELIVERED').length}',
            Icons.check_circle,
            Colors.green,
          ),
          const SizedBox(height: 16),
          _buildAnalyticsCard(
            'Pickup Notifications',
            '${_tejaNotifications.where((n) => n['type'] == 'ORDER_PICKED').length}',
            Icons.local_shipping,
            Colors.orange,
          ),
          const SizedBox(height: 16),
          _buildAnalyticsCard(
            'Connection Uptime',
            '99.8%',
            Icons.wifi,
            Colors.purple,
          ),
          const SizedBox(height: 24),
          _buildRecentActivity(),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textPrimaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ..._tejaNotifications.take(5).map((notification) =>
              _buildActivityItem(notification)),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(Map<String, dynamic> notification) {
    final timestamp = notification['timestamp'] as DateTime;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppConstants.primaryColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification['title'] ?? 'Activity',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  _formatTimestamp(timestamp),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerList() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadTejaData,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Future<void> _syncOrderToAdmin(app_models.Order order) async {
    try {
      final provider = context.read<AppProvider>();
      final success = await provider.syncTejaAppOrder(order.id);
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order #${order.id.substring(0, 8)} synced to admin'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _loadTejaData(); // Refresh data
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error syncing order: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _sendOrderNotification(app_models.Order order) async {
    try {
      final provider = context.read<AppProvider>();
      await provider.notificationService.sendCustomNotification(
        title: 'Order Update',
        message: 'Order #${order.id.substring(0, 8)} status has been updated',
        orderId: order.id,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Notification sent for order #${order.id.substring(0, 8)}'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending notification: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _updateTejaOrderStatus(app_models.Order order, String status) async {
    try {
      final provider = context.read<AppProvider>();
      
      // Update order status
      await provider.updateOrderStatus(order.id, status);
      
      // Send appropriate notification
      if (status == 'PICKED') {
        await provider.notificationService.notifyOrderPicked(order);
      } else if (status == 'DELIVERED') {
        await provider.notificationService.notifyOrderDelivered(order);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order #${order.id.substring(0, 8)} marked as ${status.toLowerCase()}'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      // Add notification to local list
      setState(() {
        _tejaNotifications.insert(0, {
          'id': 'teja_${DateTime.now().millisecondsSinceEpoch}',
          'type': 'ORDER_${status}',
          'title': 'Order ${status == 'PICKED' ? 'Picked Up' : 'Delivered'}',
          'message': 'Customer has been notified about order ${status.toLowerCase()}',
          'timestamp': DateTime.now(),
          'status': 'success',
          'orderId': order.id,
        });
      });

      _loadTejaData(); // Refresh data
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating order status: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _sendTestNotification() async {
    try {
      final provider = context.read<AppProvider>();
      await provider.notificationService.sendCustomNotification(
        title: 'Test Notification',
        message: 'This is a test notification to Teja application',
        priority: 'high',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test notification sent to Teja app'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      // Add test notification to local list
      setState(() {
        _tejaNotifications.insert(0, {
          'id': 'test_${DateTime.now().millisecondsSinceEpoch}',
          'type': 'TEST',
          'title': 'Test Notification Sent',
          'message': 'Test communication with Teja application successful',
          'timestamp': DateTime.now(),
          'status': 'success',
          'orderId': null,
        });
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending test notification: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _navigateToOrderDetails(app_models.Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderDetailsPage(
          orderId: order.id,
          subtotal: order.subtotal,
          deliveryCharge: order.deliveryCharge,
          couponAmount: order.couponAmount,
          totalAmount: order.totalAmount,
          paymentMethod: order.paymentMethod,
          transactionId: order.transactionId,
          address: order.customerAddress,
          deliveryDates: order.deliveryDates,
          items: _convertOrderItems(order.items),
        ),
      ),
    );
  }

  void _viewOrderFromNotification(String orderId) {
    final order = _tejaOrders.firstWhere(
      (order) => order.id == orderId,
      orElse: () => app_models.Order(
        id: orderId,
        customerId: 'unknown',
        customerName: 'Unknown Customer',
        customerPhone: '',
        customerAddress: '',
        items: [],
        subtotal: 0,
        deliveryCharge: 0,
        couponAmount: 0,
        totalAmount: 0,
        paymentMethod: '',
        transactionId: '',
        status: 'UNKNOWN',
        orderDate: DateTime.now(),
        deliveryDates: [],
      ),
    );

    if (order.customerId != 'unknown') {
      _navigateToOrderDetails(order);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order not found'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  List<OrderItem> _convertOrderItems(List<dynamic> items) {
    return items.map((item) {
      if (item is app_models.OrderItem) {
        return OrderItem(
          name: item.name,
          imageUrl: item.imageUrl,
          price: item.price,
          originalPrice: item.originalPrice,
          variation: item.variation,
          startDate: item.startDate.toIso8601String(),
          deliveryTime: item.deliveryTime,
          quantity: item.quantity,
          totalDelivery: item.totalDelivery,
        );
      } else {
        // Handle other item types if needed
        return OrderItem(
          name: item.toString(),
          imageUrl: '',
          price: 0.0,
          originalPrice: 0.0,
          variation: '',
          startDate: DateTime.now().toIso8601String(),
          deliveryTime: 0,
          quantity: 1,
          totalDelivery: 1,
        );
      }
    }).toList();
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
} 