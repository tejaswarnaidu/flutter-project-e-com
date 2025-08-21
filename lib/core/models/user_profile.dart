import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final String address;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? fcmToken;
  final Map<String, dynamic>? stats;

  // 1. Personal Details
  final String? password; // Hashed password
  final DateTime? dateOfBirth;
  final String? gender; // Male/Female/Other
  final String? profilePictureUrl;
  final String? governmentIdProof; // Government ID for verification
  final String? idProofNumber; // ID proof number (Aadhaar, PAN, etc.)

  // 2. Employment Info
  final String? agentId; // Auto-generated or assigned
  final DateTime? joiningDate;
  final String? employmentStatus; // Active/Inactive
  final String? adminAssigned; // Admin UID or name

  // 3. Vehicle Details
  final String? vehicleType; // Bike/Scooter/Car
  final String? vehicleBrand; // Honda Activa
  final String? vehicleModel; // 2021
  final String? vehiclePlateNumber; // KA-01-AB-1234
  final String? drivingLicenseNo; // DL1234567890123
  final String? rcBookNo; // RC4567890123456
  final String? insuranceStatus; // Valid till 2026
  final String? vehiclePhotoUrl; // Photo of the vehicle for verification

  // 4. Device Info
  final DateTime? lastLoginDate; // Auto-filled
  final bool? onlineStatus; // true/false

  // 5. Delivery Info
  final DateTime? lastDeliveryAt; // Last delivery timestamp
  final DateTime? currentDeliveryAt; // Current delivery timestamp

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.address,
    this.isAvailable = true,
    required this.createdAt,
    required this.updatedAt,
    this.fcmToken,
    this.stats,
    // Personal Details
    this.password,
    this.dateOfBirth,
    this.gender,
    this.profilePictureUrl,
    this.governmentIdProof,
    this.idProofNumber,
    // Employment Info
    this.agentId,
    this.joiningDate,
    this.employmentStatus,
    this.adminAssigned,
    // Vehicle Details
    this.vehicleType,
    this.vehicleBrand,
    this.vehicleModel,
    this.vehiclePlateNumber,
    this.drivingLicenseNo,
    this.rcBookNo,
    this.insuranceStatus,
    this.vehiclePhotoUrl,
    // Device Info
    this.lastLoginDate,
    this.onlineStatus,
    // Delivery Info
    this.lastDeliveryAt,
    this.currentDeliveryAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      address: json['address'] ?? '',
      isAvailable: json['isAvailable'] ?? true,
      createdAt: json['createdAt'] is Timestamp 
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: json['updatedAt'] is Timestamp
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      fcmToken: json['fcmToken'],
      stats: json['stats'] != null ? Map<String, dynamic>.from(json['stats']) : null,
      // Personal Details
      password: json['password'],
      dateOfBirth: json['dateOfBirth'] is Timestamp
          ? (json['dateOfBirth'] as Timestamp).toDate()
          : null,
      gender: json['gender'],
      profilePictureUrl: json['profilePictureUrl'],
      governmentIdProof: json['governmentIdProof'],
      idProofNumber: json['idProofNumber'],
      // Employment Info
      agentId: json['agentId'],
      joiningDate: json['joiningDate'] is Timestamp
          ? (json['joiningDate'] as Timestamp).toDate()
          : null,
      employmentStatus: json['employmentStatus'],
      adminAssigned: json['adminAssigned'],
      // Vehicle Details
      vehicleType: json['vehicleType'],
      vehicleBrand: json['vehicleBrand'],
      vehicleModel: json['vehicleModel'],
      vehiclePlateNumber: json['vehiclePlateNumber'],
      drivingLicenseNo: json['drivingLicenseNo'],
      rcBookNo: json['rcBookNo'],
      insuranceStatus: json['insuranceStatus'],
      vehiclePhotoUrl: json['vehiclePhotoUrl'],
      // Device Info
      lastLoginDate: json['lastLoginDate'] is Timestamp
          ? (json['lastLoginDate'] as Timestamp).toDate()
          : null,
      onlineStatus: json['onlineStatus'],
      // Delivery Info
      lastDeliveryAt: json['lastDeliveryAt'] is Timestamp
          ? (json['lastDeliveryAt'] as Timestamp).toDate()
          : null,
      currentDeliveryAt: json['currentDeliveryAt'] is Timestamp
          ? (json['currentDeliveryAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'mobile': mobile,
      'address': address,
      'isAvailable': isAvailable,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'fcmToken': fcmToken,
      'stats': stats,
      // Personal Details
      'password': password,
      'dateOfBirth': dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'gender': gender,
      'profilePictureUrl': profilePictureUrl,
      'governmentIdProof': governmentIdProof,
      'idProofNumber': idProofNumber,
      // Employment Info
      'agentId': agentId,
      'joiningDate': joiningDate != null ? Timestamp.fromDate(joiningDate!) : null,
      'employmentStatus': employmentStatus,
      'adminAssigned': adminAssigned,
      // Vehicle Details
      'vehicleType': vehicleType,
      'vehicleBrand': vehicleBrand,
      'vehicleModel': vehicleModel,
      'vehiclePlateNumber': vehiclePlateNumber,
      'drivingLicenseNo': drivingLicenseNo,
      'rcBookNo': rcBookNo,
      'insuranceStatus': insuranceStatus,
      'vehiclePhotoUrl': vehiclePhotoUrl,
      // Device Info
      'lastLoginDate': lastLoginDate != null ? Timestamp.fromDate(lastLoginDate!) : null,
      'onlineStatus': onlineStatus,
      // Delivery Info
      'lastDeliveryAt': lastDeliveryAt != null ? Timestamp.fromDate(lastDeliveryAt!) : null,
      'currentDeliveryAt': currentDeliveryAt != null ? Timestamp.fromDate(currentDeliveryAt!) : null,
    };
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? mobile,
    String? address,
    bool? isAvailable,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? fcmToken,
    Map<String, dynamic>? stats,
    String? password,
    DateTime? dateOfBirth,
    String? gender,
    String? profilePictureUrl,
    String? governmentIdProof,
    String? idProofNumber,
    String? agentId,
    DateTime? joiningDate,
    String? employmentStatus,
    String? adminAssigned,
    String? vehicleType,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehiclePlateNumber,
    String? drivingLicenseNo,
    String? rcBookNo,
    String? insuranceStatus,
    String? vehiclePhotoUrl,
    DateTime? lastLoginDate,
    bool? onlineStatus,
    DateTime? lastDeliveryAt,
    DateTime? currentDeliveryAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      address: address ?? this.address,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      fcmToken: fcmToken ?? this.fcmToken,
      stats: stats ?? this.stats,
      password: password ?? this.password,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      governmentIdProof: governmentIdProof ?? this.governmentIdProof,
      idProofNumber: idProofNumber ?? this.idProofNumber,
      agentId: agentId ?? this.agentId,
      joiningDate: joiningDate ?? this.joiningDate,
      employmentStatus: employmentStatus ?? this.employmentStatus,
      adminAssigned: adminAssigned ?? this.adminAssigned,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleBrand: vehicleBrand ?? this.vehicleBrand,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehiclePlateNumber: vehiclePlateNumber ?? this.vehiclePlateNumber,
      drivingLicenseNo: drivingLicenseNo ?? this.drivingLicenseNo,
      rcBookNo: rcBookNo ?? this.rcBookNo,
      insuranceStatus: insuranceStatus ?? this.insuranceStatus,
      vehiclePhotoUrl: vehiclePhotoUrl ?? this.vehiclePhotoUrl,
      lastLoginDate: lastLoginDate ?? this.lastLoginDate,
      onlineStatus: onlineStatus ?? this.onlineStatus,
      lastDeliveryAt: lastDeliveryAt ?? this.lastDeliveryAt,
      currentDeliveryAt: currentDeliveryAt ?? this.currentDeliveryAt,
    );
  }
}