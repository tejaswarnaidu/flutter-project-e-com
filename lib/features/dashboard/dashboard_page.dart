import 'package:flutter/material.dart';
import '../profile/comprehensive_profile_page.dart';
import 'order_details_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget buildOrderCard({
    required int orderId,
    required int amount,
    required String paymentMethod,
    required String name,
    required String date,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailsPage(
              orderId: orderId.toString(),
              subtotal: 1350,
              deliveryCharge: 50,
              couponAmount: 0,
              totalAmount: 1400,
              paymentMethod: "Razorpay",
              transactionId: "pay_HCeuZIIpswSA2R",
              address: "1,2, Basement Opera Business Hub, Some Street, City",
              deliveryDates: ["Mon 31", "Tue 01", "Wed 02", "Thu 03", "Fri 04"],
              items: [
                OrderItem(
                  name: "Amul - Cheese",
                  imageUrl: "https://www.amul.com/~/media/Amul%20Global/Product%20Images/amul-cheese.png", // Replace with real URL or asset
                  price: 72.0,
                  originalPrice: 90.0,
                  variation: "200 g",
                  startDate: "2021-05-29",
                  deliveryTime: 0,
                  quantity: 1,
                  totalDelivery: 15,
                )
              ],
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        color: Colors.grey.shade200,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order ID: $orderId', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('Total Amount: ₹$amount'),
              Text('Payment Method: $paymentMethod'),
              const SizedBox(height: 8),
              Text('Name: $name'),
              Text('Start Date: $date'),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: () {},
                    child: const Text('Accept'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () {},
                    child: const Text('Reject'),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }


  List<Widget> _buildTabViews() {
    return [
      // NEW
      ListView(
        children: [
          buildOrderCard(
            orderId: 4,
            amount: 696,
            paymentMethod: "Cash On Delivery",
            name: "xxx",
            date: "2021-05-20",
          ),
          buildOrderCard(
            orderId: 3,
            amount: 1137,
            paymentMethod: "Cash On Delivery",
            name: "xxx",
            date: "2021-05-20",
          ),
        ],
      ),
      // RUNNING
      const Center(child: Text('Running Orders')),
      // COMPLETED
      const Center(child: Text('Completed Orders')),
    ];
  }

  void _onBottomNavTap(int index) {
    if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ComprehensiveProfilePage()),
      );
    } else {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade100,
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text('REGULAR ORDER'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'NEW'),
            Tab(text: 'RUNNING'),
            Tab(text: 'COMPLETED'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _buildTabViews(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        onTap: _onBottomNavTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Subscription',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
