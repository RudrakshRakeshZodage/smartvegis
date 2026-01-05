import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geocoding/geocoding.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
import 'package:go_router/go_router.dart';

class VendorMapScreen extends StatefulWidget {
  const VendorMapScreen({super.key});

  @override
  State<VendorMapScreen> createState() => _VendorMapScreenState();
}

class _VendorMapScreenState extends State<VendorMapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  List<Marker> _markers = [];
  LatLng _currentCenter = const LatLng(19.3919, 72.8397); // Default Vasai
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadVendors();
  }

  void _loadVendors() {
    final firestore = Provider.of<FirestoreService>(context, listen: false);
    firestore.getVendors().listen((vendors) {
      if (!mounted) return;
      setState(() {
        _markers = vendors.where((v) => v.latitude != null && v.longitude != null).map((v) {
          return Marker(
            point: LatLng(v.latitude!, v.longitude!),
            width: 80,
            height: 80,
            child: GestureDetector(
              onTap: () => _showVendorInfo(v),
              child: Column(
                children: [
                   Container(
                     padding: const EdgeInsets.all(4),
                     decoration: BoxDecoration(
                       color: Colors.white,
                       shape: BoxShape.circle,
                       boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                       border: Border.all(color: Colors.green, width: 2),
                     ),
                     child: const Icon(Icons.store, color: Colors.green),
                   ),
                   Container(
                     padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                     decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
                     child: Text(v.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                   ),
                ],
              ),
            ),
          );
        }).toList();
      });
    });
  }

  Future<void> _searchLocation() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isLoading = true);
    
    try {
      // Prioritize simpler search if "Vasai" or similar
      String searchQuery = query;
      // You might append ", India" or similar to improve accuracy if needed
      
      List<Location> locations = await locationFromAddress(searchQuery);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        final newCenter = LatLng(loc.latitude, loc.longitude);
        _mapController.move(newCenter, 13.0);
        setState(() => _currentCenter = newCenter);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location not found')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error finding location')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showVendorInfo(UserModel vendor) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(child: Text(vendor.name[0])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vendor.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(vendor.categories?.join(', ') ?? 'General', style: const TextStyle(color: Colors.grey)),
                    ],
                  )),
                  const Chip(label: Text('Verified'), backgroundColor: Colors.green, labelStyle: TextStyle(color: Colors.white)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.grey, size: 16),
                  const SizedBox(width: 4),
                  Expanded(child: Text(vendor.address ?? 'No Address')),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    context.push('/v/${vendor.uid}');
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  child: const Text('Visit Shop'),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.vendor',
              ),
              MarkerLayer(markers: _markers),
            ],
          ),
          
          // Search Bar
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search Location (e.g. Virar)',
                          border: InputBorder.none,
                          icon: Icon(Icons.search),
                        ),
                        onSubmitted: (_) => _searchLocation(),
                      ),
                    ),
                    if (_isLoading) 
                      const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    else
                      IconButton(onPressed: _searchLocation, icon: const Icon(Icons.arrow_forward)),
                  ],
                ),
              ),
            ),
          ),
          
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              heroTag: 'recenter',
              onPressed: () => _mapController.move(_currentCenter, 13.0),
              backgroundColor: Colors.white,
              child: const Icon(Icons.my_location, color: Colors.black),
            ),
          ),
          
          // Back Button (if pushed)
          Positioned(
            top: 40,
            left: 10,
            child: CircleAvatar(
               backgroundColor: Colors.white,
               child: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
            ),
          ),
        ],
      ),
    );
  }
}
