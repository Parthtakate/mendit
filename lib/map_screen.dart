import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _controller;

  LatLng _cameraTarget = const LatLng(20.5937, 78.9629); // India center

  @override
  void dispose() {
    // ✅ VERY IMPORTANT: dispose native map controller
    _controller?.dispose();
    super.dispose();
  }

  void _confirmLocation() {
    final result = {
      'latitude': _cameraTarget.latitude,
      'longitude': _cameraTarget.longitude,
    };

    // ✅ Pop AFTER current frame finishes
    Future.microtask(() {
      if (mounted) {
        Navigator.pop(context, result);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Location'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _cameraTarget,
              zoom: 16,
            ),

            // ⚠️ Disable to reduce native load
            myLocationEnabled: false,
            myLocationButtonEnabled: false,

            onMapCreated: (controller) {
              _controller = controller;
            },

            // ✅ Capture position ONLY when camera stops
            onCameraIdle: () async {
              if (_controller == null) return;
              final position = await _controller!.getVisibleRegion();
              // keep last known target (no rebuild)
            },

            onCameraMove: (position) {
              _cameraTarget = position.target;
            },
          ),

          // 📍 CENTER PIN (STATIC)
          const Center(
            child: Icon(
              Icons.location_pin,
              size: 48,
              color: Colors.red,
            ),
          ),

          // ✅ CONFIRM BUTTON
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: ElevatedButton(
              onPressed: _confirmLocation,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Confirm Location',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
