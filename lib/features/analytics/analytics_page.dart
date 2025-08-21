import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/providers/app_provider.dart';
import '../../core/constants.dart';
import '../../widgets/analytics_card.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Analytics Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppConstants.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              context.read<AppProvider>().refreshAnalytics();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<AppProvider>().refreshAnalytics(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.primaryColor.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.analytics,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Business Analytics',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Track your delivery performance',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Analytics Cards Section
              _buildAnalyticsSection(context),
              
              const SizedBox(height: 24),
              
              // Performance Insights
              _buildPerformanceInsights(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyticsSection(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return _buildAnalyticsShimmer();
        }

        final analytics = provider.analytics;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Overview',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.3,
              children: [
                AnalyticsCard(
                  title: 'Total Orders',
                  value: '${analytics['totalOrders'] ?? 0}',
                  icon: Icons.shopping_cart,
                  color: Colors.blue,
                  subtitle: 'This month',
                ),
                AnalyticsCard(
                  title: 'Revenue',
                  value: '₹${analytics['totalRevenue']?.toStringAsFixed(0) ?? '0'}',
                  icon: Icons.attach_money,
                  color: Colors.green,
                  subtitle: 'This month',
                ),
                AnalyticsCard(
                  title: 'New Orders',
                  value: '${analytics['todayOrders'] ?? 0}',
                  icon: Icons.new_releases,
                  color: Colors.orange,
                  subtitle: 'Pending approval',
                ),
                AnalyticsCard(
                  title: 'Running Orders',
                  value: '${analytics['runningOrders'] ?? 0}',
                  icon: Icons.local_shipping,
                  color: Colors.purple,
                  subtitle: 'In progress',
                ),
                AnalyticsCard(
                  title: 'Completed Orders',
                  value: '${analytics['completedOrders'] ?? 0}',
                  icon: Icons.check_circle,
                  color: Colors.teal,
                  subtitle: 'This month',
                ),
                AnalyticsCard(
                  title: 'Customers',
                  value: '${analytics['totalCustomers'] ?? 0}',
                  icon: Icons.people,
                  color: Colors.indigo,
                  subtitle: 'Active customers',
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildPerformanceInsights(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final analytics = provider.analytics;
        
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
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
              Row(
                children: [
                  Icon(
                    Icons.insights,
                    color: AppConstants.primaryColor,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Performance Insights',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              _buildInsightRow(
                'Today\'s Revenue',
                '₹${analytics['todayRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                Icons.today,
                Colors.blue,
              ),
              
              _buildInsightRow(
                'Weekly Revenue',
                '₹${analytics['weekRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                Icons.date_range,
                Colors.green,
              ),
              
              _buildInsightRow(
                'Monthly Revenue',
                '₹${analytics['monthRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                Icons.calendar_month,
                Colors.purple,
              ),
              
              _buildInsightRow(
                'Completion Rate',
                '${_calculateCompletionRate(analytics)}%',
                Icons.speed,
                Colors.orange,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInsightRow(String title, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _calculateCompletionRate(Map<String, dynamic> analytics) {
    final completed = analytics['completedOrders'] ?? 0;
    final total = analytics['totalOrders'] ?? 0;
    if (total == 0) return '0';
    return ((completed / total) * 100).toStringAsFixed(1);
  }

  Widget _buildAnalyticsShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 100,
            height: 20,
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.3,
            children: List.generate(6, (index) => Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
              ),
            )),
          ),
        ],
      ),
    );
  }
}