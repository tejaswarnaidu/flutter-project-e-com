import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/services/firebase_service.dart';

class AdminDeliveryDashboard extends StatefulWidget {
  const AdminDeliveryDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDeliveryDashboard> createState() => _AdminDeliveryDashboardState();
}

class _AdminDeliveryDashboardState extends State<AdminDeliveryDashboard> {
  final FirebaseService _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Delivery Tracking'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            Container(
              color: Colors.indigo,
              child: const TabBar(
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: [
                  Tab(icon: Icon(Icons.check_circle), text: 'Completed'),
                  Tab(icon: Icon(Icons.notifications), text: 'Notifications'),
                  Tab(icon: Icon(Icons.analytics), text: 'Analytics'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildCompletedDeliveries(),
                  _buildNotifications(),
                  _buildAnalytics(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedDeliveries() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('agent_deliveries')
          .orderBy('completedAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final deliveries = snapshot.data?.docs ?? [];

        if (deliveries.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No completed deliveries yet'),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: deliveries.length,
          itemBuilder: (context, index) {
            final delivery = deliveries[index].data() as Map<String, dynamic>;
            final completedAt = (delivery['completedAt'] as Timestamp?)?.toDate();
            
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.green,
                  child: const Icon(Icons.check, color: Colors.white),
                ),
                title: Text('Order #${(delivery['orderId'] as String).substring(0, 8)}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Agent: ${delivery['agentName'] ?? 'Unknown'}'),
                    if (delivery['deliveryNotes'] != null && delivery['deliveryNotes'].isNotEmpty)
                      Text('Notes: ${delivery['deliveryNotes']}'),
                    if (completedAt != null)
                      Text('Completed: ${_formatDateTime(completedAt)}'),
                  ],
                ),
                trailing: Icon(Icons.check_circle, color: Colors.green),
                onTap: () => _showDeliveryDetails(delivery),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildNotifications() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('admin_notifications')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final notifications = snapshot.data?.docs ?? [];

        if (notifications.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No notifications yet'),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            final notification = notifications[index].data() as Map<String, dynamic>;
            final createdAt = (notification['createdAt'] as Timestamp?)?.toDate();
            final isRead = notification['read'] ?? false;
            
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: isRead ? null : Colors.blue.withOpacity(0.05),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isRead ? Colors.grey : Colors.blue,
                  child: Icon(
                    notification['type'] == 'DELIVERY_COMPLETED' 
                        ? Icons.local_shipping 
                        : Icons.notification_important,
                    color: Colors.white,
                  ),
                ),
                title: Text(notification['title'] ?? 'Notification'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(notification['message'] ?? ''),
                    if (createdAt != null)
                      Text(
                        _formatDateTime(createdAt),
                        style: const TextStyle(fontSize: 12),
                      ),
                  ],
                ),
                trailing: isRead ? null : Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                ),
                onTap: () => _markNotificationAsRead(notifications[index].id),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAnalytics() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('agent_deliveries')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final deliveries = snapshot.data?.docs ?? [];
        final today = DateTime.now();
        final todayDeliveries = deliveries.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final completedAt = (data['completedAt'] as Timestamp?)?.toDate();
          return completedAt != null && 
                 completedAt.day == today.day &&
                 completedAt.month == today.month &&
                 completedAt.year == today.year;
        }).length;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delivery Statistics',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Total Deliveries',
                      '${deliveries.length}',
                      Icons.local_shipping,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Today\'s Deliveries',
                      '$todayDeliveries',
                      Icons.today,
                      Colors.green,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              const Text(
                'Recent Activity',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              Expanded(
                child: deliveries.isEmpty 
                    ? const Center(child: Text('No delivery data available'))
                    : ListView.builder(
                        itemCount: deliveries.take(10).length,
                        itemBuilder: (context, index) {
                          final delivery = deliveries[index].data() as Map<String, dynamic>;
                          final completedAt = (delivery['completedAt'] as Timestamp?)?.toDate();
                          
                          return ListTile(
                            leading: const Icon(Icons.check_circle, color: Colors.green),
                            title: Text('Order #${(delivery['orderId'] as String).substring(0, 8)}'),
                            subtitle: Text('${delivery['agentName']} • ${completedAt != null ? _formatDateTime(completedAt) : 'Unknown time'}'),
                            dense: true,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeliveryDetails(Map<String, dynamic> delivery) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delivery Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order ID: ${delivery['orderId']}'),
            Text('Agent: ${delivery['agentName'] ?? 'Unknown'}'),
            Text('Status: ${delivery['status']}'),
            if (delivery['deliveryNotes'] != null && delivery['deliveryNotes'].isNotEmpty)
              Text('Notes: ${delivery['deliveryNotes']}'),
            if (delivery['completedAt'] != null)
              Text('Completed: ${_formatDateTime((delivery['completedAt'] as Timestamp).toDate())}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _markNotificationAsRead(String notificationId) async {
    try {
      await FirebaseFirestore.instance
          .collection('admin_notifications')
          .doc(notificationId)
          .update({'read': true});
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
} 