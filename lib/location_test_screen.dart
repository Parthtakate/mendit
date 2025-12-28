import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class LocationTestScreen extends StatefulWidget {
  const LocationTestScreen({super.key});

  @override
  State<LocationTestScreen> createState() => _LocationTestScreenState();
}

class _LocationTestScreenState extends State<LocationTestScreen> {
  String locationText = 'Press the button to get location';
  bool loading = false;

  Future<void> getLocation() async {
    setState(() => loading = true);

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          locationText = 'Location permission denied';
          loading = false;
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      setState(() {
        locationText =
        'Latitude: ${position.latitude}\nLongitude: ${position.longitude}';
        loading = false;
      });
    } catch (e) {
      setState(() {
        locationText = 'Failed to get location';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Location Test')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(locationText, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : getLocation,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Get Current Location'),
            ),
          ],
        ),
      ),
    );
  }
}
