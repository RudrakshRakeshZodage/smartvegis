import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../services/location_service.dart';

import 'package:geocoding/geocoding.dart';

class LocationPickerScreen extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;

  const LocationPickerScreen({super.key, this.initialLat, this.initialLng});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  LatLng _selectedLocation = const LatLng(28.6139, 77.2090); // Default New Delhi
  String _address = "Locating...";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    if (widget.initialLat != null && widget.initialLng != null) {
      _selectedLocation = LatLng(widget.initialLat!, widget.initialLng!);
    } else {
      try {
        final loc = await LocationService().getCurrentLocation();
        if (loc != null) {
          _selectedLocation = LatLng(loc['latitude'], loc['longitude']);
        }
      } catch (e) {
        // Fallback
      }
    }
    
    // Initial fetch of address for the location
    _getAddressFromLatLng(_selectedLocation);
    
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _getAddressFromLatLng(LatLng pos) async {
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
        if (placemarks.isNotEmpty) {
           Placemark place = placemarks[0];
           if (mounted) {
             setState(() {
               _address = "${place.street}, ${place.locality}, ${place.country}";
             });
           }
        }
      } catch (e) {
         if (mounted) setState(() => _address = "${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}");
      }
  }

  Future<void> _searchLocation() async {
      final query = _searchController.text.trim();
      if (query.isEmpty) return;
      
      try {
        List<Location> locations = await locationFromAddress(query);
        if (locations.isNotEmpty) {
           final loc = locations.first;
           final newPos = LatLng(loc.latitude, loc.longitude);
           _mapController.move(newPos, 15);
           setState(() {
             _selectedLocation = newPos;
           });
           _getAddressFromLatLng(newPos);
        } else {
           if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location not found')));
        }
      } catch (e) {
         if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Search failed: $e')));
      }
  }

  void _onPositionChanged(MapCamera position, bool hasGesture) {
     if (hasGesture) {
       setState(() {
         _selectedLocation = position.center;
       });
       _address = "${_selectedLocation.latitude.toStringAsFixed(4)}, ${_selectedLocation.longitude.toStringAsFixed(4)}";
     }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pick Location")),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLocation,
              initialZoom: 15.0,
              onPositionChanged: _onPositionChanged,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.smartvegis.store',
              ),
            ],
          ),
          
          // Center Pin
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 40), 
              child: Icon(Icons.location_on, size: 50, color: Colors.red),
            ),
          ),
          
          // Search Bar
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: SafeArea(
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: 'Search "Connaught Place"',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(10),
                          ),
                          onSubmitted: (_) => _searchLocation(),
                        ),
                      ),
                      IconButton(icon: const Icon(Icons.search), onPressed: _searchLocation),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Bottom Card
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))]
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Confirm Location", style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(_address, style: const TextStyle(color: Colors.grey), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Return result
                        Navigator.pop(context, {
                          'latitude': _selectedLocation.latitude,
                          'longitude': _selectedLocation.longitude,
                          'address': _address // In a real app, use Geocoding API here
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black, 
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16)
                      ),
                      child: const Text("Confirm this Location"),
                    ),
                  )
                ],
              ),
            ),
          ),
          
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
        ],
      ),
    );
  }
}
