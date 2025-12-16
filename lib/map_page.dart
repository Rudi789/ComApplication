import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'home_page.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final Completer<GoogleMapController> _controller = Completer();
  LatLng _initial = const LatLng(-26.2041, 28.0473); // fallback (Pretoria)
  final Set<Marker> _markers = {};
  StreamSubscription<QuerySnapshot>? _reportsSub;
  bool _isLocationLoading = false;
  final Set<Circle> _circles = {};

  @override
  void initState() {
    super.initState();
    _initLocation();
    _listenReports();
  }

  Future<void> _initLocation() async {
    try {
      setState(() => _isLocationLoading = true);

      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled');
        if (mounted) setState(() => _isLocationLoading = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('Location permissions are denied');
          if (mounted) setState(() => _isLocationLoading = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are permanently denied');
        if (mounted) setState(() => _isLocationLoading = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 10));

      if (!mounted) {
        return;
      }
      final userLatLng = LatLng(position.latitude, position.longitude);
      setState(() {
        _initial = userLatLng;
        _isLocationLoading = false;
      });
      _setUserLocationMarker(userLatLng, position.accuracy);

      // Only animate camera if controller is ready
      if (!mounted) {
        return;
      }
      if (_controller.isCompleted) {
        final controller = await _controller.future;
        controller.animateCamera(CameraUpdate.newLatLng(_initial));
      }
    } catch (e) {
      debugPrint('Location init error: $e');
      if (mounted) {
        setState(() => _isLocationLoading = false);
      }
    }
  }

  void _listenReports() {
    _reportsSub = FirebaseFirestore.instance
        .collection('reports')
        .snapshots()
        .listen(
          (QuerySnapshot snapshot) {
            final newMarkers = <Marker>{};

            for (final doc in snapshot.docs) {
              final data = doc.data() as Map<String, dynamic>?;
              if (data == null) continue;

              LatLng? position;

              try {
                if (data['location'] is GeoPoint) {
                  final geoPoint = data['location'] as GeoPoint;
                  position = LatLng(geoPoint.latitude, geoPoint.longitude);
                } else if (data['lat'] != null && data['lng'] != null) {
                  position = LatLng(
                    (data['lat'] as num).toDouble(),
                    (data['lng'] as num).toDouble(),
                  );
                }

                if (position != null) {
                  final markerId = MarkerId(doc.id);
                  newMarkers.add(
                    Marker(
                      markerId: markerId,
                      position: position,
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueRed,
                      ),
                      infoWindow: InfoWindow(
                        title: data['title']?.toString() ?? 'Report',
                        snippet: data['category']?.toString() ?? '',
                        onTap: () {
                          // TODO: Implement report detail navigation
                          _showReportDetails(doc.id, data);
                        },
                      ),
                    ),
                  );
                }
              } catch (e) {
                debugPrint('Error processing marker for doc ${doc.id}: $e');
              }
            }

            if (mounted) {
              setState(() {
                final userMarkers = _markers
                    .where((m) => m.markerId.value.startsWith('user_'))
                    .toSet();
                _markers.clear();
                _markers.addAll(userMarkers);
                _markers.addAll(newMarkers);
              });
              // After updating markers, adjust camera to include all markers
              if (newMarkers.isNotEmpty) {
                _fitMapToMarkers();
              }
            }
          },
          onError: (error) {
            debugPrint('Reports listen error: $error');
          },
        );
  }

  void _showReportDetails(String docId, Map<String, dynamic> data) {
    // TODO: Implement navigation to report details
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(data['title']?.toString() ?? 'Report Details'),
        content: Text(
          'Category: ${data['category']?.toString() ?? 'N/A'}\n'
          'ID: $docId',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _setUserLocationMarker(LatLng loc, double accuracyMeters) {
    final mid = MarkerId('user_${loc.latitude}_${loc.longitude}');
    final userMarker = Marker(
      markerId: mid,
      position: loc,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      infoWindow: const InfoWindow(
        title: 'You',
        snippet: 'Your current location',
      ),
    );
    final circleId = CircleId('user_circle');
    final circle = Circle(
      circleId: circleId,
      center: loc,
      radius: accuracyMeters > 0 ? accuracyMeters : 50.0,
      fillColor: const Color.fromRGBO(33, 150, 243, 0.1),
      strokeColor: const Color.fromRGBO(33, 150, 243, 0.4),
      strokeWidth: 2,
    );

    setState(() {
      // Keep report markers while updating or inserting the user marker and circle
      final reportMarkers = _markers
          .where((m) => !m.markerId.value.startsWith('user_'))
          .toSet();
      _markers.clear();
      _markers.addAll(reportMarkers);
      _markers.add(userMarker);
      _circles.clear();
      _circles.add(circle);
    });
  }

  Future<void> _fitMapToMarkers() async {
    try {
      if (!_controller.isCompleted) return;
      final controller = await _controller.future;
      final all = _markers.toList();
      if (all.isEmpty) return;

      double minLat = all.first.position.latitude;
      double maxLat = minLat;
      double minLng = all.first.position.longitude;
      double maxLng = minLng;

      for (final m in all) {
        final lat = m.position.latitude;
        final lng = m.position.longitude;
        if (lat < minLat) minLat = lat;
        if (lat > maxLat) maxLat = lat;
        if (lng < minLng) minLng = lng;
        if (lng > maxLng) maxLng = lng;
      }

      final bounds = LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      );

      await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
    } catch (e) {
      debugPrint('Fit markers error: $e');
    }
  }

  Future<void> _animateToCurrentLocation() async {
    try {
      setState(() => _isLocationLoading = true);

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() => _isLocationLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location services are disabled')),
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      ).timeout(const Duration(seconds: 10));

      final target = LatLng(position.latitude, position.longitude);
      // _userLocation intentionally not stored; marker/circle applied via _setUserLocationMarker
      _setUserLocationMarker(target, position.accuracy);

      if (_controller.isCompleted) {
        final controller = await _controller.future;
        await controller.animateCamera(CameraUpdate.newLatLngZoom(target, 15));
      }

      setState(() => _isLocationLoading = false);
    } catch (e) {
      debugPrint('Current location error: $e');
      if (mounted) {
        setState(() => _isLocationLoading = false);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not get current location')),
        );
      }
    }
  }

  @override
  void dispose() {
    _reportsSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
          (route) => false,
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Map'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomePage()),
                (route) => false,
              );
            },
          ),
        ),
        body: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(target: _initial, zoom: 12),
              myLocationEnabled: true,
              myLocationButtonEnabled: false, // We'll use our own FAB
              markers: _markers,
              circles: _circles,
              onMapCreated: (GoogleMapController controller) {
                _controller.complete(controller);
              },
            ),
            if (_isLocationLoading)
              const Center(child: CircularProgressIndicator()),
            // Debug overlay showing initial coords and marker count
            Positioned(
              left: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DefaultTextStyle(
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Initial: ${_initial.latitude.toStringAsFixed(4)}, ${_initial.longitude.toStringAsFixed(4)}',
                      ),
                      Text('Markers: ${_markers.length}'),
                      Text(
                        'Location loading: ${_isLocationLoading ? 'yes' : 'no'}',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FloatingActionButton(
              heroTag: 'location_fab',
              onPressed: _isLocationLoading ? null : _animateToCurrentLocation,
              child: const Icon(Icons.my_location),
            ),
            const SizedBox(height: 16),
            FloatingActionButton(
              heroTag: 'refresh_fab',
              onPressed: _isLocationLoading ? null : _initLocation,
              child: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
    );
  }
}
