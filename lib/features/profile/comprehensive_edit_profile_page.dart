import 'package:flutter/material.dart';
import '../../core/services/firebase_service.dart';
import '../../core/models/user_profile.dart';

class ComprehensiveEditProfilePage extends StatefulWidget {
  const ComprehensiveEditProfilePage({super.key});

  @override
  State<ComprehensiveEditProfilePage> createState() => _ComprehensiveEditProfilePageState();
}

class _ComprehensiveEditProfilePageState extends State<ComprehensiveEditProfilePage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final FirebaseService _firebaseService = FirebaseService();
  
  late TabController _tabController;
  bool _isLoading = false;
  bool _isLoadingProfile = true;
  UserProfile? _currentProfile;

  // Personal Details Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  DateTime? _selectedDateOfBirth;
  String? _selectedGender;
  final TextEditingController _profilePictureController = TextEditingController();
  final TextEditingController _governmentIdProofController = TextEditingController();
  final TextEditingController _idProofNumberController = TextEditingController();

  // Employment Info Controllers  
  final TextEditingController _agentIdController = TextEditingController();
  DateTime? _selectedJoiningDate;
  String? _selectedEmploymentStatus;
  final TextEditingController _adminAssignedController = TextEditingController();

  // Vehicle Details Controllers
  String? _selectedVehicleType;
  final TextEditingController _vehicleBrandController = TextEditingController();
  final TextEditingController _vehicleModelController = TextEditingController();
  final TextEditingController _vehiclePlateController = TextEditingController();
  final TextEditingController _drivingLicenseController = TextEditingController();
  final TextEditingController _rcBookController = TextEditingController();
  final TextEditingController _insuranceStatusController = TextEditingController();
  final TextEditingController _vehiclePhotoController = TextEditingController();

  // Device Info (mostly auto-filled)
  final TextEditingController _fcmTokenController = TextEditingController();
  DateTime? _lastLoginDate;
  bool _onlineStatus = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadUserProfile();
  }

  @override
  void dispose() {
    _tabController.dispose();
    // Personal Details
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _addressController.dispose();
    _profilePictureController.dispose();
    _governmentIdProofController.dispose();
    _idProofNumberController.dispose();
    // Employment Info
    _agentIdController.dispose();
    _adminAssignedController.dispose();
    // Vehicle Details
    _vehicleBrandController.dispose();
    _vehicleModelController.dispose();
    _vehiclePlateController.dispose();
    _drivingLicenseController.dispose();
    _rcBookController.dispose();
    _insuranceStatusController.dispose();
    _vehiclePhotoController.dispose();
    // Device Info
    _fcmTokenController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      setState(() => _isLoadingProfile = true);
      
      final profile = await _firebaseService.getCurrentUserProfile();
      if (profile != null) {
        _populateControllers(profile);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingProfile = false);
      }
    }
  }

  void _populateControllers(UserProfile profile) {
    setState(() {
      _currentProfile = profile;
      
      // Personal Details
      _nameController.text = profile.name;
      _emailController.text = profile.email;
      _mobileController.text = profile.mobile;
      _addressController.text = profile.address;
      _selectedDateOfBirth = profile.dateOfBirth;
      _selectedGender = profile.gender;
      _profilePictureController.text = profile.profilePictureUrl ?? '';
      _governmentIdProofController.text = profile.governmentIdProof ?? '';
      _idProofNumberController.text = profile.idProofNumber ?? '';
      
      // Employment Info
      _agentIdController.text = profile.agentId ?? '';
      _selectedJoiningDate = profile.joiningDate;
      _selectedEmploymentStatus = profile.employmentStatus ?? 'Active';
      _adminAssignedController.text = profile.adminAssigned ?? '';
      
      // Vehicle Details
      _selectedVehicleType = profile.vehicleType;
      _vehicleBrandController.text = profile.vehicleBrand ?? '';
      _vehicleModelController.text = profile.vehicleModel ?? '';
      _vehiclePlateController.text = profile.vehiclePlateNumber ?? '';
      _drivingLicenseController.text = profile.drivingLicenseNo ?? '';
      _rcBookController.text = profile.rcBookNo ?? '';
      _insuranceStatusController.text = profile.insuranceStatus ?? '';
      _vehiclePhotoController.text = profile.vehiclePhotoUrl ?? '';
      
      // Device Info
      _fcmTokenController.text = profile.fcmToken ?? '';
      _lastLoginDate = profile.lastLoginDate;
      _onlineStatus = profile.onlineStatus ?? false;
    });
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (_currentProfile != null) {
        final updatedProfile = _currentProfile!.copyWith(
          // Personal Details
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          mobile: _mobileController.text.trim(),
          address: _addressController.text.trim(),
          password: _passwordController.text.isNotEmpty ? _passwordController.text : null,
          dateOfBirth: _selectedDateOfBirth,
          gender: _selectedGender,
          profilePictureUrl: _profilePictureController.text.isNotEmpty ? _profilePictureController.text : null,
          governmentIdProof: _governmentIdProofController.text.isNotEmpty ? _governmentIdProofController.text : null,
          idProofNumber: _idProofNumberController.text.isNotEmpty ? _idProofNumberController.text : null,
          
          // Employment Info
          agentId: _agentIdController.text.isNotEmpty ? _agentIdController.text : null,
          joiningDate: _selectedJoiningDate,
          employmentStatus: _selectedEmploymentStatus,
          adminAssigned: _adminAssignedController.text.isNotEmpty ? _adminAssignedController.text : null,
          
          // Vehicle Details
          vehicleType: _selectedVehicleType,
          vehicleBrand: _vehicleBrandController.text.isNotEmpty ? _vehicleBrandController.text : null,
          vehicleModel: _vehicleModelController.text.isNotEmpty ? _vehicleModelController.text : null,
          vehiclePlateNumber: _vehiclePlateController.text.isNotEmpty ? _vehiclePlateController.text : null,
          drivingLicenseNo: _drivingLicenseController.text.isNotEmpty ? _drivingLicenseController.text : null,
          rcBookNo: _rcBookController.text.isNotEmpty ? _rcBookController.text : null,
          insuranceStatus: _insuranceStatusController.text.isNotEmpty ? _insuranceStatusController.text : null,
          vehiclePhotoUrl: _vehiclePhotoController.text.isNotEmpty ? _vehiclePhotoController.text : null,
          
          // Device Info
          fcmToken: _fcmTokenController.text.isNotEmpty ? _fcmTokenController.text : null,
          lastLoginDate: DateTime.now(), // Update last login to current time
          onlineStatus: _onlineStatus,
          
          updatedAt: DateTime.now(),
        );

        await _firebaseService.updateCurrentUserProfile(updatedProfile.toJson());

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('✅ Profile Updated Successfully!'),
                  SizedBox(height: 4),
                  Text('💾 Saved to Firebase Database', style: TextStyle(fontSize: 12)),
                  Text('👥 Visible to Admin Dashboard', style: TextStyle(fontSize: 12)),
                ],
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 4),
            ),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingProfile) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Profile')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comprehensive Profile'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.person), text: 'Personal'),
            Tab(icon: Icon(Icons.work), text: 'Employment'),
            Tab(icon: Icon(Icons.directions_car), text: 'Vehicle'),
            Tab(icon: Icon(Icons.devices), text: 'Device'),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildPersonalDetailsTab(),
            _buildEmploymentInfoTab(),
            _buildVehicleDetailsTab(),
            _buildDeviceInfoTab(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _updateProfile,
        icon: _isLoading 
            ? const SizedBox(
                width: 20, 
                height: 20, 
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.save),
        label: Text(_isLoading ? 'Updating...' : 'Update Profile'),
      ),
    );
  }

  Widget _buildPersonalDetailsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '👤 Personal Details',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name*',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
            validator: (value) => value?.isEmpty ?? true ? 'Name is required' : null,
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email Address*',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Email is required';
              if (!value!.contains('@')) return 'Enter valid email';
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _mobileController,
            decoration: const InputDecoration(
              labelText: 'Mobile Number*',
              prefixIcon: Icon(Icons.phone),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.phone,
            validator: (value) => value?.isEmpty ?? true ? 'Mobile is required' : null,
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _passwordController,
            decoration: const InputDecoration(
              labelText: 'Password (leave empty to keep current)',
              prefixIcon: Icon(Icons.lock),
              border: OutlineInputBorder(),
            ),
            obscureText: true,
          ),
          const SizedBox(height: 16),
          
          // Date of Birth
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today),
            title: const Text('Date of Birth'),
            subtitle: Text(_selectedDateOfBirth != null 
                ? '${_selectedDateOfBirth!.day}/${_selectedDateOfBirth!.month}/${_selectedDateOfBirth!.year}'
                : 'Not set'),
            trailing: const Icon(Icons.edit),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDateOfBirth ?? DateTime(1990),
                firstDate: DateTime(1950),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                setState(() => _selectedDateOfBirth = date);
              }
            },
          ),
          const Divider(),
          
          // Gender
          DropdownButtonFormField<String>(
            value: _selectedGender,
            decoration: const InputDecoration(
              labelText: 'Gender',
              prefixIcon: Icon(Icons.people),
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'Male', child: Text('Male')),
              DropdownMenuItem(value: 'Female', child: Text('Female')),
              DropdownMenuItem(value: 'Other', child: Text('Other')),
            ],
            onChanged: (value) => setState(() => _selectedGender = value),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _addressController,
            decoration: const InputDecoration(
              labelText: 'Address*',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            validator: (value) => value?.isEmpty ?? true ? 'Address is required' : null,
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _profilePictureController,
            decoration: const InputDecoration(
              labelText: 'Profile Picture URL',
              prefixIcon: Icon(Icons.image),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          
          // ID Verification Section
          const Text(
            '🆔 ID Verification',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          
          DropdownButtonFormField<String>(
            value: _governmentIdProofController.text.isNotEmpty ? _governmentIdProofController.text : null,
            decoration: const InputDecoration(
              labelText: 'Government ID Type*',
              prefixIcon: Icon(Icons.card_membership),
              border: OutlineInputBorder(),
              helperText: 'Required for verification',
            ),
            items: const [
              DropdownMenuItem(value: 'Aadhaar Card', child: Text('Aadhaar Card')),
              DropdownMenuItem(value: 'PAN Card', child: Text('PAN Card')),
              DropdownMenuItem(value: 'Driving License', child: Text('Driving License')),
              DropdownMenuItem(value: 'Voter ID', child: Text('Voter ID')),
              DropdownMenuItem(value: 'Passport', child: Text('Passport')),
            ],
            onChanged: (value) => setState(() => _governmentIdProofController.text = value ?? ''),
            validator: (value) => value?.isEmpty ?? true ? 'ID type is required for verification' : null,
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _idProofNumberController,
            decoration: const InputDecoration(
              labelText: 'ID Proof Number*',
              prefixIcon: Icon(Icons.numbers),
              border: OutlineInputBorder(),
              helperText: 'Enter your ID proof number',
            ),
            validator: (value) => value?.isEmpty ?? true ? 'ID proof number is required' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildEmploymentInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '💼 Employment Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _agentIdController,
            decoration: const InputDecoration(
              labelText: 'Agent ID / UID',
              prefixIcon: Icon(Icons.badge),
              border: OutlineInputBorder(),
              helperText: 'Auto-generated or admin assigned',
            ),
            readOnly: true, // Usually auto-generated
          ),
          const SizedBox(height: 16),
          
          // Joining Date
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.work_history),
            title: const Text('Joining Date'),
            subtitle: Text(_selectedJoiningDate != null 
                ? '${_selectedJoiningDate!.day}/${_selectedJoiningDate!.month}/${_selectedJoiningDate!.year}'
                : 'Not set'),
            trailing: const Icon(Icons.edit),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedJoiningDate ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                setState(() => _selectedJoiningDate = date);
              }
            },
          ),
          const Divider(),
          
          DropdownButtonFormField<String>(
            value: _selectedEmploymentStatus,
            decoration: const InputDecoration(
              labelText: 'Employment Status',
              prefixIcon: Icon(Icons.work),
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'Active', child: Text('Active')),
              DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
              DropdownMenuItem(value: 'On Leave', child: Text('On Leave')),
              DropdownMenuItem(value: 'Terminated', child: Text('Terminated')),
            ],
            onChanged: (value) => setState(() => _selectedEmploymentStatus = value),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _adminAssignedController,
            decoration: const InputDecoration(
              labelText: 'Admin Assigned',
              prefixIcon: Icon(Icons.admin_panel_settings),
              border: OutlineInputBorder(),
              helperText: 'Admin UID or name',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleDetailsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🚗 Vehicle Details',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Text(
            'If agent uses their own vehicle',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          
          DropdownButtonFormField<String>(
            value: _selectedVehicleType,
            decoration: const InputDecoration(
              labelText: 'Vehicle Type',
              prefixIcon: Icon(Icons.directions_car),
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'Bike', child: Text('Bike')),
              DropdownMenuItem(value: 'Scooter', child: Text('Scooter')),
              DropdownMenuItem(value: 'Car', child: Text('Car')),
              DropdownMenuItem(value: 'Bicycle', child: Text('Bicycle')),
            ],
            onChanged: (value) => setState(() => _selectedVehicleType = value),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _vehicleBrandController,
            decoration: const InputDecoration(
              labelText: 'Vehicle Brand',
              prefixIcon: Icon(Icons.branding_watermark),
              border: OutlineInputBorder(),
              hintText: 'e.g., Honda Activa',
            ),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _vehicleModelController,
            decoration: const InputDecoration(
              labelText: 'Vehicle Model',
              prefixIcon: Icon(Icons.model_training),
              border: OutlineInputBorder(),
              hintText: 'e.g., 2021',
            ),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _vehiclePlateController,
            decoration: const InputDecoration(
              labelText: 'Vehicle Plate Number',
              prefixIcon: Icon(Icons.confirmation_number),
              border: OutlineInputBorder(),
              hintText: 'e.g., KA-01-AB-1234',
            ),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _drivingLicenseController,
            decoration: const InputDecoration(
              labelText: 'Driving License No.',
              prefixIcon: Icon(Icons.credit_card),
              border: OutlineInputBorder(),
              hintText: 'e.g., DL1234567890123',
            ),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _rcBookController,
            decoration: const InputDecoration(
              labelText: 'RC Book No.',
              prefixIcon: Icon(Icons.description),
              border: OutlineInputBorder(),
              hintText: 'e.g., RC4567890123456',
            ),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _insuranceStatusController,
            decoration: const InputDecoration(
              labelText: 'Insurance Status',
              prefixIcon: Icon(Icons.security),
              border: OutlineInputBorder(),
              hintText: 'e.g., Valid till 2026',
            ),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _vehiclePhotoController,
            decoration: const InputDecoration(
              labelText: 'Vehicle Photo URL',
              prefixIcon: Icon(Icons.camera_alt),
              border: OutlineInputBorder(),
              helperText: 'Photo of vehicle for verification',
              hintText: 'Upload vehicle photo and paste URL',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📱 Device Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Text(
            'Auto-managed by the app',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _fcmTokenController,
            decoration: const InputDecoration(
              labelText: 'FCM Token',
              prefixIcon: Icon(Icons.notifications),
              border: OutlineInputBorder(),
              helperText: 'For push notifications',
            ),
            readOnly: true,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.access_time),
            title: const Text('Last Login Date'),
            subtitle: Text(_lastLoginDate != null 
                ? '${_lastLoginDate!.day}/${_lastLoginDate!.month}/${_lastLoginDate!.year} ${_lastLoginDate!.hour}:${_lastLoginDate!.minute}'
                : 'Never logged in'),
          ),
          const Divider(),
          
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Online Status'),
            subtitle: const Text('Currently online/offline'),
            value: _onlineStatus,
            onChanged: (value) => setState(() => _onlineStatus = value),
            secondary: Icon(
              _onlineStatus ? Icons.online_prediction : Icons.offline_bolt,
              color: _onlineStatus ? Colors.green : Colors.grey,
            ),
          ),
          
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ℹ️ Information',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('• FCM Token is automatically managed for push notifications'),
                  const Text('• Last Login Date updates automatically when you login'),
                  const Text('• Online Status can be manually controlled'),
                  const Text('• Device info helps admins monitor app usage'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}