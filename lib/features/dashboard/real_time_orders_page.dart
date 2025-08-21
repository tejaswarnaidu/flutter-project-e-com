import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants.dart';
import '../../core/providers/app_provider.dart';
import '../../core/models/order.dart' as app_models;
import '../../core/models/complete_order.dart';
import '../../widgets/enhanced_order_card.dart';
import '../../widgets/analytics_card.dart';
import 'order_details_page.dart';
import 'enhanced_order_details_page.dart';

class RealTimeOrdersPage extends StatefulWidget {
  const RealTimeOrdersPage({super.key});

  @override
  State<RealTimeOrdersPage> createState() => _RealTimeOrdersPageState();
}

class _RealTimeOrdersPageState extends State<RealTimeOrdersPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'ALL';
  bool _isRealtimeEnabled = true;
  List<app_models.Order> _selectedOrders = [];
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadInitialData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final provider = context.read<AppProvider>();
    await provider.loadOrders();
    await provider.loadNotifications();
    await provider.refreshAnalytics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          return CustomScrollView(
            slivers: [
              _buildSliverAppBar(provider),
              _buildAnalyticsSection(provider),
              _buildNotificationsSection(provider),
              _buildOrdersSection(provider),
            ],
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildSliverAppBar(AppProvider provider) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      backgroundColor: AppConstants.primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        title: const Text(
          'Real-Time Orders',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppConstants.primaryColor,
                AppConstants.primaryColor.withOpacity(0.8),
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            _isRealtimeEnabled ? Icons.wifi : Icons.wifi_off,
            color: _isRealtimeEnabled ? Colors.white : Colors.grey,
          ),
          onPressed: _toggleRealtimeUpdates,
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            setState(() {
              _selectedFilter = value;
            });
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'ALL', child: Text('All Orders')),
            const PopupMenuItem(value: 'NEW', child: Text('New Orders')),
            const PopupMenuItem(value: 'RUNNING', child: Text('Running Orders')),
            const PopupMenuItem(value: 'COMPLETED', child: Text('Completed Orders')),
          ],
          child: const Icon(Icons.filter_list, color: Colors.white),
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () => _refreshData(provider),
        ),
      ],
      bottom: _isSelectionMode ? _buildSelectionBar() : _buildTabBar(),
    );
  }

  PreferredSizeWidget _buildTabBar() {
    return TabBar(
      controller: _tabController,
      indicatorColor: Colors.white,
      labelColor: Colors.white,
      unselectedLabelColor: Colors.white70,
      tabs: const [
        Tab(text: 'All'),
        Tab(text: 'New'),
        Tab(text: 'Running'),
        Tab(text: 'Completed'),
      ],
    );
  }

  PreferredSizeWidget _buildSelectionBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(50),
      child: Container(
        color: AppConstants.primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Text(
              '${_selectedOrders.length} selected',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _selectedOrders.isNotEmpty ? _acceptSelectedOrders : null,
              icon: const Icon(Icons.check, color: Colors.white),
              label: const Text('Accept', style: TextStyle(color: Colors.white)),
            ),
            TextButton.icon(
              onPressed: _selectedOrders.isNotEmpty ? _completeSelectedOrders : null,
              icon: const Icon(Icons.done_all, color: Colors.white),
              label: const Text('Complete', style: TextStyle(color: Colors.white)),
            ),
            IconButton(
              onPressed: _exitSelectionMode,
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsSection(AppProvider provider) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Today\'s Overview',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isRealtimeEnabled ? Colors.green : Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _isRealtimeEnabled ? 'LIVE' : 'OFFLINE',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AnalyticsCard(
                    title: 'New Orders',
                    value: provider.newOrders.length.toString(),
                    icon: Icons.new_releases,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnalyticsCard(
                    title: 'Running',
                    value: provider.runningOrders.length.toString(),
                    icon: Icons.local_shipping,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnalyticsCard(
                    title: 'Completed',
                    value: provider.completedOrders.length.toString(),
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsSection(AppProvider provider) {
    final unreadNotifications = provider.notifications
        .where((notification) => !(notification['read'] ?? false))
        .toList();

    if (unreadNotifications.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.notifications, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Recent Notifications (${unreadNotifications.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...unreadNotifications.take(3).map((notification) =>
              _buildNotificationItem(notification, provider)),
            if (unreadNotifications.length > 3)
              TextButton(
                onPressed: () => _showAllNotifications(provider),
                child: Text('View all ${unreadNotifications.length} notifications'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> notification, AppProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(
            _getNotificationIcon(notification['type']),
            size: 16,
            color: _getNotificationColor(notification['type']),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification['title'] ?? 'Notification',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  notification['message'] ?? '',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppConstants.textSecondaryColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _markNotificationRead(notification, provider),
            icon: const Icon(Icons.close, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersSection(AppProvider provider) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Orders',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _toggleSelectionMode,
                  icon: Icon(_isSelectionMode ? Icons.close : Icons.checklist),
                  label: Text(_isSelectionMode ? 'Cancel' : 'Select'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 600,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOrdersList(provider.orders, provider),
                  _buildOrdersList(provider.newOrders, provider),
                  _buildOrdersList(provider.runningOrders, provider),
                  _buildCompletedOrdersList(provider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersList(List<app_models.Order> orders, AppProvider provider) {
    final filteredOrders = _filterOrders(orders);

    if (provider.isLoading) {
      return _buildShimmerList();
    }

    if (filteredOrders.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => _refreshData(provider),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: filteredOrders.length,
        itemBuilder: (context, index) {
          final order = filteredOrders[index];
          final isSelected = _selectedOrders.contains(order);

          return GestureDetector(
            onLongPress: () => _toggleOrderSelection(order),
            child: Stack(
              children: [
                EnhancedOrderCard(
                  order: order,
                  enableRealtimeUpdates: _isRealtimeEnabled,
                  onTap: () => _navigateToOrderDetails(order),
                ),
                if (_isSelectionMode)
                  Positioned(
                    top: 16,
                    right: 24,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? AppConstants.primaryColor : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isSelected ? Icons.check : Icons.circle_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildShimmerList() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        itemCount: 5,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Orders Found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Orders will appear here when available',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedOrdersList(AppProvider provider) {
    final completedOrders = provider.completeOrders;

    if (provider.isLoading) {
      return _buildShimmerList();
    }

    if (completedOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No Completed Orders',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Completed orders with full details will appear here',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refreshData(provider),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: completedOrders.length,
        itemBuilder: (context, index) {
          final completeOrder = completedOrders[index];

          return GestureDetector(
            onTap: () => _navigateToCompleteOrderDetails(completeOrder),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'COMPLETED',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '₹${completeOrder.invoice.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Order #${completeOrder.orderId.substring(0, 8)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      completeOrder.customer.customerName,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${completeOrder.customer.customerAddress.addressLine1}, ${completeOrder.customer.customerAddress.city}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.receipt,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Invoice: ${completeOrder.invoice.invoiceNumber}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.local_shipping,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Track: ${completeOrder.shipping.trackingNumber}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.person,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Agent: ${completeOrder.agent.agentName}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _formatDate(completeOrder.completedAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget? _buildFloatingActionButton() {
    if (!_isSelectionMode) {
      return FloatingActionButton(
        onPressed: () => _refreshData(context.read<AppProvider>()),
        backgroundColor: AppConstants.primaryColor,
        child: const Icon(Icons.refresh),
      );
    }

    return null;
  }

  List<app_models.Order> _filterOrders(List<app_models.Order> orders) {
    if (_selectedFilter == 'ALL') return orders;
    return orders.where((order) => order.status.toUpperCase() == _selectedFilter).toList();
  }

  void _toggleRealtimeUpdates() {
    setState(() {
      _isRealtimeEnabled = !_isRealtimeEnabled;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isRealtimeEnabled ? 'Real-time updates enabled' : 'Real-time updates disabled',
        ),
        backgroundColor: _isRealtimeEnabled ? Colors.green : Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedOrders.clear();
      }
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedOrders.clear();
    });
  }

  void _toggleOrderSelection(app_models.Order order) {
    setState(() {
      if (_selectedOrders.contains(order)) {
        _selectedOrders.remove(order);
      } else {
        _selectedOrders.add(order);
      }
    });
  }

  Future<void> _acceptSelectedOrders() async {
    final provider = context.read<AppProvider>();
    final orderIds = _selectedOrders.map((order) => order.id).toList();
    
    final success = await provider.acceptMultipleOrders(orderIds);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${orderIds.length} orders accepted'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _exitSelectionMode();
    }
  }

  Future<void> _completeSelectedOrders() async {
    final provider = context.read<AppProvider>();
    final orderIds = _selectedOrders.map((order) => order.id).toList();
    
    final success = await provider.completeMultipleOrders(orderIds);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${orderIds.length} orders completed'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _exitSelectionMode();
    }
  }

  Future<void> _refreshData(AppProvider provider) async {
    await Future.wait([
      provider.loadOrders(),
      provider.loadNotifications(),
      provider.refreshAnalytics(),
      provider.refreshCompleteOrders(),
    ]);
  }

  void _navigateToOrderDetails(app_models.Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EnhancedOrderDetailsPage(
          orderId: order.id,
          isCompletedOrder: false,
        ),
      ),
    );
  }

  void _navigateToCompleteOrderDetails(CompleteOrder completeOrder) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EnhancedOrderDetailsPage(
          orderId: completeOrder.orderId,
          isCompletedOrder: true,
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _markNotificationRead(Map<String, dynamic> notification, AppProvider provider) {
    if (notification['id'] != null) {
      provider.markNotificationAsRead(notification['id']);
    }
  }

  void _showAllNotifications(AppProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'All Notifications',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: provider.notifications.length,
                itemBuilder: (context, index) {
                  final notification = provider.notifications[index];
                  return _buildNotificationItem(notification, provider);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String? type) {
    switch (type) {
      case 'ORDER_RECEIVED':
        return Icons.new_releases;
      case 'ORDER_PICKED':
        return Icons.local_shipping;
      case 'ORDER_DELIVERED':
        return Icons.check_circle;
      case 'ORDER_STATUS_CHANGE':
        return Icons.update;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String? type) {
    switch (type) {
      case 'ORDER_RECEIVED':
        return Colors.orange;
      case 'ORDER_PICKED':
        return Colors.blue;
      case 'ORDER_DELIVERED':
        return Colors.green;
      case 'ORDER_STATUS_CHANGE':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}