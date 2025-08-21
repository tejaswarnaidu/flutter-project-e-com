import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/location_service.dart';
import '../../core/services/firebase_service.dart';
import '../../core/models/order.dart';
import '../../core/providers/app_provider.dart';

class MapsPage extends StatefulWidget {
  const MapsPage({Key? key}) : super(key: key);

  @override
  State<MapsPage> createState() => _MapsPageState();
}

class _MapsPageState extends State<MapsPage> {
  GoogleMapController? _mapController;
  final LocationService _locationService = LocationService();
  final FirebaseService _firebaseService = FirebaseService();
  
  Position? _currentPosition;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  List<Order> _orders = [];
  Order? _selectedOrder;
  bool _isLoading = true;
  bool _isTrackingLocation = false;
  StreamSubscription<Position>? _locationSubscription;
  StreamSubscription<List<Order>>? _ordersSubscription;

  // Default camera position (you can change this to your preferred location)
  static const CameraPosition _defaultCameraPosition = CameraPosition(
    target: LatLng(12.9716, 77.5946), // Bangalore coordinates
    zoom: 14.0,
  );

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _ordersSubscription?.cancel();
    _locationService.stopLocationTracking();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    try {
      // Request location permission and get current location
      bool hasPermission = await _locationService.requestLocationPermission();
      if (!hasPermission) {
        if (mounted) _showLocationPermissionDialog();
        return;
      }

      // Get current location with timeout
      Position? position = await _locationService.getCurrentLocation();
      if (position != null && mounted) {
        setState(() {
          _currentPosition = position;
        });
        _updateAgentLocationMarker();
      }

      // Start location tracking with debounced updates
      bool trackingStarted = await _locationService.startLocationTracking();
      if (trackingStarted && mounted) {
        _isTrackingLocation = true;
        _locationSubscription = _locationService.locationStream?.listen(
          (position) {
            if (mounted) {
              setState(() {
                _currentPosition = position;
              });
              _updateAgentLocationMarker();
            }
          },
          onError: (error) {
            print('Location tracking error: $error');
          },
        );
      }

      // Load orders with delay to prevent blocking UI
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        _loadOrders();
      }
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error initializing map: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showErrorDialog('Failed to initialize map: $e');
      }
    }
  }

  void _loadOrders() {
    _ordersSubscription = _firebaseService.watchOrders().listen(
      (orders) {
        if (mounted) {
          final filteredOrders = orders.where((order) => 
            order.status != 'COMPLETED' && 
            order.customerLatitude != null && 
            order.customerLongitude != null
          ).toList();
          
          setState(() {
            _orders = filteredOrders;
          });
          
          // Update markers with delay to prevent UI blocking
          Future.microtask(() {
            if (mounted) _updateOrderMarkers();
          });
        }
      },
      onError: (error) {
        print('Orders subscription error: $error');
      },
    );
  }

  void _updateAgentLocationMarker() {
    if (_currentPosition == null) return;

    final agentMarker = Marker(
      markerId: const MarkerId('agent_location'),
      position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      infoWindow: const InfoWindow(
        title: 'Your Location',
        snippet: 'Agent current position',
      ),
    );

    setState(() {
      _markers.removeWhere((marker) => marker.markerId.value == 'agent_location');
      _markers.add(agentMarker);
    });

    // Move camera to current location if this is the first update
    if (_mapController != null && _markers.length == 1) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        ),
      );
    }
  }

  void _updateOrderMarkers() {
    // Remove existing order markers
    _markers.removeWhere((marker) => marker.markerId.value.startsWith('order_'));

    // Add markers for each order
    for (Order order in _orders) {
      if (order.customerLatitude != null && order.customerLongitude != null) {
        final marker = Marker(
          markerId: MarkerId('order_${order.id}'),
          position: LatLng(order.customerLatitude!, order.customerLongitude!),
          icon: _getMarkerIcon(order.status),
          infoWindow: InfoWindow(
            title: order.customerName,
            snippet: '${order.customerAddress}\nTap for details',
          ),
          onTap: () => _onOrderMarkerTapped(order),
        );
        _markers.add(marker);
      }
    }

    setState(() {});
  }

  BitmapDescriptor _getMarkerIcon(String status) {
    switch (status.toUpperCase()) {
      case 'NEW':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
      case 'RUNNING':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      default:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }

  void _onOrderMarkerTapped(Order order) {
    setState(() {
      _selectedOrder = order;
    });
    _showOrderDetailsBottomSheet(order);
  }

  void _showOrderDetailsBottomSheet(Order order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Order header
              Row(
                children: [
                  Icon(Icons.shopping_bag, color: order.getStatusColor()),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Order #${order.id.substring(0, 8)}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: order.getStatusColor().withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      order.getStatusText(),
                      style: TextStyle(
                        color: order.getStatusColor(),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Customer details
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(Icons.person, 'Customer', order.customerName),
                      _buildDetailRow(Icons.phone, 'Phone', order.customerPhone),
                      _buildDetailRow(Icons.location_on, 'Address', order.customerAddress),
                      _buildDetailRow(Icons.attach_money, 'Total Amount', '₹${order.totalAmount.toStringAsFixed(2)}'),
                      
                      if (_currentPosition != null && order.customerLatitude != null && order.customerLongitude != null) ...[
                        const SizedBox(height: 16),
                        _buildDistanceInfo(order),
                      ],
                      
                      const SizedBox(height: 16),
                      const Text(
                        'Order Items:',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...order.items.map((item) => _buildOrderItem(item)),
                      
                      const SizedBox(height: 16),
                      if (order.notes != null && order.notes!.isNotEmpty) ...[
                        const Text(
                          'Delivery Notes:',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(order.notes!),
                        const SizedBox(height: 16),
                      ],
                    ],
                  ),
                ),
              ),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showRouteToCustomer(order),
                      icon: const Icon(Icons.directions),
                      label: const Text('Show Route'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _callCustomer(order),
                      icon: const Icon(Icons.phone),
                      label: const Text('Call'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: order.status == 'RUNNING' ? () => _markAsDelivered(order) : null,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Complete Delivery'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: order.status == 'RUNNING' ? Colors.green : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistanceInfo(Order order) {
    if (_currentPosition == null || order.customerLatitude == null || order.customerLongitude == null) {
      return const SizedBox.shrink();
    }

    double distance = _locationService.calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      order.customerLatitude!,
      order.customerLongitude!,
    );

    String formattedDistance = _locationService.formatDistance(distance);
    String estimatedTime = _locationService.estimateTravelTime(distance);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.navigation, color: Colors.blue),
          const SizedBox(width: 8),
          Text(
            '$formattedDistance • $estimatedTime',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(OrderItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  'Qty: ${item.quantity}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Text(
            '₹${item.totalPrice.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _showRouteToCustomer(Order order) {
    if (_currentPosition == null || order.customerLatitude == null || order.customerLongitude == null) {
      _showErrorDialog('Unable to calculate route. Location data is missing.');
      return;
    }

    Navigator.pop(context); // Close bottom sheet
    _drawRouteToCustomer(order);
  }

  void _drawRouteToCustomer(Order order) {
    if (_currentPosition == null || order.customerLatitude == null || order.customerLongitude == null) return;

    final polyline = Polyline(
      polylineId: PolylineId('route_to_${order.id}'),
      points: [
        LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        LatLng(order.customerLatitude!, order.customerLongitude!),
      ],
      color: Colors.blue,
      width: 4,
      patterns: [PatternItem.dash(20), PatternItem.gap(10)],
    );

    setState(() {
      _polylines.clear();
      _polylines.add(polyline);
    });

    // Fit camera to show both points
    _fitCameraToPoints([
      LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
      LatLng(order.customerLatitude!, order.customerLongitude!),
    ]);
  }

  void _fitCameraToPoints(List<LatLng> points) {
    if (points.isEmpty || _mapController == null) return;

    double minLat = points.map((p) => p.latitude).reduce((a, b) => a < b ? a : b);
    double maxLat = points.map((p) => p.latitude).reduce((a, b) => a > b ? a : b);
    double minLng = points.map((p) => p.longitude).reduce((a, b) => a < b ? a : b);
    double maxLng = points.map((p) => p.longitude).reduce((a, b) => a > b ? a : b);

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        100.0, // padding
      ),
    );
  }

  Future<void> _callCustomer(Order order) async {
    try {
      final Uri phoneUri = Uri(scheme: 'tel', path: order.customerPhone);
      if (await canLaunchUrl(phoneUri)) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Call Customer'),
            content: Text('Call ${order.customerName} at ${order.customerPhone}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  try {
                    await launchUrl(phoneUri);
                  } catch (e) {
                    if (mounted) {
                      _showErrorDialog('Could not make phone call: $e');
                    }
                  }
                },
                child: const Text('Call'),
              ),
            ],
          ),
        );
      } else {
        _showErrorDialog('Phone calling is not supported on this device');
      }
    } catch (e) {
      _showErrorDialog('Error initiating phone call: $e');
    }
  }

  Future<void> _markAsDelivered(Order order) async {
    // Show delivery confirmation dialog
    _showDeliveryConfirmationDialog(order);
  }

  void _showDeliveryConfirmationDialog(Order order) {
    final TextEditingController notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            const SizedBox(width: 8),
            const Text('Complete Delivery'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order details
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.id.substring(0, 8)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('Customer: ${order.customerName}'),
                    Text('Phone: ${order.customerPhone}'),
                    Text('Total: ₹${order.totalAmount.toStringAsFixed(2)}'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Delivery notes
              const Text(
                'Delivery Notes (Optional):',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add any delivery notes, customer feedback, or special instructions...',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 16),
              
              // Location info
              if (_currentPosition != null) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.green, size: 16),
                      const SizedBox(width: 4),
                      const Text(
                        'Delivery location will be recorded',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              
              const Text(
                '⚠️ This action cannot be undone. The order will be marked as completed and the admin will be notified.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () => _completeDelivery(order, notesController.text),
            icon: const Icon(Icons.check),
            label: const Text('Complete Delivery'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _completeDelivery(Order order, String deliveryNotes) async {
    try {
      // Close confirmation dialog
      Navigator.pop(context);
      
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Completing delivery...'),
            ],
          ),
        ),
      );

      // Get current user info from provider
      final provider = context.read<AppProvider>();
      final userData = provider.userData;
      final agentId = userData?['id'] ?? 'agent_${DateTime.now().millisecondsSinceEpoch}';
      final agentName = userData?['displayName'] ?? userData?['email'] ?? 'Current Agent';

      // Complete delivery with full tracking
      await _firebaseService.completeDelivery(
        orderId: order.id,
        agentId: agentId,
        agentName: agentName,
        deliveryNotes: deliveryNotes.isNotEmpty ? deliveryNotes : null,
        deliveryLatitude: _currentPosition?.latitude,
        deliveryLongitude: _currentPosition?.longitude,
      );

      Navigator.pop(context); // Close loading dialog
      Navigator.pop(context); // Close bottom sheet

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Delivery Completed! 🎉'),
                    Text(
                      'Order #${order.id.substring(0, 8)} • Admin notified',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Clear route if it was showing this order
      if (_polylines.any((p) => p.polylineId.value == 'route_to_${order.id}')) {
        setState(() {
          _polylines.clear();
        });
      }
    } catch (e) {
      Navigator.pop(context); // Close loading dialog
      _showErrorDialog('Failed to complete delivery: $e');
    }
  }

  void _showLocationPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text('This app needs location permission to show your current position and calculate routes to customers.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _initializeMap();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Map'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _isTrackingLocation ? null : () => _initializeMap(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: _currentPosition != null ? _centerOnCurrentLocation : null,
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
              initialCameraPosition: _currentPosition != null
                  ? CameraPosition(
                      target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                      zoom: 14.0,
                    )
                  : _defaultCameraPosition,
              onMapCreated: (GoogleMapController controller) {
                _mapController = controller;
              },
              markers: _markers,
              polylines: _polylines,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: true,
              mapToolbarEnabled: false,
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_orders.isNotEmpty)
            FloatingActionButton(
              heroTag: "show_all",
              onPressed: _showAllOrders,
              backgroundColor: Colors.orange,
              child: const Icon(Icons.list),
            ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: "my_location",
            onPressed: _centerOnCurrentLocation,
            backgroundColor: Colors.blue,
            child: const Icon(Icons.my_location),
          ),
        ],
      ),
    );
  }

  void _centerOnCurrentLocation() {
    if (_currentPosition != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        ),
      );
    }
  }

  void _showAllOrders() {
    if (_orders.isEmpty) return;

    List<LatLng> allPoints = [];
    if (_currentPosition != null) {
      allPoints.add(LatLng(_currentPosition!.latitude, _currentPosition!.longitude));
    }
    
    for (Order order in _orders) {
      if (order.customerLatitude != null && order.customerLongitude != null) {
        allPoints.add(LatLng(order.customerLatitude!, order.customerLongitude!));
      }
    }

    if (allPoints.isNotEmpty) {
      _fitCameraToPoints(allPoints);
    }
  }
} 