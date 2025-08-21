import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/constants.dart';

class AnalyticsCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final bool isPercentage;
  final List<FlSpot>? chartData;

  const AnalyticsCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
    this.isPercentage = false,
    this.chartData,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.1),
              color.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const Spacer(),
                if (chartData != null)
                  SizedBox(
                    width: 40,
                    height: 20,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: chartData!,
                            isCurved: true,
                            color: color,
                            barWidth: 1.5,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: color.withOpacity(0.1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppConstants.textSecondaryColor,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppConstants.textSecondaryColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AnalyticsGrid extends StatelessWidget {
  final Map<String, dynamic> analytics;

  const AnalyticsGrid({
    super.key,
    required this.analytics,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        AnalyticsCard(
          title: 'Total Orders',
          value: '${analytics['total_orders'] ?? 0}',
          icon: Icons.shopping_cart,
          color: AppConstants.primaryColor,
          subtitle: 'This month',
        ),
        AnalyticsCard(
          title: 'Revenue',
          value: '₹${analytics['total_revenue']?.toStringAsFixed(0) ?? '0'}',
          icon: Icons.attach_money,
          color: AppConstants.accentColor,
          subtitle: 'This month',
        ),
        AnalyticsCard(
          title: 'New Orders',
          value: '${analytics['new_orders'] ?? 0}',
          icon: Icons.new_releases,
          color: Colors.orange,
          subtitle: 'Pending approval',
        ),
        AnalyticsCard(
          title: 'Running Orders',
          value: '${analytics['running_orders'] ?? 0}',
          icon: Icons.local_shipping,
          color: Colors.blue,
          subtitle: 'In progress',
        ),
        AnalyticsCard(
          title: 'Completed Orders',
          value: '${analytics['completed_orders'] ?? 0}',
          icon: Icons.check_circle,
          color: Colors.green,
          subtitle: 'This month',
        ),
        AnalyticsCard(
          title: 'Customers',
          value: '${analytics['total_customers'] ?? 0}',
          icon: Icons.people,
          color: Colors.purple,
          subtitle: 'Active customers',
        ),
      ],
    );
  }
} 