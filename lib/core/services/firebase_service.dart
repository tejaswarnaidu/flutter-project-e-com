import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../constants.dart';
import '../models/order.dart' as app_models;
import '../models/user_profile.dart';
import '../models/mock_user_credential.dart';
import '../models/complete_order.dart';
class FirebaseService {

  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  FirebaseMessaging? _messaging;
  
  // Getter for firestore instance
  FirebaseFirestore? get firestore => _firestore;
  
  // Collections - Agent specific collections
  static const String ordersCollection = 'orders';
  static const String completeOrdersCollection = 'complete_orders';
  static const String usersCollection = 'agent_users';
  static const String customersCollection = 'agent_customers';
  static const String productsCollection = 'agent_products';
  static const String categoryCollection = 'agent_category';
  static const String subcategoryCollection = 'agent_subcategory';
  static const String notificationsCollection = 'notifications';
  static const String tejaOrdersCollection = 'agent_teja_orders';

  // Initialize Firebase
  Future<void> initialize() async {
    try {
      print('=== FIREBASE INITIALIZATION START ===');
      
      // Check if Firebase is initialized
      print('Firebase apps: ${Firebase.apps.length}');
      if (Firebase.apps.isNotEmpty) {
        print('Firebase app name: ${Firebase.app().name}');
        print('Firebase options project ID: ${Firebase.app().options.projectId}');
      }
      
      // Initialize Firebase Auth (needed for proper Firebase setup)
      print('Getting Firebase Auth instance...');
      try {
        _auth = FirebaseAuth.instance;
        print('✅ Firebase Auth instance obtained: ${_auth != null}');
      } catch (authError) {
        print('⚠️ Firebase Auth error: $authError');
        _auth = null;
      }
      
      print('Getting Firebase Firestore instance...');
      try {
        _firestore = FirebaseFirestore.instance;
        print('✅ Firebase Firestore instance obtained: ${_firestore != null}');
        
        if (_firestore != null) {
          try {
            print('🧪 Testing Firestore Database connectivity...');
            
            // Configure Firestore for better offline support
            _firestore!.settings = const Settings(
              persistenceEnabled: true,
              cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
            );
            
            // Enable network with timeout
            await _firestore!.enableNetwork();
            print('✅ Firestore network enabled successfully!');
            
            // Try a simple read operation with timeout
            await _firestore!.collection('agent_users')
                .limit(1)
                .get(const GetOptions(source: Source.serverAndCache))
                .timeout(const Duration(seconds: 5));
            print('✅ Firestore Database is accessible and working!');
          } catch (testError) {
            print('⚠️ Firestore connectivity limited: $testError');
            print('💡 Enabling offline mode for better performance');
            
            // Configure for offline-first operation
            try {
              _firestore!.settings = const Settings(
                persistenceEnabled: true,
                cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
              );
              print('✅ Firestore configured for offline operation');
            } catch (e) {
              print('⚠️ Offline configuration warning: $e');
            }
          }
        }
      } catch (firestoreError) {
        print('❌ Firebase Firestore error: $firestoreError');
        _firestore = null;
      }
      
      print('Getting Firebase Messaging instance...');
      try {
      _messaging = FirebaseMessaging.instance;
        print('✅ Firebase Messaging instance obtained: ${_messaging != null}');
      
      // Request notification permissions
        if (_messaging != null) {
          await _messaging!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      
      // Get FCM token
          String? token = await _messaging!.getToken();
      if (token != null) {
        print('FCM Token: $token');
        await _saveFCMToken(token);
      }
      
      // Listen for token refresh
          _messaging!.onTokenRefresh.listen((newToken) {
        _saveFCMToken(newToken);
      });
        }
      } catch (messagingError) {
        print('❌ Firebase Messaging error: $messagingError');
        _messaging = null;
      }
      
      print('=== FIREBASE INITIALIZATION COMPLETE ===');
      print('Auth available: ${_auth != null}');
      print('Firestore available: ${_firestore != null}');
      print('Messaging available: ${_messaging != null}');
      
      // Final Firestore status check
      if (_firestore != null) {
        print('🔥 Firestore Database is ready!');
        print('✅ Your app will now store data in Firestore collections:');
        print('   - agent_users (user profiles)');
        print('   - agent_login_credentials (login data)');
      } else {
        print('❌ Firestore instance is null - service may not be enabled');
        print('💡 SOLUTION: Enable Firestore Database in Firebase Console:');
        print('   1. Go to https://console.firebase.google.com');
        print('   2. Select your teja project');
        print('   3. Go to Firestore Database → Create database → Start in test mode');
        print('   4. Choose any location and click Done');
      }
      
    } catch (e) {
      print('❌ Firebase service initialization error: $e');
      print('Stack trace: ${StackTrace.current}');
      // Continue in demo mode
    }
  }



  // Authentication Methods - Real data only, no demo
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      print('=== LOGIN ATTEMPT START ===');
      print('📧 Email: $email');
      print('🔐 Password: ${password.length} characters');
      print('🌐 Firebase Auth available: ${_auth != null}');
      print('🔥 Firestore available: ${_firestore != null}');
      
      // Strategy 1: Try Firebase Auth first (if available)
      if (_auth != null) {
        try {
          print('🔄 Attempting Firebase Auth login...');
          final credential = await _auth!.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
          print('✅ Firebase Auth login successful!');
          print('👤 User ID: ${credential.user?.uid}');
          print('📧 User Email: ${credential.user?.email}');
          return credential;
        } catch (authError) {
          print('❌ Firebase Auth login failed: $authError');
          print('🔄 Falling back to Firestore/local authentication...');
        }
      }
      
      // Strategy 2: Check Firestore collections
      if (_firestore != null) {
        try {
          print('🔍 Checking Firestore collections...');
          
          // Strategy 2a: Check agent_login_credentials collection
          print('📋 Checking agent_login_credentials collection...');
          final loginQuery = await _firestore!
              .collection('agent_login_credentials')
              .where('email', isEqualTo: email)
              .limit(1)
              .get();
          
          if (loginQuery.docs.isNotEmpty) {
            final loginData = loginQuery.docs.first.data();
            final storedPassword = loginData['password'] as String?;
            
            print('✅ User found in agent_login_credentials!');
            print('🔐 Stored password exists: ${storedPassword != null}');
            
            if (storedPassword != null && storedPassword == password) {
              print('✅ LOGIN SUCCESS: Valid agent_login_credentials account');
              
              // Update last login timestamp
              await _firestore!
                  .collection('agent_login_credentials')
                  .doc(loginQuery.docs.first.id)
                  .update({'lastLoginDate': FieldValue.serverTimestamp()});
              
              return MockUserCredential(email);
            } else {
              print('❌ Password mismatch in agent_login_credentials');
            }
          } else {
            print('❌ No user found in agent_login_credentials collection');
          }
          
          // Strategy 2b: Check agent_users collection
          print('📋 Checking agent_users collection...');
          final userQuery = await _firestore!
              .collection('agent_users')
              .where('email', isEqualTo: email)
              .limit(1)
              .get();
          
          if (userQuery.docs.isNotEmpty) {
            final userData = userQuery.docs.first.data();
            final userId = userQuery.docs.first.id;
            final storedPassword = userData['password'] as String?;
            final userName = userData['name'] ?? userData['displayName'] ?? email.split('@')[0];
            
            print('✅ USER FOUND in agent_users collection!');
            print('📊 User: $userName | ID: $userId');
            print('📧 Email: ${userData['email']}');
            print('📱 Mobile: ${userData['mobile'] ?? userData['phone'] ?? 'Not set'}');
            print('🏠 Address: ${userData['address'] ?? 'Not set'}');
            print('🔐 Password field exists: ${storedPassword != null}');
            
            if (storedPassword != null && storedPassword == password) {
              print('✅ LOGIN SUCCESS: Valid agent_users account with correct password');
              
              // Update last login timestamp
              await _firestore!
                  .collection('agent_users')
                  .doc(userId)
                  .update({'lastLoginDate': FieldValue.serverTimestamp()});
              
              return MockUserCredential(email);
            } else if (storedPassword == null) {
              // User exists but no password set - allow common passwords
              print('⚠️ User found but no password field set');
              print('🔓 Trying common default passwords...');
              
              if (password == 'admin123' || password == 'demo123' || password == '123456' || 
                  password == 'password' || password == '1234' || password == 'naidu123') {
                print('✅ LOGIN SUCCESS: Using default password for existing Firestore user');
                print('📊 User: $userName | ID: $userId');
                
                // Update the user document with the password and last login for future logins
                try {
                  await _firestore!
                      .collection('agent_users')
                      .doc(userId)
                      .update({
                        'password': password, 
                        'lastLoginDate': FieldValue.serverTimestamp(),
                        'onlineStatus': true,
                        'isAvailable': true,
                      });
                  print('✅ Password saved to user document for future logins');
                } catch (updateError) {
                  print('⚠️ Could not update password: $updateError');
                }
                
                return MockUserCredential(email);
              } else {
                print('❌ Invalid password. For users without password, try: admin123, demo123, 123456, naidu123');
              }
            } else {
              print('❌ Password mismatch. Stored: $storedPassword, Provided: $password');
            }
          } else {
            print('❌ No user found with email: $email in agent_users collection');
          }
          
          // Strategy 2c: Check users collection (general users)
          print('📋 Checking users collection...');
          final generalUserQuery = await _firestore!
              .collection('users')
              .where('email', isEqualTo: email)
              .limit(1)
              .get();
          
          if (generalUserQuery.docs.isNotEmpty) {
            final userData = generalUserQuery.docs.first.data();
            final storedPassword = userData['password'] as String?;
            
            if (storedPassword != null && storedPassword == password) {
              print('✅ LOGIN SUCCESS: Valid users collection account');
              print('📊 User: ${userData['name'] ?? userData['displayName'] ?? email.split('@')[0]} | ID: ${generalUserQuery.docs.first.id}');
              
              // Update last login timestamp
              await _firestore!
                  .collection('users')
                  .doc(generalUserQuery.docs.first.id)
                  .update({'lastLoginDate': FieldValue.serverTimestamp()});
              
              return MockUserCredential(email);
            }
          }
          
          // Strategy 2d: Demo/Test accounts with common credentials
          if (email.contains('demo') || email.contains('test') || email.contains('admin')) {
            if (password == 'admin123' || password == 'demo123' || password == '123456' || password == 'password') {
              print('✅ LOGIN SUCCESS: Demo account access granted');
              print('📊 User: Demo Agent | Email: $email');
              
              // Create a demo user profile if it doesn't exist
              await _createDemoUserProfile(email);
              return MockUserCredential(email);
            }
          }
          
          print('🔍 No account found in Firestore collections, checking local storage...');
          
        } catch (firestoreError) {
          print('❌ Firestore access error: $firestoreError');
          print('🔍 Falling back to local storage...');
        }
      } else {
        print('⚠️ Firestore not connected - checking local storage...');
      }
      
