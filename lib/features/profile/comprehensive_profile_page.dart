import 'package:flutter/material.dart';
import 'comprehensive_edit_profile_page.dart';
import '../../core/services/firebase_service.dart';
import '../../core/models/user_profile.dart';

class ComprehensiveProfilePage extends StatefulWidget {
  const ComprehensiveProfilePage({super.key});

  @override
  State<ComprehensiveProfilePage> createState() => _ComprehensiveProfilePageState();
}

class _ComprehensiveProfilePageState extends State<ComprehensiveProfilePage> {
  final FirebaseService _firebaseService = FirebaseService();
  bool isAvailable = true;
  bool _isLoading = true;
  UserProfile? _userProfile;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);
    
    try {
      final profile = await _firebaseService.getCurrentUserProfile();
      if (profile != null) {
        setState(() {
          _userProfile = profile;
          isAvailable = profile.isAvailable;
          _stats = profile.stats ?? {};
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _toggleAvailability(bool value) async {
    setState(() => isAvailable = value);
    
    try {
      if (_userProfile != null) {
        await _firebaseService.updateUserAvailabilityStatus(_userProfile!.id, value);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(value ? 'You are now available' : 'You are now unavailable'),
            backgroundColor: value ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      setState(() => isAvailable = !value); // Revert on error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating availability: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Agent Profile')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_userProfile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Agent Profile')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('Profile not found'),
              Text('Please try logging in again'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agent Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ComprehensiveEditProfilePage(),
                ),
              ).then((_) => _loadProfileData()); // Reload when returning
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadProfileData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildProfileHeader(),
              const SizedBox(height: 24),
              _buildAvailabilityToggle(),
              const SizedBox(height: 24),
              _buildPersonalDetailsSection(),
              const SizedBox(height: 16),
              _buildEmploymentInfoSection(),
              const SizedBox(height: 16),
              _buildVehicleDetailsSection(),
              const SizedBox(height: 16),
              _buildDeviceInfoSection(),
              const SizedBox(height: 16),
              _buildStatsSection(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundImage: _userProfile!.profilePictureUrl != null && _userProfile!.profilePictureUrl!.isNotEmpty
                  ? NetworkImage(_userProfile!.profilePictureUrl!)
                  : null,
              child: _userProfile!.profilePictureUrl == null || _userProfile!.profilePictureUrl!.isEmpty
                  ? Text(
                      _userProfile!.name.isNotEmpty ? _userProfile!.name[0].toUpperCase() : 'A',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _userProfile!.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _userProfile!.email,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  if (_userProfile!.agentId != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'ID: ${_userProfile!.agentId}',
                      style: const TextStyle(fontSize: 12, color: Colors.blue),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: (_userProfile!.employmentStatus == 'Active') ? Colors.green : Colors.orange,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _userProfile!.employmentStatus ?? 'Active',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailabilityToggle() {
    return Card(
      child: SwitchListTile(
        title: const Text('Available for Orders'),
        subtitle: Text(isAvailable ? 'You can receive new orders' : 'You will not receive new orders'),
        value: isAvailable,
        onChanged: _toggleAvailability,
        secondary: Icon(
          isAvailable ? Icons.check_circle : Icons.pause_circle,
          color: isAvailable ? Colors.green : Colors.orange,
        ),
      ),
    );
  }

  Widget _buildPersonalDetailsSection() {
    return _buildExpandableSection(
      title: '👤 Personal Details',
      icon: Icons.person,
      children: [
        _buildInfoTile('Full Name', _userProfile!.name, Icons.person),
        _buildInfoTile('Email', _userProfile!.email, Icons.email),
        _buildInfoTile('Mobile', _userProfile!.mobile, Icons.phone),
        if (_userProfile!.dateOfBirth != null)
          _buildInfoTile(
            'Date of Birth', 
            '${_userProfile!.dateOfBirth!.day}/${_userProfile!.dateOfBirth!.month}/${_userProfile!.dateOfBirth!.year}',
            Icons.calendar_today,
          ),
        if (_userProfile!.gender != null)
          _buildInfoTile('Gender', _userProfile!.gender!, Icons.people),
        _buildInfoTile('Address', _userProfile!.address, Icons.location_on),
        if (_userProfile!.governmentIdProof != null)
          _buildInfoTile('ID Type', _userProfile!.governmentIdProof!, Icons.card_membership),
        if (_userProfile!.idProofNumber != null)
          _buildInfoTile('ID Number', _userProfile!.idProofNumber!, Icons.numbers),
      ],
    );
  }

  Widget _buildEmploymentInfoSection() {
    return _buildExpandableSection(
      title: '💼 Employment Information',
      icon: Icons.work,
      children: [
        if (_userProfile!.agentId != null)
          _buildInfoTile('Agent ID', _userProfile!.agentId!, Icons.badge),
        if (_userProfile!.joiningDate != null)
          _buildInfoTile(
            'Joining Date',
            '${_userProfile!.joiningDate!.day}/${_userProfile!.joiningDate!.month}/${_userProfile!.joiningDate!.year}',
            Icons.work_history,
          ),
        _buildInfoTile('Employment Status', _userProfile!.employmentStatus ?? 'Active', Icons.work),
        if (_userProfile!.adminAssigned != null)
          _buildInfoTile('Admin Assigned', _userProfile!.adminAssigned!, Icons.admin_panel_settings),
      ],
    );
  }

  Widget _buildVehicleDetailsSection() {
    final hasVehicleInfo = _userProfile!.vehicleType != null ||
        _userProfile!.vehicleBrand != null ||
        _userProfile!.vehicleModel != null ||
        _userProfile!.vehiclePlateNumber != null ||
        _userProfile!.drivingLicenseNo != null ||
        _userProfile!.rcBookNo != null ||
        _userProfile!.insuranceStatus != null ||
        _userProfile!.vehiclePhotoUrl != null;

    return _buildExpandableSection(
      title: '🚗 Vehicle Details',
      icon: Icons.directions_car,
      children: hasVehicleInfo ? [
        if (_userProfile!.vehicleType != null)
          _buildInfoTile('Vehicle Type', _userProfile!.vehicleType!, Icons.directions_car),
        if (_userProfile!.vehicleBrand != null)
          _buildInfoTile('Vehicle Brand', _userProfile!.vehicleBrand!, Icons.branding_watermark),
        if (_userProfile!.vehicleModel != null)
          _buildInfoTile('Vehicle Model', _userProfile!.vehicleModel!, Icons.model_training),
        if (_userProfile!.vehiclePlateNumber != null)
          _buildInfoTile('Plate Number', _userProfile!.vehiclePlateNumber!, Icons.confirmation_number),
        if (_userProfile!.drivingLicenseNo != null)
          _buildInfoTile('Driving License', _userProfile!.drivingLicenseNo!, Icons.credit_card),
        if (_userProfile!.rcBookNo != null)
          _buildInfoTile('RC Book No.', _userProfile!.rcBookNo!, Icons.description),
        if (_userProfile!.insuranceStatus != null)
          _buildInfoTile('Insurance Status', _userProfile!.insuranceStatus!, Icons.security),
        if (_userProfile!.vehiclePhotoUrl != null)
          _buildInfoTile('Vehicle Photo', 'Photo Available', Icons.camera_alt),
      ] : [
        const ListTile(
          leading: Icon(Icons.info, color: Colors.grey),
          title: Text('No vehicle information added'),
          subtitle: Text('Tap edit to add vehicle details'),
        ),
      ],
    );
  }

  Widget _buildDeviceInfoSection() {
    return _buildExpandableSection(
      title: '📱 Device Information',
      icon: Icons.devices,
      children: [
        if (_userProfile!.fcmToken != null)
          _buildInfoTile(
            'FCM Token', 
            _userProfile!.fcmToken!.length > 20 
              ? '${_userProfile!.fcmToken!.substring(0, 20)}...' 
              : _userProfile!.fcmToken!, 
            Icons.notifications
          ),
        if (_userProfile!.lastLoginDate != null)
          _buildInfoTile(
            'Last Login',
            '${_userProfile!.lastLoginDate!.day}/${_userProfile!.lastLoginDate!.month}/${_userProfile!.lastLoginDate!.year} ${_userProfile!.lastLoginDate!.hour}:${_userProfile!.lastLoginDate!.minute}',
            Icons.access_time,
          ),
        _buildInfoTile(
          'Online Status',
          _userProfile!.onlineStatus == true ? 'Online' : 'Offline',
          _userProfile!.onlineStatus == true ? Icons.online_prediction : Icons.offline_bolt,
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.analytics, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  '📊 Performance Stats',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 2,
              children: [
                _buildStatCard('Completed Orders', '${_stats['completedOrders'] ?? 0}', Colors.green),
                _buildStatCard('Rejected Orders', '${_stats['rejectedOrders'] ?? 0}', Colors.red),
                _buildStatCard('Total Sales', '₹${_stats['totalSales'] ?? 0}', Colors.blue),
                _buildStatCard('Received Orders', '${_stats['receivedOrders'] ?? 0}', Colors.purple),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      child: ExpansionTile(
        leading: Icon(icon),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: children,
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16)),
      dense: true,
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}