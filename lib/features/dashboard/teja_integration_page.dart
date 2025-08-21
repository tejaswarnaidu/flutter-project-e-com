import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants.dart';
import '../../core/providers/app_provider.dart';
import '../../widgets/order_card.dart';
import 'order_details_page.dart';

class TejaIntegrationPage extends StatefulWidget {
  const TejaIntegrationPage({super.key});

  @override
  State<TejaIntegrationPage> createState() => _TejaIntegrationPageState();
}

class _TejaIntegrationPageState extends State<TejaIntegrationPage> {
  List<dynamic> _tejaOrders = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTejaOrders();
  }

  Future<void> _loadTejaOrders() async {
    setState(() => _isLoading = true);
    try {
      final provider = context.read<AppProvider>();
      final orders = await provider.getTejaAppOrders();
      setState(() => _tejaOrders = orders);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading Teja orders: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _syncOrder(String orderId) async {
    try {
      final provider = context.read<AppProvider>();
      final success = await provider.syncTejaAppOrder(orderId);
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order synced successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _loadTejaOrders(); // Refresh the list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error syncing order: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppConstants.primaryColor,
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
              const Icon(Icons.sync, color: Colors.white),
              const SizedBox(width: 8),
              const Text(
                'Teja App Integration',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _loadTejaOrders,
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'View and sync orders from Teja application',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList() {
    if (_isLoading) {
      return _buildShimmer();
    }

    if (_tejaOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No Teja Orders',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Orders from Teja app will appear here',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadTejaOrders,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTejaOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tejaOrders.length,
        itemBuilder: (context, index) {
          final order = _tejaOrders[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                OrderCard(
                  order: order,
                  onTap: () {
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
                          items: order.items,
                        ),
                      ),
                    );
                  },
                  showActions: false,
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _syncOrder(order.id),
                          icon: const Icon(Icons.sync),
                          label: const Text('Sync to Admin'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppConstants.primaryColor,
                            side: const BorderSide(color: AppConstants.primaryColor),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Navigate to order details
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
                                  items: order.items,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.visibility),
                          label: const Text('View Details'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildShimmer() {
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
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _buildOrdersList(),
          ),
        ],
      ),
    );
  }
} 