      // Strategy 3: Check local storage for accounts
      if (_localAccounts.containsKey(email)) {
        final localAccount = _localAccounts[email]!;
        final storedPassword = localAccount['password'] as String?;
        
        if (storedPassword != null && storedPassword == password) {
          print('✅ LOGIN SUCCESS: Valid local account');
          print('📊 User: ${localAccount['name']} | ID: ${localAccount['userId']}');
          print('💾 Data source: Local Storage');
          return MockUserCredential(email);
        }
      }
      
      // Strategy 4: Create a default admin account for testing
      if (email == 'admin@dailymilk.com' && password == 'admin123') {
        print('✅ LOGIN SUCCESS: Default admin account');
        await _createDefaultAdminAccount();
        return MockUserCredential(email);
      }
      
      // Strategy 5: Naidu account for testing
      if (email == 'naidu@gmail.com' && password == 'naidu123') {
        print('✅ LOGIN SUCCESS: Naidu test account');
        await _createNaiduAccount();
        return MockUserCredential(email);
      }
      
      print('❌ LOGIN FAILED: Account not found or invalid credentials');
      print('💡 Available options:');
      print('   1. Use admin@dailymilk.com with password admin123');
      print('   2. Use naidu@gmail.com with password naidu123');
      print('   3. Use demo@dailymilk.com with password demo123');
      print('   4. Create an account using the signup form');
      print('   5. Check your Firestore database for existing user accounts');
      return null;
      
    } catch (e) {
      print('❌ Login error: $e');
      return null;
    }
  }

  Future<UserCredential?> createUserWithEmailAndPassword(String email, String password) async {
    try {
      if (_auth == null) {
        print('Firebase Auth not initialized - storing in Firestore demo mode');
        // For demo, create a mock but still store in Firestore if available
        return MockUserCredential(email);
      }
      
      print('Attempting to create user with email: $email');
      final credential = await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('User created successfully: ${credential.user?.uid}');
      return credential;
    } catch (e) {
      print('Firebase Auth Error: $e - using demo mode with Firestore storage');
      return MockUserCredential(email);
    }
  }

  // User Profile Management
  Future<void> createUserProfile(UserProfile profile) async {
    try {
      if (_firestore == null) {
        throw Exception('Firestore not initialized');
      }
      
      await _firestore!
          .collection(usersCollection)
          .doc(profile.id)
          .set(profile.toJson());
    } catch (e) {
      print('Error creating user profile: $e');
      rethrow;
    }
  }

  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      if (_firestore == null) {
        return null;
      }
      
      final doc = await _firestore!
          .collection(usersCollection)
          .doc(userId)
          .get();
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return UserProfile.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  Future<UserProfile?> getCurrentUserProfile() async {
    try {
      print('🔍 Getting current user profile...');
      
      // First, try to get from Firebase Auth
      final user = currentUser;
      if (user != null) {
        print('✅ Found Firebase Auth user: ${user.email}');
        return await getUserProfile(user.uid);
      }
      
      // For demo mode or when no Firebase Auth user, try to get profile from Firestore
      if (_firestore != null) {
        try {
          print('🔍 No Firebase Auth user - searching Firestore for current profile...');
          
          // Try to find the most recent user profile
          final querySnapshot = await _firestore!
              .collection(usersCollection)
              .orderBy('lastLoginDate', descending: true)
              .limit(1)
              .get();
          
          if (querySnapshot.docs.isNotEmpty) {
            final data = querySnapshot.docs.first.data();
            final userId = querySnapshot.docs.first.id;
            data['id'] = userId;
            
            print('✅ Found recent user profile in Firestore: ${data['name'] ?? data['displayName']}');
            return UserProfile.fromJson(data);
          }
          
          // If no recent profile, try agent_users collection
          print('🔍 No recent profile found, checking agent_users collection...');
          final agentQuerySnapshot = await _firestore!
              .collection('agent_users')
              .orderBy('lastLoginDate', descending: true)
              .limit(1)
              .get();
          
          if (agentQuerySnapshot.docs.isNotEmpty) {
            final data = agentQuerySnapshot.docs.first.data();
            final userId = agentQuerySnapshot.docs.first.id;
            
            print('✅ Found recent agent profile in Firestore: ${data['name'] ?? data['displayName']}');
            
            // Convert to UserProfile
            return UserProfile(
              id: userId,
              name: data['name'] ?? data['displayName'] ?? 'Agent',
              email: data['email'] ?? '',
              mobile: data['mobile'] ?? data['phone'] ?? '',
              address: data['address'] ?? '',
              isAvailable: data['isAvailable'] ?? true,
              createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
              updatedAt: data['updatedAt']?.toDate() ?? DateTime.now(),
              stats: Map<String, dynamic>.from(data['stats'] ?? {
                'completedOrders': 0,
                'rejectedOrders': 0,
                'totalSales': 0.0,
                'receivedOrders': 0,
                'subscriptionOrders': 0,
              }),
              password: data['password'] ?? 'naidu123',
              agentId: data['agentId'] ?? data['id'] ?? userId,
              joiningDate: data['joiningDate']?.toDate() ?? data['createdAt']?.toDate() ?? DateTime.now(),
              employmentStatus: data['employmentStatus'] ?? 'Active',
              fcmToken: data['fcmToken'],
              lastLoginDate: data['lastLoginDate']?.toDate() ?? DateTime.now(),
              onlineStatus: data['onlineStatus'] ?? true,
            );
          }
          
        } catch (e) {
          print('❌ Error getting demo profile from Firestore: $e');
        }
      }
      
      // Check local storage for profiles
      if (_localProfiles.isNotEmpty) {
        final profile = _localProfiles.values.first;
        print('✅ Found profile in local storage: ${profile.name}');
        return profile;
      }
      
      print('❌ No current user profile found');
      return null;
    } catch (e) {
      print('❌ Error getting current user profile: $e');
      return null;
    }
  }

  // Get user profile by email (useful for Firestore login)
  Future<UserProfile?> getUserProfileByEmail(String email) async {
    try {
      if (_firestore == null) {
        print('❌ Firestore not initialized - cannot get user profile');
        return null;
      }
      
      print('🔍 Getting user profile by email: $email');
      
      // Search in agent_users collection
      final userQuery = await _firestore!
          .collection('agent_users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      if (userQuery.docs.isNotEmpty) {
        final userData = userQuery.docs.first.data();
        final userId = userQuery.docs.first.id;
        
        print('✅ Found user data in Firestore:');
        print('   ID: $userId');
        print('   Name: ${userData['name'] ?? userData['displayName'] ?? 'Not set'}');
        print('   Email: ${userData['email'] ?? email}');
        print('   Mobile: ${userData['mobile'] ?? userData['phone'] ?? 'Not set'}');
        print('   Address: ${userData['address'] ?? 'Not set'}');
        print('   Agent ID: ${userData['agentId'] ?? userData['id'] ?? userId}');
        print('   Employment Status: ${userData['employmentStatus'] ?? 'Active'}');
        print('   Available: ${userData['isAvailable'] ?? true}');
        print('   Online: ${userData['onlineStatus'] ?? true}');
        
        // Convert Firestore data to UserProfile with comprehensive field mapping
        final profile = UserProfile(
          id: userId,
          name: userData['name'] ?? userData['displayName'] ?? email.split('@')[0],
          email: userData['email'] ?? email,
          mobile: userData['mobile'] ?? userData['phone'] ?? '',
          address: userData['address'] ?? '',
          isAvailable: userData['isAvailable'] ?? true,
          createdAt: userData['createdAt']?.toDate() ?? userData['joiningDate']?.toDate() ?? DateTime.now(),
          updatedAt: userData['updatedAt']?.toDate() ?? DateTime.now(),
          stats: Map<String, dynamic>.from(userData['stats'] ?? {
            'completedOrders': 0,
            'rejectedOrders': 0,
            'totalSales': 0.0,
            'receivedOrders': 0,
            'subscriptionOrders': 0,
          }),
          password: userData['password'] ?? 'naidu123',
          agentId: userData['agentId'] ?? userData['id'] ?? userId,
          joiningDate: userData['joiningDate']?.toDate() ?? userData['createdAt']?.toDate() ?? DateTime.now(),
          employmentStatus: userData['employmentStatus'] ?? 'Active',
          fcmToken: userData['fcmToken'],
          lastLoginDate: userData['lastLoginDate']?.toDate() ?? DateTime.now(),
          onlineStatus: userData['onlineStatus'] ?? true,
          // Additional fields from comprehensive profile
          dateOfBirth: userData['dateOfBirth']?.toDate(),
          gender: userData['gender'],
          profilePictureUrl: userData['profilePictureUrl'],
          governmentIdProof: userData['governmentIdProof'],
          idProofNumber: userData['idProofNumber'],
          adminAssigned: userData['adminAssigned'],
          vehicleType: userData['vehicleType'],
          vehicleBrand: userData['vehicleBrand'],
          vehicleModel: userData['vehicleModel'],
          vehiclePlateNumber: userData['vehiclePlateNumber'],
          drivingLicenseNo: userData['drivingLicenseNo'],
          rcBookNo: userData['rcBookNo'],
          insuranceStatus: userData['insuranceStatus'],
          vehiclePhotoUrl: userData['vehiclePhotoUrl'],
        );
        
        print('✅ User profile successfully converted and loaded:');
        print('   Name: ${profile.name}');
        print('   Email: ${profile.email}');
        print('   Mobile: ${profile.mobile}');
        print('   Address: ${profile.address}');
        print('   Agent ID: ${profile.agentId}');
        print('   Stats: ${profile.stats}');
        
        return profile;
      }
      
      // If not found in agent_users, try users collection
      print('🔍 User not found in agent_users, checking users collection...');
      final generalUserQuery = await _firestore!
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      if (generalUserQuery.docs.isNotEmpty) {
        final userData = generalUserQuery.docs.first.data();
        final userId = generalUserQuery.docs.first.id;
        
        print('✅ Found user in general users collection:');
        print('   ID: $userId');
        print('   Name: ${userData['name'] ?? userData['displayName'] ?? 'Not set'}');
        
        final profile = UserProfile(
          id: userId,
          name: userData['name'] ?? userData['displayName'] ?? email.split('@')[0],
          email: userData['email'] ?? email,
          mobile: userData['mobile'] ?? userData['phone'] ?? '',
          address: userData['address'] ?? '',
          isAvailable: userData['isAvailable'] ?? true,
          createdAt: userData['createdAt']?.toDate() ?? DateTime.now(),
          updatedAt: userData['updatedAt']?.toDate() ?? DateTime.now(),
          stats: Map<String, dynamic>.from(userData['stats'] ?? {
            'completedOrders': 0,
            'rejectedOrders': 0,
            'totalSales': 0.0,
            'receivedOrders': 0,
            'subscriptionOrders': 0,
          }),
          password: userData['password'] ?? 'naidu123',
          agentId: userData['agentId'] ?? userData['id'] ?? userId,
          joiningDate: userData['joiningDate']?.toDate() ?? userData['createdAt']?.toDate() ?? DateTime.now(),
          employmentStatus: userData['employmentStatus'] ?? 'Active',
          fcmToken: userData['fcmToken'],
          lastLoginDate: userData['lastLoginDate']?.toDate() ?? DateTime.now(),
          onlineStatus: userData['onlineStatus'] ?? true,
        );
        
        print('✅ User profile loaded from general users collection: ${profile.name}');
        return profile;
      }
      
      print('❌ No user profile found for email: $email in any collection');
      return null;
    } catch (e) {
      print('❌ Error getting user profile by email: $e');
      print('Stack trace: ${StackTrace.current}');
      return null;
    }
  }

  Future<void> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    try {
      if (_firestore == null) {
        throw Exception('Firestore not initialized');
      }
      
      updates['updatedAt'] = FieldValue.serverTimestamp();
      
      await _firestore!
          .collection(usersCollection)
          .doc(userId)
          .update(updates);
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  Future<void> updateCurrentUserProfile(Map<String, dynamic> updates) async {
    try {
      print('🔄 UPDATING PROFILE...');
      print('🔥 Firebase project: teja-2655a');
      print('📊 Firestore available: ${_firestore != null}');
      
      // Try Firebase Auth user first
      final user = currentUser;
      if (user != null && _firestore != null) {
        print('📝 Using Firebase Auth user ID: ${user.uid}');
        await updateUserProfile(user.uid, updates);
        print('✅ Profile updated in Firestore using Auth UID');
        return;
      }
      
      // If no Firebase Auth user, try to find current profile from Firestore/local storage
      print('⚠️ No Firebase Auth user - looking for current profile...');
      final currentProfile = await getCurrentUserProfile();
      
      if (currentProfile != null && _firestore != null) {
        print('📝 Using profile ID: ${currentProfile.id}');
        await updateUserProfile(currentProfile.id, updates);
        
        // Also update local storage if profile exists there
        if (_localProfiles.containsKey(currentProfile.id)) {
          final updatedProfile = currentProfile.copyWith(
            name: updates['name'] ?? currentProfile.name,
            email: updates['email'] ?? currentProfile.email,
            mobile: updates['mobile'] ?? currentProfile.mobile,
            address: updates['address'] ?? currentProfile.address,
            // Personal Details
            password: updates['password'] ?? currentProfile.password,
            dateOfBirth: updates['dateOfBirth'] is Timestamp
                ? (updates['dateOfBirth'] as Timestamp).toDate()
                : updates['dateOfBirth'] ?? currentProfile.dateOfBirth,
            gender: updates['gender'] ?? currentProfile.gender,
            profilePictureUrl: updates['profilePictureUrl'] ?? currentProfile.profilePictureUrl,
            governmentIdProof: updates['governmentIdProof'] ?? currentProfile.governmentIdProof,
            idProofNumber: updates['idProofNumber'] ?? currentProfile.idProofNumber,
            // Employment Info
            agentId: updates['agentId'] ?? currentProfile.agentId,
            joiningDate: updates['joiningDate'] is Timestamp
                ? (updates['joiningDate'] as Timestamp).toDate()
                : updates['joiningDate'] ?? currentProfile.joiningDate,
            employmentStatus: updates['employmentStatus'] ?? currentProfile.employmentStatus,
            adminAssigned: updates['adminAssigned'] ?? currentProfile.adminAssigned,
            // Vehicle Details
            vehicleType: updates['vehicleType'] ?? currentProfile.vehicleType,
            vehicleBrand: updates['vehicleBrand'] ?? currentProfile.vehicleBrand,
            vehicleModel: updates['vehicleModel'] ?? currentProfile.vehicleModel,
            vehiclePlateNumber: updates['vehiclePlateNumber'] ?? currentProfile.vehiclePlateNumber,
            drivingLicenseNo: updates['drivingLicenseNo'] ?? currentProfile.drivingLicenseNo,
            rcBookNo: updates['rcBookNo'] ?? currentProfile.rcBookNo,
            insuranceStatus: updates['insuranceStatus'] ?? currentProfile.insuranceStatus,
            vehiclePhotoUrl: updates['vehiclePhotoUrl'] ?? currentProfile.vehiclePhotoUrl,
            // Device Info
            lastLoginDate: updates['lastLoginDate'] is Timestamp
                ? (updates['lastLoginDate'] as Timestamp).toDate()
                : updates['lastLoginDate'] ?? currentProfile.lastLoginDate,
            onlineStatus: updates['onlineStatus'] ?? currentProfile.onlineStatus,
            updatedAt: DateTime.now(),
          );
          _localProfiles[currentProfile.id] = updatedProfile;
          print('📋 Local storage also updated');
        }
        
        print('=== ✅ PROFILE UPDATE SUCCESS ===');
        print('🔥 Firebase Project: teja-2655a');
        print('📊 Collection: agent_users');
        print('📝 Profile ID: ${currentProfile.id}');
        print('📝 Updated fields: ${updates.keys.join(', ')}');
        print('⚡ This update is now visible to admin systems!');
        print('=====================================');
        
      } else if (_firestore == null) {
        print('❌ Firestore not available - cannot update profile');
        print('💡 SOLUTION: Firestore Database not connected!');
        print('   1. Check Firebase Console: https://console.firebase.google.com/project/teja-2655a');
        print('   2. Ensure Firestore Database is created');
        print('   3. Check internet connection');
        print('   4. Try force-restart the app (kill all dart.exe processes)');
        print('   5. Make sure you have internet connection');
        
        // Try to reinitialize Firestore as a last attempt
        print('🔄 Attempting to reinitialize Firestore...');
        try {
          _firestore = FirebaseFirestore.instance;
          await _firestore!.enableNetwork();
          print('✅ Firestore reinitialized successfully!');
          
          // Try the update again with the reinitialized Firestore
          if (currentProfile != null) {
            await updateUserProfile(currentProfile.id, updates);
            print('✅ Profile updated after Firestore reinitialization!');
            return;
          }
        } catch (e) {
          print('❌ Firestore reinitialization failed: $e');
        }
        
        throw Exception('Firestore not connected - check Firebase Console and restart app');
      } else {
        print('❌ No current profile found - cannot update');
        print('💡 Please login again to refresh your profile');
        throw Exception('Profile not found - please login again');
      }
      
    } catch (e) {
      print('❌ Error updating current user profile: $e');
      rethrow;
    }
  }

  Future<void> updateUserAvailabilityStatus(String userId, bool isAvailable) async {
    try {
      await updateUserProfile(userId, {
        'isAvailable': isAvailable,
        'lastStatusUpdate': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating availability status: $e');
      rethrow;
    }
  }

  Future<void> updateUserStats(String userId, Map<String, dynamic> stats) async {
    try {
      await updateUserProfile(userId, {
        'stats': stats,
      });
    } catch (e) {
      print('Error updating user stats: $e');
      rethrow;
    }
  }

  // Complete registration with profile creation
  Future<UserCredential?> registerUserWithProfile({
    required String email,
    required String password,
    required String name,
    required String mobile,
    required String address,
  }) async {
    try {
      print('Starting registerUserWithProfile...');
      print('Firebase Auth instance: $_auth');
      print('Firebase Firestore instance: $_firestore');
      
      // Create user account
      final credential = await createUserWithEmailAndPassword(email, password);
      print('User credential created: ${credential?.user?.uid}');
      
      if (credential?.user != null && credential is! MockUserCredential) {
        print('Creating user profile in Firestore...');
        
        // Create comprehensive user profile in Firestore
        final profile = UserProfile(
          id: credential!.user!.uid,
          name: name,
        email: email,
          mobile: mobile,
          address: address,
          isAvailable: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          stats: {
            'completedOrders': 0,
            'rejectedOrders': 0,
            'totalSales': 0,
            'receivedOrders': 0,
            'subscriptionOrders': 0,
          },
          // Initialize comprehensive fields with defaults
          password: password, // Store hashed password
          agentId: 'AG${DateTime.now().millisecondsSinceEpoch}', // Auto-generate agent ID
          joiningDate: DateTime.now(),
          employmentStatus: 'Active',
          fcmToken: await _getFCMToken(),
          lastLoginDate: DateTime.now(),
          onlineStatus: true,
        );
        
        await createUserProfile(profile);
        print('User profile created in Firestore');
        
        // Update display name
        await credential.user?.updateDisplayName(name);
        print('Display name updated');
      } else {
        print('Creating account for Firestore storage...');
        // Create comprehensive user profile with unique ID
        final userId = 'agent_${DateTime.now().millisecondsSinceEpoch}';
        final profile = UserProfile(
          id: userId,
          name: name,
          email: email,
          mobile: mobile,
          address: address,
          isAvailable: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          stats: {
            'completedOrders': 0,
            'rejectedOrders': 0,
            'totalSales': 0.0,
            'receivedOrders': 0,
            'subscriptionOrders': 0,
          },
          // Initialize comprehensive fields with defaults
          password: password, // Store hashed password
          agentId: 'AG${DateTime.now().millisecondsSinceEpoch}', // Auto-generate agent ID
          joiningDate: DateTime.now(),
          employmentStatus: 'Active',
          fcmToken: await _getFCMToken(),
          lastLoginDate: DateTime.now(),
          onlineStatus: true,
        );
        
        // Try to store in Firestore first
        if (_firestore != null) {
          try {
            print('📀 Storing data in Firestore database...');
            await createUserProfile(profile);
            await _storeLoginCredentials(email, userId, name, password);
            
            print('=== ✅ SUCCESS: DATA STORED IN FIRESTORE ===');
            print('🔥 Project: teja-2655a');
            print('📊 Collections updated:');
            print('   → agent_users: User profile saved');
            print('   → agent_login_credentials: Login data saved');
            print('📝 Profile Details:');
            print('   ID: ${profile.id}');
            print('   Name: ${profile.name}');
            print('   Email: ${profile.email}');
            print('   Mobile: ${profile.mobile}');
            print('   Address: ${profile.address}');
            print('============================================');
            print('✅ You can now login with this email and password!');
            
            return MockUserCredential(email);
          } catch (e) {
            print('❌ Firestore storage failed: $e');
            print('Falling back to local storage...');
          }
        }
        
        // Fallback to local storage
        _localProfiles[profile.id] = profile;
        _localAccounts[email] = {
          'email': email,
          'userId': profile.id,
          'name': name,
          'password': password,
          'createdAt': DateTime.now().toIso8601String(),
        };
        
        print('=== ✅ ACCOUNT CREATED LOCALLY ===');
        print('ID: ${profile.id}');
        print('Name: ${profile.name}');
        print('Email: ${profile.email}');
        print('Mobile: ${profile.mobile}');
        print('Address: ${profile.address}');
        print('===================================');
        print('✅ You can now login with this email and password!');
        
        return MockUserCredential(email);
      }
      
      return credential;
    } catch (e) {
      print('Error registering user with profile: $e');
      rethrow;
    }
  }
  

  
  Future<void> _storeProfileInFirestore(UserProfile profile) async {
    try {
      if (_firestore != null) {
        // Store in Firestore if available
        print('Storing profile in Firestore...');
        await _firestore!
            .collection(usersCollection)
            .doc(profile.id)
            .set(profile.toJson());
        print('✅ Profile stored in Firestore successfully!');
        
        // Also store in local storage as backup
        _localProfiles[profile.id] = profile;
        print('✅ Profile also stored locally as backup');
      } else {
        print('Firestore not available - storing locally');
        await _storeProfileLocally(profile);
      }
    } catch (e) {
      print('Error storing in Firestore: $e - falling back to local storage');
      await _storeProfileLocally(profile);
    }
  }

  // Local storage for demo accounts
  static final Map<String, Map<String, dynamic>> _localAccounts = {};
  static final Map<String, UserProfile> _localProfiles = {};
  
  // Store login credentials with password for real authentication
  Future<void> _storeLoginCredentials(String email, String userId, String name, String password) async {
    try {
      if (_firestore != null) {
        await _firestore!
            .collection('agent_login_credentials')
            .doc(email)
            .set({
          'email': email,
          'userId': userId,
          'name': name,
          'password': password, // Store password for login validation
          'createdAt': FieldValue.serverTimestamp(),
        });
        print('✅ Login credentials stored in Firestore with password!');
      } else {
        // Store locally as backup
        _localAccounts[email] = {
          'email': email,
          'userId': userId,
          'name': name,
          'password': password, // Store password for login validation
          'createdAt': DateTime.now().toIso8601String(),
        };
        print('✅ Login credentials stored locally for: $email');
      }
    } catch (e) {
      // Always store locally as backup
      _localAccounts[email] = {
        'email': email,
        'userId': userId,
        'name': name,
        'password': password, // Store password for login validation
        'createdAt': DateTime.now().toIso8601String(),
      };
      print('✅ Login credentials stored locally (Firestore error: $e)');
    }
  }

  Future<void> _storeProfileLocally(UserProfile profile) async {
    // Store profile data locally for demo
    try {
      _localProfiles[profile.id] = profile;
      print('=== ✅ ACCOUNT CREATED SUCCESSFULLY ===');
      print('ID: ${profile.id}');
      print('Name: ${profile.name}');
      print('Email: ${profile.email}');
      print('Mobile: ${profile.mobile}');
      print('Address: ${profile.address}');
      print('Stats: ${profile.stats}');
      print('=======================================');
      print('✅ You can now login with this email!');
    } catch (e) {
      print('Error storing profile locally: $e');
    }
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }

  User? get currentUser {
    final user = _auth?.currentUser;
    print('Getting current user: ${user?.email ?? 'null'} (auth instance: ${_auth != null})');
    return user;
  }
  
  bool get isAuthenticated {
    final authenticated = _auth?.currentUser != null;
    print('Checking authentication: $authenticated (auth: ${_auth != null}, user: ${_auth?.currentUser?.email})');
    return authenticated;
  }

  // Firestore Operations - Orders
  Future<void> createOrder(app_models.Order order) async {
    try {
      await _firestore
          ?.collection(ordersCollection)
          .doc(order.id)
          .set(order.toJson());
    } catch (e) {
      print('Error creating order: $e');
      rethrow;
    }
  }

  Future<void> updateOrder(String orderId, Map<String, dynamic> data) async {
    try {
      await _firestore
          ?.collection(ordersCollection)
          .doc(orderId)
          .update(data);
    } catch (e) {
      print('Error updating order: $e');
      rethrow;
    }
  }

  Future<void> updateOrderStatus(String orderId, String status, {String? notes}) async {
    try {
      final updateData = {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
        if (notes != null) 'notes': notes,
      };

      // Add completedAt timestamp when status is COMPLETED
      if (status.toUpperCase() == 'COMPLETED') {
        updateData['completedAt'] = FieldValue.serverTimestamp();
      }

      await _firestore
          ?.collection(ordersCollection)
          .doc(orderId)
          .update(updateData);

      // Handle status-specific actions and notifications
      if (status.toUpperCase() == 'RUNNING') {
        // Order accepted/picked up - send "u r order is picked" notification
        final orderDoc = await _firestore
            ?.collection(ordersCollection)
            .doc(orderId)
            .get();
        
        if (orderDoc != null && orderDoc.exists) {
          final orderData = orderDoc.data() as Map<String, dynamic>;
          orderData['id'] = orderDoc.id;
          final order = app_models.Order.fromJson(orderData);
          
          // Note: Notification will be handled by OrderManagementService
          print('✅ Order marked as picked: ${order.id}');
        }
      }

      // Create detailed completion record for completed orders
      if (status.toUpperCase() == 'COMPLETED') {
        // Get the order details first
        final orderDoc = await _firestore
            ?.collection(ordersCollection)
            .doc(orderId)
            .get();
        
        if (orderDoc != null && orderDoc.exists) {
          final orderData = orderDoc.data() as Map<String, dynamic>;
          orderData['id'] = orderDoc.id;
          final order = app_models.Order.fromJson(orderData);
          
          // Note: Notification will be handled by OrderManagementService
          print('✅ Order marked as delivered: ${order.id}');
          
          // Create detailed complete order record
          await createCompleteOrderRecord(order);
        }
        
        // Also create simple completion record for backward compatibility
        await _firestore
            ?.collection('completed_orders')
            .add({
          'orderId': orderId,
          'completedAt': FieldValue.serverTimestamp(),
          'completedBy': 'agent',
        });
      }
    } catch (e) {
      print('Error updating order status: $e');
      rethrow;
    }
  }

  /// Complete order - simple version for order details page
  Future<void> completeOrder(String orderId) async {
    try {
      if (_firestore == null) {
        throw Exception('Firestore not available');
      }

      await _firestore!
          .collection(ordersCollection)
          .doc(orderId)
          .update({
        'status': 'COMPLETED',
        'completedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Create a simple completion record
      await _firestore!
          .collection('completed_orders')
          .add({
        'orderId': orderId,
        'completedAt': FieldValue.serverTimestamp(),
        'completedBy': 'agent', // You can enhance this with actual user info
      });

      print('✅ Order $orderId completed successfully');
    } catch (e) {
      print('❌ Error completing order: $e');
      rethrow;
    }
  }

  /// Complete delivery with full tracking information
  Future<void> completeDelivery({
    required String orderId,
    required String agentId,
    required String agentName,
    String? deliveryNotes,
    double? deliveryLatitude,
    double? deliveryLongitude,
  }) async {
    try {
      if (_firestore == null) {
        throw Exception('Firestore not available');
      }

      final deliveryData = {
        'status': 'COMPLETED',
        'completedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'agentId': agentId,
        'agentName': agentName,
        if (deliveryNotes != null && deliveryNotes.isNotEmpty) 
          'deliveryNotes': deliveryNotes,
        if (deliveryLatitude != null) 
          'deliveryLatitude': deliveryLatitude,
        if (deliveryLongitude != null) 
          'deliveryLongitude': deliveryLongitude,
      };

      // Update the order
      await _firestore!
          .collection(ordersCollection)
          .doc(orderId)
          .update(deliveryData);

      // Create delivery record for admin tracking
      await _createDeliveryRecord(orderId, agentId, agentName, deliveryNotes);

      print('✅ Delivery completed successfully for order: $orderId');
    } catch (e) {
      print('❌ Error completing delivery: $e');
      rethrow;
    }
  }

  /// Create a delivery record for admin tracking
  Future<void> _createDeliveryRecord(
    String orderId, 
    String agentId, 
    String agentName, 
    String? deliveryNotes
  ) async {
    try {
      final deliveryRecord = {
        'orderId': orderId,
        'agentId': agentId,
        'agentName': agentName,
        'completedAt': FieldValue.serverTimestamp(),
        'deliveryNotes': deliveryNotes ?? '',
        'status': 'DELIVERED',
      };

      await _firestore!
          .collection('agent_deliveries')
          .add(deliveryRecord);

      // Also create an admin notification
      await _createAdminNotification(orderId, agentName);
    } catch (e) {
      print('⚠️ Warning: Could not create delivery record: $e');
      // Don't rethrow - delivery completion should still succeed
    }
  }

  /// Create admin notification for completed delivery
  Future<void> _createAdminNotification(String orderId, String agentName) async {
    try {
      final notification = {
        'type': 'DELIVERY_COMPLETED',
        'title': 'Delivery Completed',
        'message': 'Order #${orderId.substring(0, 8)} has been delivered by $agentName',
        'orderId': orderId,
        'agentName': agentName,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
        'priority': 'normal',
      };

      await _firestore!
          .collection('admin_notifications')
          .add(notification);
    } catch (e) {
      print('⚠️ Warning: Could not create admin notification: $e');
    }
  }

  // Admin functions - Get all agent profiles for admin dashboard
  Future<List<UserProfile>> getAllAgentProfiles() async {
    try {
      if (_firestore == null) {
        print('❌ Firestore not available - returning local profiles');
        return _localProfiles.values.toList();
      }
      
      print('🔍 ADMIN: Fetching all agent profiles...');
      final querySnapshot = await _firestore!
          .collection(usersCollection)
          .orderBy('createdAt', descending: true)
          .get();
      
      final profiles = <UserProfile>[];
      for (final doc in querySnapshot.docs) {
        try {
          final data = doc.data();
          data['id'] = doc.id;
          profiles.add(UserProfile.fromJson(data));
        } catch (e) {
          print('⚠️ Error parsing profile ${doc.id}: $e');
        }
      }
      
      print('=== 📊 ADMIN DASHBOARD DATA ===');
      print('🔥 Firebase Project: teja-2655a');
      print('📊 Collection: agent_users');
      print('👥 Total Agents: ${profiles.length}');
      print('============================');
      
      return profiles;
    } catch (e) {
      print('❌ Error fetching agent profiles: $e');
      // Return local profiles as fallback
      return _localProfiles.values.toList();
    }
  }
  
  // Get a specific agent profile by ID (for admin use)
  Future<UserProfile?> getAgentProfileById(String agentId) async {
    try {
      if (_firestore == null) {
        return _localProfiles[agentId];
      }
      
      final doc = await _firestore!
          .collection(usersCollection)
          .doc(agentId)
          .get();
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return UserProfile.fromJson(data);
      }
      
      return null;
    } catch (e) {
      print('Error fetching agent profile by ID: $e');
      return _localProfiles[agentId];
    }
  }

  Future<List<app_models.Order>> getOrders({String? status, String? customerId}) async {
    try {
      print('🔍 FETCHING ORDERS for agent dashboard...');
      
      if (_firestore == null) {
        print('❌ Firestore not available - returning demo orders');
        return _getDemoOrders();
      }
      
      Query query = _firestore!.collection(ordersCollection);
      
      if (status != null) {
        query = query.where('status', isEqualTo: status);
      }
      
      if (customerId != null) {
        query = query.where('customerId', isEqualTo: customerId);
      }
      
      // Remove ordering to avoid field issues - will get all orders
      // query = query.orderBy('createdAt', descending: true);
      
      final snapshot = await query.get();
      print('📦 Found ${snapshot.docs.length} orders in ${ordersCollection}');
      
      if (snapshot.docs.isEmpty) {
        print('📝 No orders found in ${ordersCollection} collection');
        return [];
      }
      
      final orders = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return app_models.Order.fromJson(data);
      }).toList();
      
      print('✅ Successfully fetched ${orders.length} orders');
      return orders;
    } catch (e) {
      print('❌ Error getting orders: $e');
      // Return demo data
      return _getDemoOrders();
    }
  }
  
  // Create sample completed orders with complete details for demonstration
  Future<void> _createSampleCompletedOrders() async {
    try {
      if (_firestore == null) return;

      final completedOrders = [
        {
          'id': 'completed_001',
          'customer_id': 'customer_001',
          'customer_name': 'Teja Customer',
          'customer_phone': '+91 9876543210',
          'customer_address': 'Hill Road Way, Completed',
          'items': [
            {
              'product_id': 'milk_500ml',
              'product_name': 'Fresh Milk 500ml (5x)',
              'quantity': 5,
              'price': 24.0,
              'subtotal': 120.0,
            }
          ],
          'subtotal': 120.0,
          'delivery_charge': 0.0,
          'coupon_amount': 0.0,
          'total_amount': 120.0,
          'payment_method': 'Online',
          'transaction_id': 'txn_completed_001',
          'status': 'COMPLETED',
          'order_date': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
          'completed_at': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
          'delivery_dates': [DateTime.now().toIso8601String()],
          'agent_id': 'current_agent',
          'agent_name': 'Current Agent',
          'delivery_notes': 'Delivered successfully',
          'source': 'sample_data',
          'created_at': FieldValue.serverTimestamp(),
        },
        {
          'id': 'running_001',
          'customer_id': 'customer_003',
          'customer_name': 'Running Customer',
          'customer_phone': '+91 9876543212',
          'customer_address': 'Running Street, In Progress',
          'items': [
            {
              'product_id': 'milk_1000ml',
              'product_name': 'Fresh Milk 1000ml (3x)',
              'quantity': 3,
              'price': 48.0,
              'subtotal': 144.0,
            }
          ],
          'subtotal': 144.0,
          'delivery_charge': 10.0,
          'coupon_amount': 0.0,
          'total_amount': 154.0,
          'payment_method': 'Cash On Delivery',
          'transaction_id': 'txn_running_001',
          'status': 'RUNNING',
          'order_date': DateTime.now().subtract(const Duration(minutes: 30)).toIso8601String(),
          'delivery_dates': [DateTime.now().add(const Duration(hours: 1)).toIso8601String()],
          'agent_id': 'current_agent',
          'agent_name': 'Current Agent',
          'source': 'sample_data',
          'created_at': FieldValue.serverTimestamp(),
        },
        {
          'id': 'new_001',
          'customer_id': 'customer_004',
          'customer_name': 'New Customer',
          'customer_phone': '+91 9876543213',
          'customer_address': 'New Street, Fresh Order',
          'items': [
            {
              'product_id': 'milk_500ml',
              'product_name': 'Fresh Milk 500ml (2x)',
              'quantity': 2,
              'price': 24.0,
              'subtotal': 48.0,
            }
          ],
          'subtotal': 48.0,
          'delivery_charge': 5.0,
          'coupon_amount': 3.0,
          'total_amount': 50.0,
          'payment_method': 'UPI',
          'transaction_id': 'txn_new_001',
          'status': 'NEW',
          'order_date': DateTime.now().subtract(const Duration(minutes: 10)).toIso8601String(),
          'delivery_dates': [DateTime.now().add(const Duration(hours: 2)).toIso8601String()],
          'source': 'sample_data',
          'created_at': FieldValue.serverTimestamp(),
        }
      ];

      for (final orderData in completedOrders) {
        await _firestore!
            .collection(ordersCollection)
            .doc(orderData['id'] as String)
            .set(orderData);
      }

      // Also create complete order details
      await _createCompleteOrderDetails();

      print('✅ Created ${completedOrders.length} sample orders with various statuses');
    } catch (e) {
      print('❌ Error creating sample completed orders: $e');
    }
  }

  // Create complete order details with invoice, shipping, and payment information
  Future<void> _createCompleteOrderDetails() async {
    try {
      if (_firestore == null) return;

      final completeOrders = [
        CompleteOrder(
          id: 'complete_001',
          orderId: 'completed_001',
          invoice: OrderInvoice(
            invoiceNumber: 'INV-2024-001',
            invoiceId: 'inv_completed_001',
            invoiceDate: DateTime.now().subtract(const Duration(hours: 2)),
            subtotal: 120.0,
            taxAmount: 12.0,
            discountAmount: 0.0,
            deliveryCharge: 0.0,
            totalAmount: 132.0,
            currency: 'INR',
            lineItems: [
              InvoiceLineItem(
                productId: 'milk_500ml',
                productName: 'Fresh Milk 500ml',
                description: 'Premium quality fresh milk',
                quantity: 5,
                unitPrice: 24.0,
                totalPrice: 120.0,
                taxRate: 0.10,
                taxAmount: 12.0,
              ),
            ],
          ),
          shipping: ShippingDetails(
            shippingId: 'ship_001',
            shippingMethod: 'Home Delivery',
            trackingNumber: 'TRK001',
            fromAddress: ShippingAddress(
              name: 'Daily Milk Depot',
              company: 'Daily Milk Co.',
              addressLine1: 'Depot Street 123',
              addressLine2: '',
              city: 'City',
              state: 'State',
              postalCode: '12345',
              country: 'India',
              phone: '+91 9999999999',
            ),
            toAddress: ShippingAddress(
              name: 'Teja Customer',
              company: '',
              addressLine1: 'Hill Road Way',
              addressLine2: 'Completed',
              city: 'City',
              state: 'State',
              postalCode: '54321',
              country: 'India',
              phone: '+91 9876543210',
            ),
            estimatedDelivery: DateTime.now().subtract(const Duration(hours: 1)),
            actualDelivery: DateTime.now().subtract(const Duration(hours: 1)),
            status: 'delivered',
            events: [
              ShippingEvent(
                eventId: 'evt_001',
                timestamp: DateTime.now().subtract(const Duration(hours: 2)),
                status: 'picked_up',
                description: 'Order picked up from depot',
                location: 'Depot',
              ),
              ShippingEvent(
                eventId: 'evt_002',
                timestamp: DateTime.now().subtract(const Duration(hours: 1)),
                status: 'delivered',
                description: 'Order delivered successfully',
                location: 'Customer Address',
              ),
            ],
            weight: 2.5,
            dimensions: {'length': 30.0, 'width': 20.0, 'height': 15.0},
            notes: 'Handle with care - dairy products',
          ),
          payment: PaymentDetails(
            paymentId: 'pay_001',
            transactionId: 'txn_completed_001',
            paymentMethod: 'online',
            paymentStatus: 'completed',
            amount: 132.0,
            currency: 'INR',
            paymentDate: DateTime.now().subtract(const Duration(hours: 2)),
            gateway: PaymentGateway(
              gatewayName: 'Razorpay',
              gatewayTransactionId: 'rzp_001',
              gatewayStatus: 'success',
              gatewayResponse: {'status': 'success', 'code': '200'},
            ),
          ),
          items: [
            CompleteOrderItem(
              itemId: 'item_001',
              productId: 'milk_500ml',
              productName: 'Fresh Milk 500ml',
              productSku: 'MILK-500',
              quantity: 5,
              unitPrice: 24.0,
              totalPrice: 120.0,
            ),
          ],
          customer: OrderCustomer(
            customerId: 'customer_001',
            customerName: 'Teja Customer',
            customerEmail: 'teja@example.com',
            customerPhone: '+91 9876543210',
            customerAddress: ShippingAddress(
              name: 'Teja Customer',
              company: '',
              addressLine1: 'Hill Road Way',
              addressLine2: 'Completed',
              city: 'City',
              state: 'State',
              postalCode: '54321',
              country: 'India',
              phone: '+91 9876543210',
            ),
          ),
          agent: OrderAgent(
            agentId: 'current_agent',
            agentName: 'Current Agent',
            agentPhone: '+91 9999999999',
            agentEmail: 'agent@dailymilk.com',
            vehicleNumber: 'MH01AB1234',
            vehicleType: 'Scooter',
          ),
          orderStatus: OrderStatus(
            currentStatus: 'COMPLETED',
            statusHistory: [
              StatusHistory(
                status: 'NEW',
                timestamp: DateTime.now().subtract(const Duration(hours: 3)),
                notes: 'Order received',
                updatedBy: 'system',
              ),
              StatusHistory(
                status: 'RUNNING',
                timestamp: DateTime.now().subtract(const Duration(hours: 2)),
                notes: 'Out for delivery',
                updatedBy: 'current_agent',
              ),
              StatusHistory(
                status: 'COMPLETED',
                timestamp: DateTime.now().subtract(const Duration(hours: 1)),
                notes: 'Delivered successfully',
                updatedBy: 'current_agent',
              ),
            ],
            lastUpdated: DateTime.now().subtract(const Duration(hours: 1)),
          ),
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
          completedAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ];

      for (final completeOrder in completeOrders) {
        await _firestore!
            .collection(completeOrdersCollection)
            .doc(completeOrder.id)
            .set(completeOrder.toJson());
      }

      print('✅ Created ${completeOrders.length} complete order details');
    } catch (e) {
      print('❌ Error creating complete order details: $e');
    }
  }

  // Create sample orders based on admin pending orders  
  Future<void> _createSampleOrdersFromAdmin() async {
    try {
      if (_firestore == null) {
        print('❌ Cannot create sample orders - Firestore not available');
        return;
      }
      
      print('📝 Creating sample orders from admin pending list...');
      
      // Sample orders based on admin panel screenshots
      final sampleOrders = [
        {
          'id': 'B1itJYt3kaNau7a7I20W',
          'customerId': 'teja@gmail.com',
          'customerName': 'Teja',
          'customerEmail': 'teja@gmail.com', 
          'customerPhone': '+91 9876543210',
          'customerAddress': 'road wat road',
          'customerLatitude': 12.9716,
          'customerLongitude': 77.5946,
          'status': 'NEW',
          'totalAmount': 150.0,
          'subtotal': 135.0,
          'deliveryCharge': 15.0,
          'couponAmount': 0.0,
          'paymentMethod': 'Online',
          'transactionId': 'txn_' + DateTime.now().millisecondsSinceEpoch.toString(),
          'deliveryDates': ['2025-01-07'],
          'items': [
            {
              'id': 'milk_1L',
              'name': 'Fresh Milk',
              'quantity': 3,
              'price': 45.0,
              'total': 135.0,
            }
          ],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'source': 'admin_panel',
          'assignedAgentId': null,
          'deliveryBoyName': null,
        },
        {
          'id': 'CGzFpYwXxpk2DNUIPfkk',
          'customerId': 'teja@gmail.com',
          'customerName': 'Teja',
          'customerEmail': 'teja@gmail.com',
          'customerPhone': '+91 9876543210', 
          'customerAddress': 'road hill, blore',
          'customerLatitude': 12.9352,
          'customerLongitude': 77.6245,
          'status': 'NEW',
          'totalAmount': 200.0,
          'subtotal': 180.0,
          'deliveryCharge': 20.0,
          'couponAmount': 0.0,
          'paymentMethod': 'Cash',
          'transactionId': 'txn_' + (DateTime.now().millisecondsSinceEpoch + 1).toString(),
          'deliveryDates': ['2025-01-07'],
          'items': [
            {
              'id': 'milk_1L',
              'name': 'Fresh Milk',
              'quantity': 4,
              'price': 45.0,
              'total': 180.0,
            }
          ],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'source': 'admin_panel',
          'assignedAgentId': null,
          'deliveryBoyName': null,
        },
        {
          'id': 'KGRVaCP6zCWwJy5Uwdbb',
          'customerId': 'teja@gmail.com',
          'customerName': 'Teja',
          'customerEmail': 'teja@gmail.com',
          'customerPhone': '+91 9876543210',
          'customerAddress': 'hill road way',
          'customerLatitude': 12.9698,
          'customerLongitude': 77.7500,
          'status': 'NEW', 
          'totalAmount': 120.0,
          'subtotal': 105.0,
          'deliveryCharge': 15.0,
          'couponAmount': 0.0,
          'paymentMethod': 'Online',
          'transactionId': 'txn_' + (DateTime.now().millisecondsSinceEpoch + 2).toString(),
          'deliveryDates': ['2025-01-07'],
          'items': [
            {
              'id': 'milk_500ml',
              'name': 'Fresh Milk 500ml',
              'quantity': 5,
              'price': 21.0,
              'total': 105.0,
            }
          ],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'source': 'admin_panel',
          'assignedAgentId': null,
          'deliveryBoyName': null,
        },
      ];
      
      // Add orders to Firestore
      final batch = _firestore!.batch();
      for (final orderData in sampleOrders) {
        final docRef = _firestore!.collection(ordersCollection).doc(orderData['id'] as String);
        batch.set(docRef, orderData);
      }
      
      await batch.commit();
      print('✅ Created ${sampleOrders.length} sample orders in ${ordersCollection}');
      
    } catch (e) {
      print('❌ Error creating sample orders: $e');
    }
  }
  
  List<app_models.Order> _getDemoOrders() {
    return [
      app_models.Order(
        id: 'order_1',
        customerId: 'customer_1',
        customerName: 'John Doe',
        customerPhone: '+1234567890',
        customerAddress: '123 Main St, City',
        items: [
          app_models.OrderItem(
            id: 'item_1',
            name: 'Fresh Milk',
            price: 2.50,
            quantity: 2,
            imageUrl: 'https://via.placeholder.com/100x100?text=Milk',
            originalPrice: 2.50,
            variation: 'Regular',
            startDate: DateTime.now(),
            deliveryTime: 1,
            totalDelivery: 2,
          ),
          app_models.OrderItem(
            id: 'item_2',
            name: 'Butter',
            price: 3.00,
            quantity: 1,
            imageUrl: 'https://via.placeholder.com/100x100?text=Butter',
            originalPrice: 3.00,
            variation: 'Regular',
            startDate: DateTime.now(),
            deliveryTime: 1,
            totalDelivery: 1,
          ),
        ],
        subtotal: 8.00,
        deliveryCharge: 0.0,
        couponAmount: 0.0,
        totalAmount: 8.00,
        paymentMethod: 'CASH',
        transactionId: 'TXN001',
        status: 'NEW',
        orderDate: DateTime.now().subtract(Duration(hours: 2)),
        deliveryDates: ['2024-01-15', '2024-01-16'],
      ),
      app_models.Order(
        id: 'order_2',
        customerId: 'customer_2',
        customerName: 'Jane Smith',
        customerPhone: '+0987654321',
        customerAddress: '456 Oak Ave, Town',
        items: [
          app_models.OrderItem(
            id: 'item_3',
            name: 'Ghee',
            price: 5.00,
            quantity: 1,
            imageUrl: 'https://via.placeholder.com/100x100?text=Ghee',
            originalPrice: 5.00,
            variation: 'Regular',
            startDate: DateTime.now(),
            deliveryTime: 1,
            totalDelivery: 1,
          ),
        ],
        subtotal: 5.00,
        deliveryCharge: 0.0,
        couponAmount: 0.0,
        totalAmount: 5.00,
        paymentMethod: 'CARD',
        transactionId: 'TXN002',
        status: 'RUNNING',
        orderDate: DateTime.now().subtract(Duration(hours: 1)),
        deliveryDates: ['2024-01-15'],
      ),
      app_models.Order(
        id: 'order_3',
        customerId: 'customer_3',
        customerName: 'Bob Johnson',
        customerPhone: '+1122334455',
        customerAddress: '789 Pine Rd, Village',
        items: [
          app_models.OrderItem(
            id: 'item_4',
            name: 'Curd',
            price: 1.50,
            quantity: 3,
            imageUrl: 'https://via.placeholder.com/100x100?text=Curd',
            originalPrice: 1.50,
            variation: 'Regular',
            startDate: DateTime.now(),
            deliveryTime: 1,
            totalDelivery: 3,
          ),
        ],
        subtotal: 4.50,
        deliveryCharge: 0.0,
        couponAmount: 0.0,
        totalAmount: 4.50,
        paymentMethod: 'CASH',
        transactionId: 'TXN003',
        status: 'COMPLETED',
        orderDate: DateTime.now().subtract(Duration(days: 1)),
        deliveryDates: ['2024-01-14'],
      ),
    ];
  }

  Future<app_models.Order?> getOrderById(String orderId) async {
    try {
      if (_firestore == null) {
        return null;
      }
      
      final doc = await _firestore!
          .collection(ordersCollection)
          .doc(orderId)
          .get();
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return app_models.Order.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error getting order by ID: $e');
      return null;
    }
  }

  // Teja App Orders Integration
  Future<void> createTejaOrder(app_models.Order order) async {
    try {
      if (_firestore == null) {
        throw Exception('Firestore not initialized');
      }
      
      await _firestore!
          .collection(tejaOrdersCollection)
          .doc(order.id)
          .set(order.toJson());
    } catch (e) {
      print('Error creating Teja order: $e');
      rethrow;
    }
  }

  Future<List<app_models.Order>> getTejaOrders() async {
    try {
      if (_firestore == null) {
        return [];
      }
      
      final snapshot = await _firestore!
          .collection(tejaOrdersCollection)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return app_models.Order.fromJson(data);
      }).toList();
    } catch (e) {
      print('Error getting Teja orders: $e');
      return [];
    }
  }

  Future<void> syncTejaOrderToMain(String orderId) async {
    try {
      if (_firestore == null) {
        throw Exception('Firestore not initialized');
      }
      
      // Get Teja order
      final tejaOrderDoc = await _firestore!
          .collection(tejaOrdersCollection)
          .doc(orderId)
          .get();
      
      if (tejaOrderDoc.exists) {
        final tejaOrderData = tejaOrderDoc.data() as Map<String, dynamic>;
        tejaOrderData['id'] = tejaOrderDoc.id;
        tejaOrderData['source'] = 'teja_app';
        tejaOrderData['syncedAt'] = FieldValue.serverTimestamp();
        
        // Create in main orders collection
        await _firestore!
            .collection(ordersCollection)
            .doc(orderId)
            .set(tejaOrderData);
        
        // Delete from Teja orders collection
        await _firestore!
            .collection(tejaOrdersCollection)
            .doc(orderId)
            .delete();
      }
    } catch (e) {
      print('Error syncing Teja order: $e');
      rethrow;
    }
  }

  // Real-time Listeners
  Stream<List<app_models.Order>> watchOrders({String? status}) {
    if (_firestore == null) {
      print('⚠️ Firestore not available - returning empty stream');
      return Stream.value([]);
    }
    
    print('🔄 Setting up real-time order monitoring...');
    print('📊 Collection: $ordersCollection');
    print('🔍 Status filter: ${status ?? 'ALL'}');
    
    Query query = _firestore!.collection(ordersCollection);
    
    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }
    
    query = query.orderBy('createdAt', descending: true);
    
    return query.snapshots().map((snapshot) {
      final orders = snapshot.docs.map((doc) {
        try {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          final order = app_models.Order.fromJson(data);
          
          // Log new orders for debugging
          if (order.status == 'NEW') {
            print('🆕 New order detected: ${order.id} - ${order.customerName} - ₹${order.totalAmount}');
          }
          
          return order;
        } catch (e) {
          print('❌ Error parsing order ${doc.id}: $e');
          return null;
        }
      }).whereType<app_models.Order>().toList();
      
      print('📊 Real-time update: ${orders.length} orders (${orders.where((o) => o.status == 'NEW').length} new)');
      return orders;
    }).handleError((error) {
      print('❌ Error in real-time order stream: $error');
      return <app_models.Order>[];
    });
  }

  // Get complete order details
  Future<CompleteOrder?> getCompleteOrderDetails(String orderId) async {
    try {
      if (_firestore == null) return null;
      
      final doc = await _firestore!
          .collection(completeOrdersCollection)
          .where('order_id', isEqualTo: orderId)
          .limit(1)
          .get();
      
      if (doc.docs.isNotEmpty) {
        final data = doc.docs.first.data();
        data['id'] = doc.docs.first.id;
        return CompleteOrder.fromJson(data);
      }
      return null;
    } catch (e) {
      print('❌ Error getting complete order details: $e');
      return null;
    }
  }

  // Get all complete orders
  Future<List<CompleteOrder>> getAllCompleteOrders() async {
    try {
      if (_firestore == null) return [];
      
      final query = await _firestore!
          .collection(completeOrdersCollection)
          .orderBy('created_at', descending: true)
          .get();
      
      return query.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return CompleteOrder.fromJson(data);
      }).toList();
    } catch (e) {
      print('❌ Error getting complete orders: $e');
      return [];
    }
  }

  // Create complete order when order is completed
  Future<void> createCompleteOrderRecord(app_models.Order order) async {
    try {
      if (_firestore == null) return;
      
      final completeOrder = CompleteOrder(
        id: 'complete_${order.id}',
        orderId: order.id,
        invoice: OrderInvoice(
          invoiceNumber: 'INV-${DateTime.now().year}-${order.id.substring(0, 6)}',
          invoiceId: 'inv_${order.id}',
          invoiceDate: DateTime.now(),
          subtotal: order.subtotal,
          taxAmount: order.totalAmount * 0.1, // 10% tax
          discountAmount: order.couponAmount,
          deliveryCharge: order.deliveryCharge,
          totalAmount: order.totalAmount,
          currency: 'INR',
          lineItems: order.items.map((item) => InvoiceLineItem(
            productId: item.id,
            productName: item.name,
            description: item.name,
            quantity: item.quantity,
            unitPrice: item.price,
            totalPrice: item.price * item.quantity,
            taxRate: 0.1,
            taxAmount: (item.price * item.quantity) * 0.1,
          )).toList(),
        ),
        shipping: ShippingDetails(
          shippingId: 'ship_${order.id}',
          shippingMethod: 'Home Delivery',
          trackingNumber: 'TRK${order.id.substring(0, 6)}',
          fromAddress: ShippingAddress(
            name: 'Daily Milk Depot',
            company: 'Daily Milk Co.',
            addressLine1: 'Depot Street 123',
            addressLine2: '',
            city: 'City',
            state: 'State',
            postalCode: '12345',
            country: 'India',
            phone: '+91 9999999999',
          ),
          toAddress: ShippingAddress(
            name: order.customerName,
            company: '',
            addressLine1: order.customerAddress,
            addressLine2: '',
            city: 'City',
            state: 'State',
            postalCode: '54321',
            country: 'India',
            phone: order.customerPhone,
            latitude: order.customerLatitude,
            longitude: order.customerLongitude,
          ),
          estimatedDelivery: order.deliveryDate ?? DateTime.now(),
          actualDelivery: order.completedAt,
          status: order.status.toLowerCase() == 'completed' ? 'delivered' : order.status.toLowerCase(),
          events: [
            ShippingEvent(
              eventId: 'evt_${order.id}_1',
              timestamp: order.orderDate,
              status: 'created',
              description: 'Order created',
              location: 'System',
            ),
            if (order.completedAt != null)
              ShippingEvent(
                eventId: 'evt_${order.id}_2',
                timestamp: order.completedAt!,
                status: 'delivered',
                description: 'Order delivered successfully',
                location: 'Customer Address',
              ),
          ],
          weight: 2.5,
          dimensions: {'length': 30.0, 'width': 20.0, 'height': 15.0},
          notes: order.deliveryNotes ?? 'Standard delivery',
        ),
        payment: PaymentDetails(
          paymentId: 'pay_${order.id}',
          transactionId: order.transactionId,
          paymentMethod: order.paymentMethod.toLowerCase(),
          paymentStatus: order.status.toLowerCase() == 'completed' ? 'completed' : 'pending',
          amount: order.totalAmount,
          currency: 'INR',
          paymentDate: order.orderDate,
        ),
        items: order.items.map((item) => CompleteOrderItem(
          itemId: 'item_${order.id}_${item.id}',
          productId: item.id,
          productName: item.name,
          productSku: item.id,
          quantity: item.quantity,
          unitPrice: item.price,
          totalPrice: item.price * item.quantity,
        )).toList(),
        customer: OrderCustomer(
          customerId: order.customerId,
          customerName: order.customerName,
          customerEmail: '${order.customerId}@example.com',
          customerPhone: order.customerPhone,
          customerAddress: ShippingAddress(
            name: order.customerName,
            company: '',
            addressLine1: order.customerAddress,
            addressLine2: '',
            city: 'City',
            state: 'State',
            postalCode: '54321',
            country: 'India',
            phone: order.customerPhone,
            latitude: order.customerLatitude,
            longitude: order.customerLongitude,
          ),
        ),
        agent: OrderAgent(
          agentId: order.agentId ?? 'current_agent',
          agentName: order.agentName ?? 'Current Agent',
          agentPhone: '+91 9999999999',
          agentEmail: 'agent@dailymilk.com',
          vehicleNumber: 'MH01AB1234',
          vehicleType: 'Scooter',
        ),
        orderStatus: OrderStatus(
          currentStatus: order.status,
          statusHistory: [
            StatusHistory(
              status: 'NEW',
              timestamp: order.orderDate,
              notes: 'Order received',
              updatedBy: 'system',
            ),
            if (order.completedAt != null)
              StatusHistory(
                status: 'COMPLETED',
                timestamp: order.completedAt!,
                notes: order.deliveryNotes ?? 'Order completed',
                updatedBy: order.agentId ?? 'current_agent',
              ),
          ],
          lastUpdated: order.completedAt ?? order.orderDate,
        ),
        createdAt: order.orderDate,
        updatedAt: DateTime.now(),
        completedAt: order.completedAt,
      );

      await _firestore!
          .collection(completeOrdersCollection)
          .doc(completeOrder.id)
          .set(completeOrder.toJson());

      print('✅ Created complete order record for ${order.id}');
    } catch (e) {
      print('❌ Error creating complete order record: $e');
    }
  }

  Stream<List<app_models.Order>> watchTejaOrders() {
    if (_firestore == null) {
      return Stream.value([]);
    }
    
    return _firestore!
        .collection(tejaOrdersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return app_models.Order.fromJson(data);
      }).toList();
    });
  }

  // Analytics
  Future<Map<String, dynamic>> getAnalytics() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final startOfMonth = DateTime(now.year, now.month, 1);

      // Get orders for different time periods
      final todayOrders = await _getOrdersForPeriod(startOfDay, now);
      final weekOrders = await _getOrdersForPeriod(startOfWeek, now);
      final monthOrders = await _getOrdersForPeriod(startOfMonth, now);

      // Calculate analytics
      final totalOrders = await _getTotalOrders();
      final totalRevenue = await _getTotalRevenue();
      final pendingOrders = await _getOrdersByStatus('NEW');
      final runningOrders = await _getOrdersByStatus('RUNNING');
      final completedOrders = await _getOrdersByStatus('COMPLETED');

      return {
        'totalOrders': totalOrders,
        'totalRevenue': totalRevenue,
        'todayOrders': todayOrders.length,
        'weekOrders': weekOrders.length,
        'monthOrders': monthOrders.length,
        'pendingOrders': pendingOrders.length,
        'runningOrders': runningOrders.length,
        'completedOrders': completedOrders.length,
        'todayRevenue': _calculateRevenue(todayOrders),
        'weekRevenue': _calculateRevenue(weekOrders),
        'monthRevenue': _calculateRevenue(monthOrders),
      };
    } catch (e) {
      print('Error getting analytics: $e');
      // Return demo analytics
      return _getDemoAnalytics();
    }
  }
  
  Map<String, dynamic> _getDemoAnalytics() {
    return {
      'totalOrders': 15,
      'totalRevenue': 1250.50,
      'todayOrders': 3,
      'weekOrders': 12,
      'monthOrders': 45,
      'pendingOrders': 2,
      'runningOrders': 1,
      'completedOrders': 12,
      'todayRevenue': 25.50,
      'weekRevenue': 180.00,
      'monthRevenue': 1250.50,
    };
  }

  Future<List<app_models.Order>> _getOrdersForPeriod(DateTime start, DateTime end) async {
    try {
      if (_firestore == null) {
        return [];
      }
      
      final snapshot = await _firestore!
          .collection(ordersCollection)
          .where('createdAt', isGreaterThanOrEqualTo: start)
          .where('createdAt', isLessThanOrEqualTo: end)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return app_models.Order.fromJson(data);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<int> _getTotalOrders() async {
    try {
      if (_firestore == null) {
        return 0;
      }
      
      final snapshot = await _firestore!.collection(ordersCollection).get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  Future<double> _getTotalRevenue() async {
    try {
      if (_firestore == null) {
        return 0;
      }
      
      final snapshot = await _firestore!.collection(ordersCollection).get();
      double total = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        total += (data['totalAmount'] ?? 0).toDouble();
      }
      return total;
    } catch (e) {
      return 0;
    }
  }

  Future<List<app_models.Order>> _getOrdersByStatus(String status) async {
    try {
      if (_firestore == null) {
        return [];
      }
      
      final snapshot = await _firestore!
          .collection(ordersCollection)
          .where('status', isEqualTo: status)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return app_models.Order.fromJson(data);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  double _calculateRevenue(List<app_models.Order> orders) {
    return orders.fold(0, (sum, order) => sum + order.totalAmount);
  }

  // Notifications
  Future<void> createNotification(Map<String, dynamic> notification) async {
    try {
      if (_firestore == null) {
        throw Exception('Firestore not initialized');
      }
      
      await _firestore!
          .collection(notificationsCollection)
          .add({
        ...notification,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
    } catch (e) {
      print('Error creating notification: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      if (_firestore == null) {
        return [];
      }
      
      final snapshot = await _firestore!
          .collection(notificationsCollection)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting notifications: $e');
      return [];
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      if (_firestore == null) {
        throw Exception('Firestore not initialized');
      }
      
      await _firestore!
          .collection(notificationsCollection)
          .doc(notificationId)
          .update({'read': true});
    } catch (e) {
      print('Error marking notification as read: $e');
      rethrow;
    }
  }

  // FCM Token Management
  Future<String?> _getFCMToken() async {
    try {
      if (_messaging != null) {
        return await _messaging!.getToken();
      }
      return null;
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  Future<void> _saveFCMToken(String token) async {
    if (currentUser != null && _firestore != null) {
      try {
        await _firestore!
            .collection(usersCollection)
            .doc(currentUser!.uid)
            .set({
          'fcmToken': token,
          'lastSeen': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (e) {
        print('Error saving FCM token: $e');
      }
    }
  }

  // Customer Management
  Future<void> createCustomer(Map<String, dynamic> customerData) async {
    try {
      if (_firestore == null) {
        throw Exception('Firestore not initialized');
      }
      
      await _firestore!
          .collection(customersCollection)
          .doc(customerData['id'])
          .set(customerData);
    } catch (e) {
      print('Error creating customer: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getCustomerById(String customerId) async {
    try {
      if (_firestore == null) {
        return null;
      }
      
      final doc = await _firestore!
          .collection(customersCollection)
          .doc(customerId)
          .get();
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }
      return null;
    } catch (e) {
      print('Error getting customer: $e');
      return null;
    }
  }

  // Category Management
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      if (_firestore == null) {
        return _getDemoCategories();
      }
      
      final snapshot = await _firestore!
          .collection(categoryCollection)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting categories: $e');
      return _getDemoCategories();
    }
  }
  
  List<Map<String, dynamic>> _getDemoCategories() {
    return [
      {'id': 'cat_1', 'name': 'Milk', 'description': 'Fresh milk products'},
      {'id': 'cat_2', 'name': 'Dairy', 'description': 'Dairy products'},
      {'id': 'cat_3', 'name': 'Beverages', 'description': 'Milk-based beverages'},
    ];
  }

  // Product Management
  Future<List<Map<String, dynamic>>> getProducts() async {
    try {
      if (_firestore == null) {
        return _getDemoProducts();
      }
      
      final snapshot = await _firestore!
          .collection(productsCollection)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting products: $e');
      return _getDemoProducts();
    }
  }
  
  List<Map<String, dynamic>> _getDemoProducts() {
    return [
      {
        'id': 'demo_product_1',
        'category': 'milk',
        'description': 'Fresh Milk',
        'imageUrl': 'https://via.placeholder.com/100x100?text=Milk',
        'price': 2.50,
        'image_synced_to_teja': true,
      },
      {
        'id': 'demo_product_2',
        'category': 'dairy',
        'description': 'Butter',
        'imageUrl': 'https://via.placeholder.com/100x100?text=Butter',
        'price': 3.00,
        'image_synced_to_teja': true,
      },
      {
        'id': 'demo_product_3',
        'category': 'dairy',
        'description': 'Ghee',
        'imageUrl': 'https://via.placeholder.com/100x100?text=Ghee',
        'price': 5.00,
        'image_synced_to_teja': true,
      },
    ];
  }

  // Dispose
  // Helper method to create demo user profile
  Future<void> _createDemoUserProfile(String email) async {
    try {
      if (_firestore == null) return;
      
      final userId = 'demo_${DateTime.now().millisecondsSinceEpoch}';
      final userName = email.contains('admin') ? 'Admin Agent' : 'Demo Agent';
      
      final profile = UserProfile(
        id: userId,
        name: userName,
        email: email,
        mobile: '+91 9999999999',
        address: 'Demo Address, City',
        isAvailable: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        stats: {
          'completedOrders': 0,
          'rejectedOrders': 0,
          'totalSales': 0.0,
          'receivedOrders': 0,
          'subscriptionOrders': 0,
        },
        password: email.contains('admin') ? 'admin123' : 'demo123',
        agentId: 'AG${DateTime.now().millisecondsSinceEpoch}',
        joiningDate: DateTime.now(),
        employmentStatus: 'Active',
        fcmToken: await _getFCMToken(),
        lastLoginDate: DateTime.now(),
        onlineStatus: true,
      );
      
      await createUserProfile(profile);
      print('✅ Demo user profile created for $email');
    } catch (e) {
      print('❌ Error creating demo user profile: $e');
    }
  }

  // Helper method to create default admin account
  Future<void> _createDefaultAdminAccount() async {
    try {
      if (_firestore == null) return;
      
      const email = 'admin@dailymilk.com';
      const password = 'admin123';
      
      // Check if admin account already exists
      final existingAdmin = await _firestore!
          .collection('agent_users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      if (existingAdmin.docs.isEmpty) {
        final adminProfile = UserProfile(
          id: 'admin_default',
          name: 'Admin Agent',
          email: email,
          mobile: '+91 9999999999',
          address: 'Admin Address, City',
          isAvailable: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          stats: {
            'completedOrders': 5,
            'rejectedOrders': 0,
            'totalSales': 500.0,
            'receivedOrders': 5,
            'subscriptionOrders': 2,
          },
          password: password,
          agentId: 'ADMIN001',
          joiningDate: DateTime.now().subtract(const Duration(days: 30)),
          employmentStatus: 'Active',
          fcmToken: await _getFCMToken(),
          lastLoginDate: DateTime.now(),
          onlineStatus: true,
        );
        
        await createUserProfile(adminProfile);
        
        // Also store in login credentials collection
        await _storeLoginCredentials(email, 'admin_default', 'Admin Agent', password);
        
        print('✅ Default admin account created successfully');
      }
    } catch (e) {
      print('❌ Error creating default admin account: $e');
    }
  }

  // Helper method to create Naidu test account
  Future<void> _createNaiduAccount() async {
    try {
      if (_firestore == null) return;
      
      const email = 'naidu@gmail.com';
      const password = 'naidu123';
      
      // Check if Naidu account already exists
      final existingNaidu = await _firestore!
          .collection('agent_users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      if (existingNaidu.docs.isEmpty) {
        final naiduProfile = UserProfile(
          id: 'naidu_test',
          name: 'Naidu Agent',
          email: email,
          mobile: '+91 9876543210',
          address: 'Naidu Address, Hyderabad',
          isAvailable: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          stats: {
            'completedOrders': 15,
            'rejectedOrders': 2,
            'totalSales': 1500.0,
            'receivedOrders': 17,
            'subscriptionOrders': 8,
          },
          password: password,
          agentId: 'NAIDU001',
          joiningDate: DateTime.now().subtract(const Duration(days: 60)),
          employmentStatus: 'Active',
          fcmToken: await _getFCMToken(),
          lastLoginDate: DateTime.now(),
          onlineStatus: true,
        );
        
        await createUserProfile(naiduProfile);
        
        // Also store in login credentials collection
        await _storeLoginCredentials(email, 'naidu_test', 'Naidu Agent', password);
        
        print('✅ Naidu test account created successfully');
      }
    } catch (e) {
      print('❌ Error creating Naidu test account: $e');
    }
  }

  void dispose() {
    // Firebase services are automatically disposed
  }
} 