import 'package:flutter/material.dart';
import 'edit_profile_page.dart';
import 'comprehensive_edit_profile_page.dart';
import '../../core/services/firebase_service.dart';
import '../../core/services/wallet_service.dart';
import '../../core/models/user_profile.dart';
import '../../core/models/wallet_transaction.dart';
import '../wallet/wallet_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirebaseService _firebaseService = FirebaseService();
  final WalletService _walletService = WalletService();
  bool isAvailable = true;
  bool _isLoading = true;
  UserProfile? _userProfile;
  Map<String, dynamic> _stats = {};
  AgentWallet? _wallet;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);
    
    try {
      print('🔄 Loading profile data...');
      final profile = await _firebaseService.getCurrentUserProfile();
      
      if (profile != null) {
        print('✅ Profile loaded successfully:');
        print('   Name: ${profile.name}');
        print('   Email: ${profile.email}');
        print('   Mobile: ${profile.mobile}');
        print('   Address: ${profile.address}');
        print('   Agent ID: ${profile.agentId}');
        print('   Stats: ${profile.stats}');
        
        setState(() {
          _userProfile = profile;
          isAvailable = profile.isAvailable;
          _stats = profile.stats ?? {};
        });
        
        // Load wallet data
        try {
          final agentId = profile.agentId ?? 'current_agent';
          final wallet = await _walletService.getWallet(agentId);
          setState(() {
            _wallet = wallet;
          });
          print('✅ Wallet data loaded for agent: $agentId');
        } catch (walletError) {
          print('⚠️ Could not load wallet data: $walletError');
        }
      } else {
        print('❌ No profile found');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No profile data found. Please login again.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      print('❌ Error loading profile: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleAvailability(bool value) async {
    setState(() => isAvailable = value);
    
    try {
      if (_userProfile != null) {
        await _firebaseService.updateUserAvailabilityStatus(_userProfile!.id, value);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(value ? 'You are now available for delivery' : 'You are now unavailable'),
            backgroundColor: value ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      // Revert the state if the update fails
      setState(() => isAvailable = !value);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating status: $e')),
      );
    }
  }

  Future<void> _logout() async {
    try {
      await _firebaseService.signOut();
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error logging out: $e')),
      );
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return 'N/A';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ComprehensiveEditProfilePage()),
              );
              if (result != null) {
                _loadProfileData(); // Reload data after editing
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.pink.shade100,
                  child: Text(
                    _userProfile?.name.isNotEmpty == true 
                        ? _userProfile!.name[0].toUpperCase()
                        : 'A',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _userProfile?.name ?? 'Agent Name',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _userProfile?.email ?? 'agent@example.com',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildUserDetailsCard(),
          const SizedBox(height: 20),
          _buildVehicleDetailsCard(),
          const SizedBox(height: 20),
          _buildDeliveryStatusCard(),
          const SizedBox(height: 20),
          _buildWalletCard(),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 1.2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildStatCard(
                title: 'Completed',
                icon: Icons.shopping_basket,
                value: (_stats['completedOrders'] ?? 0).toString(),
                color: Colors.green,
              ),
              _buildStatCard(
                title: 'Reject Order',
                icon: Icons.store_mall_directory,
                value: (_stats['rejectedOrders'] ?? 0).toString(),
                color: Colors.red,
              ),
              _buildStatCard(
                title: 'Total Sale',
                icon: Icons.account_balance_wallet,
                value: '\$${(_stats['totalSales'] ?? 0.0).toStringAsFixed(2)}',
                color: Colors.orange,
              ),
              _buildStatCard(
                title: 'Receive Order',
                icon: Icons.shopping_bag,
                value: (_stats['receivedOrders'] ?? 0).toString(),
                color: Colors.blue,
              ),
              _buildStatCard(
                title: 'Subscription Order',
                icon: Icons.phone_android,
                value: (_stats['subscriptionOrders'] ?? 0).toString(),
                color: Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserDetailsCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue, size: 28),
                const SizedBox(width: 12),
                Text(
                  'User Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow(Icons.email, 'Email', _userProfile?.email ?? 'N/A'),
            _buildDetailRow(Icons.phone, 'Mobile', _userProfile?.mobile ?? 'N/A'),
            _buildDetailRow(Icons.location_on, 'Address', _userProfile?.address ?? 'N/A'),
            _buildDetailRow(Icons.badge, 'Agent ID', _userProfile?.agentId ?? 'N/A'),
            _buildDetailRow(Icons.calendar_today, 'Joining Date', _formatDate(_userProfile?.joiningDate)),
            _buildDetailRow(Icons.update, 'Last Login', _formatDate(_userProfile?.lastLoginDate)),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleDetailsCard() {
    final hasVehicleInfo = _userProfile?.vehicleType != null ||
        _userProfile?.vehicleBrand != null ||
        _userProfile?.vehicleModel != null ||
        _userProfile?.vehiclePlateNumber != null ||
        _userProfile?.drivingLicenseNo != null;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.directions_car, color: Colors.green, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Vehicle Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.green.shade800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.grey),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ComprehensiveEditProfilePage(),
                      ),
                    );
                    if (result != null) {
                      _loadProfileData(); // Reload data after editing
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (hasVehicleInfo) ...[
              if (_userProfile?.vehicleType != null)
                _buildDetailRow(Icons.directions_car, 'Vehicle Type', _userProfile!.vehicleType!),
              if (_userProfile?.vehicleBrand != null)
                _buildDetailRow(Icons.branding_watermark, 'Vehicle Brand', _userProfile!.vehicleBrand!),
              if (_userProfile?.vehicleModel != null)
                _buildDetailRow(Icons.model_training, 'Vehicle Model', _userProfile!.vehicleModel!),
              if (_userProfile?.vehiclePlateNumber != null)
                _buildDetailRow(Icons.confirmation_number, 'Plate Number', _userProfile!.vehiclePlateNumber!),
              if (_userProfile?.drivingLicenseNo != null)
                _buildDetailRow(Icons.credit_card, 'Driving License', _userProfile!.drivingLicenseNo!),
              if (_userProfile?.rcBookNo != null)
                _buildDetailRow(Icons.description, 'RC Book No.', _userProfile!.rcBookNo!),
              if (_userProfile?.insuranceStatus != null)
                _buildDetailRow(Icons.security, 'Insurance Status', _userProfile!.insuranceStatus!),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey.shade600),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No vehicle information added',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap the edit icon to add your vehicle details',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletCard() {
    final balance = _wallet?.balance ?? 0.0;
    final totalEarned = _wallet?.totalEarned ?? 0.0;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade400, Colors.green.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Text(
                'My Wallet',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Material(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const WalletPage()),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '₹${balance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Current Balance',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Earned',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '₹${totalEarned.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const WalletPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.green.shade600,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('View Details', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryStatusCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_shipping, color: Colors.blue, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Delivery Status',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _buildDetailRow(Icons.check_circle, 'Availability', isAvailable ? 'Available for Delivery' : 'Unavailable for Delivery'),
                ),
                Switch(
                  value: isAvailable,
                  activeColor: Colors.green,
                  onChanged: _toggleAvailability,
                ),
              ],
            ),
            _buildDetailRow(Icons.schedule, 'Last Delivery', _userProfile?.lastDeliveryAt != null ? _formatDate(_userProfile!.lastDeliveryAt) : 'N/A'),
            _buildDetailRow(Icons.directions_car, 'Current Delivery', _userProfile?.currentDeliveryAt != null ? _formatDate(_userProfile!.currentDeliveryAt) : 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required IconData icon,
    required String value,
    required Color color,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
