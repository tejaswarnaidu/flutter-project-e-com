import 'package:flutter/material.dart';
import '../../core/services/firebase_service.dart';
import '../../core/models/user_profile.dart';

class AdminTestPage extends StatefulWidget {
  const AdminTestPage({super.key});

  @override
  State<AdminTestPage> createState() => _AdminTestPageState();
}

class _AdminTestPageState extends State<AdminTestPage> {
  final FirebaseService _firebaseService = FirebaseService();
  List<UserProfile> _agentProfiles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAgentProfiles();
  }

  Future<void> _loadAgentProfiles() async {
    try {
      setState(() => _isLoading = true);
      final profiles = await _firebaseService.getAllAgentProfiles();
      setState(() {
        _agentProfiles = profiles;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading profiles: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard - Delivery Agents'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAgentProfiles,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _agentProfiles.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No delivery agents found'),
                      SizedBox(height: 8),
                      Text('Agents will appear here after registration'),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.green.shade50,
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          Text(
                            '${_agentProfiles.length} Active Delivery Agents',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _agentProfiles.length,
                        itemBuilder: (context, index) {
                          final profile = _agentProfiles[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: ExpansionTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue.shade100,
                                child: Text(
                                  profile.name.isNotEmpty
                                      ? profile.name[0].toUpperCase()
                                      : 'A',
                                  style: TextStyle(
                                    color: Colors.blue.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                profile.name,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('📧 ${profile.email}'),
                                  Text('📱 ${profile.mobile}'),
                                  if (profile.agentId != null)
                                    Text('🆔 Agent ID: ${profile.agentId}'),
                                ],
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildDetailSection('Personal Details', [
                                        if (profile.address.isNotEmpty) '📍 Address: ${profile.address}',
                                        if (profile.dateOfBirth != null) '🎂 DOB: ${profile.dateOfBirth!.day}/${profile.dateOfBirth!.month}/${profile.dateOfBirth!.year}',
                                        if (profile.gender != null) '👤 Gender: ${profile.gender}',
                                        if (profile.governmentIdProof != null) '🆔 ID Proof: ${profile.governmentIdProof}',
                                        if (profile.idProofNumber != null) '📄 ID Number: ${profile.idProofNumber}',
                                      ]),
                                      const SizedBox(height: 12),
                                      _buildDetailSection('Employment Info', [
                                        if (profile.joiningDate != null) '📅 Joined: ${profile.joiningDate!.day}/${profile.joiningDate!.month}/${profile.joiningDate!.year}',
                                        if (profile.employmentStatus != null) '💼 Status: ${profile.employmentStatus}',
                                        if (profile.adminAssigned != null) '👨‍💼 Admin: ${profile.adminAssigned}',
                                      ]),
                                      const SizedBox(height: 12),
                                      _buildDetailSection('Vehicle Details', [
                                        if (profile.vehicleType != null) '🚗 Type: ${profile.vehicleType}',
                                        if (profile.vehicleBrand != null) '🏷️ Brand: ${profile.vehicleBrand}',
                                        if (profile.vehicleModel != null) '📋 Model: ${profile.vehicleModel}',
                                        if (profile.vehiclePlateNumber != null) '🔢 Plate: ${profile.vehiclePlateNumber}',
                                        if (profile.drivingLicenseNo != null) '📜 License: ${profile.drivingLicenseNo}',
                                        if (profile.rcBookNo != null) '📘 RC Book: ${profile.rcBookNo}',
                                        if (profile.insuranceStatus != null) '🛡️ Insurance: ${profile.insuranceStatus}',
                                      ]),
                                      const SizedBox(height: 12),
                                      _buildDetailSection('Device Info', [
                                        if (profile.lastLoginDate != null) '⏰ Last Login: ${profile.lastLoginDate!.day}/${profile.lastLoginDate!.month}/${profile.lastLoginDate!.year}',
                                        if (profile.onlineStatus != null) '🟢 Online: ${profile.onlineStatus! ? "Yes" : "No"}',
                                        if (profile.fcmToken != null) '📱 FCM: ${profile.fcmToken!.length > 20 ? profile.fcmToken!.substring(0, 20) + "..." : profile.fcmToken!}',
                                      ]),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildDetailSection(String title, List<String> details) {
    if (details.isEmpty) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 4),
        ...details.map((detail) => Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 2),
          child: Text(detail),
        )),
      ],
    );
  }
}