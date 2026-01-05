import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../../services/location_service.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../common/location_picker_screen.dart';
import '../common/chat_room_screen.dart';
import 'package:shimmer/shimmer.dart';
import 'package:lottie/lottie.dart';
import 'product_detail_screen.dart';
import 'vendor_shop_screen.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/responsive_layout.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/language_provider.dart';
import '../../utils/product_utils.dart';
import 'package:animate_do/animate_do.dart';

class NearbyMarketsView extends StatefulWidget {
  const NearbyMarketsView({super.key});

  @override
  State<NearbyMarketsView> createState() => _NearbyMarketsViewState();
}

class _NearbyMarketsViewState extends State<NearbyMarketsView> {
  final LocationService _locationService = LocationService();
  Map<String, dynamic>? _userLocation;
  bool _isLoadingLocation = true;
  String _selectedCategory = 'All';
  double _searchRadius = 5.0; // Default 5km radius

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final loc = await _locationService.getCurrentLocation();
      if (mounted) {
        setState(() {
          _userLocation = loc;
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      if (mounted) {
         setState(() {
          _isLoadingLocation = false;
          // IMPORTANT: Set default Vasai location so filtering works!
          _userLocation = {'latitude': 19.3800, 'longitude': 72.8300}; 
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Location access required for best experience. Using default location.'),
          action: SnackBarAction(label: 'Allow', onPressed: _initLocation),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Access Language Provider
    final langProvider = Provider.of<LanguageProvider>(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // 1. App Bar / Header
              SliverAppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                pinned: true,
                title: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.black,
                      radius: 16,
                      child: Icon(Icons.person, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: _initLocation,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_userLocation != null ? "Current Location" : "Locating...", style: const TextStyle(color: Colors.black, fontSize: 12)),
                            Row(
                              children: [
                                Text(
                                  _userLocation != null ? "Vasai, India" : "Allow Location Access", 
                                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const Icon(Icons.arrow_drop_down, color: Colors.black),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.psychology, color: Colors.green),
                    onPressed: () => context.push('/fair_price'),
                  ),
                  // Language Selector Dropdown
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                     decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: langProvider.currentLocale.languageCode,
                        icon: const Icon(Icons.language, color: Colors.green, size: 20),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            langProvider.changeLanguage(newValue);
                          }
                        },
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text("En", style: TextStyle(fontSize: 12))),
                          DropdownMenuItem(value: 'hi', child: Text("हि", style: TextStyle(fontSize: 12))),
                          DropdownMenuItem(value: 'mr', child: Text("म", style: TextStyle(fontSize: 12))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // 2. Main Banner (Flash Sale)
              SliverToBoxAdapter(
                child: FadeInDown(
                  duration: const Duration(seconds: 1),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        image: const DecorationImage(
                          image: NetworkImage('https://img.freepik.com/free-vector/flat-supermarket-social-media-cover-template_23-2149354087.jpg'), 
                          fit: BoxFit.cover,
                        ),
                        boxShadow: [
                           BoxShadow(color: Colors.green.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8))
                        ]
                      ),
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                               borderRadius: BorderRadius.circular(20),
                               gradient: LinearGradient(colors: [Colors.black.withOpacity(0.6), Colors.transparent], begin: Alignment.bottomLeft, end: Alignment.centerRight),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                FadeInLeft(child: const Text("Fresh Harvest", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1))),
                                const SizedBox(height: 4),
                                FadeInLeft(delay: const Duration(milliseconds: 200), child: const Text("Upto 50% OFF", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 26, height: 1.0))),
                                FadeInLeft(delay: const Duration(milliseconds: 400), child: const Text("On Organic Vegetables", style: TextStyle(color: Colors.white70, fontSize: 14))),
                                const SizedBox(height: 12),
                                ZoomIn(
                                  delay: const Duration(milliseconds: 600),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                                    child: const Text("Shop Now", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Categories Grid (Interactive)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                sliver: SliverGrid(
                   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 0.75, // Taller to fit text
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  delegate: SliverChildListDelegate(
                    [
                      _buildCategoryItem("All", "https://images.unsplash.com/photo-1542838132-92c53300491e?q=80&w=200", _selectedCategory == "All", () => setState(() => _selectedCategory = "All")),
                      _buildCategoryItem("Vegetables", "https://images.unsplash.com/photo-1597362925123-77861d3fbac7?q=80&w=200", _selectedCategory == "Vegetables", () => setState(() => _selectedCategory = "Vegetables")),
                      _buildCategoryItem("Fruits", "https://images.unsplash.com/photo-1619566636858-adf3ef46400b?q=80&w=200", _selectedCategory == "Fruits", () => setState(() => _selectedCategory = "Fruits")),
                      _buildCategoryItem("Organic", "https://images.unsplash.com/photo-1542838132-92c53300491e?q=80&w=200", _selectedCategory == "Organic", () => setState(() => _selectedCategory = "Organic")), 
                    ],
                  ),
                ),
              ),

              // 4. "Check This Out" / Flash Deals Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       const Text("Flash Deals", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                       TextButton(onPressed: (){}, child: const Text("See All", style: TextStyle(color: Colors.green))),
                    ],
                  ),
                ),
              ),

              // 5. Simulated Product List (Horizontal)
              SliverToBoxAdapter(
                child: SizedBox(
                   height: 240,
                   child: ListView(
                     scrollDirection: Axis.horizontal,
                     padding: const EdgeInsets.symmetric(horizontal: 16),
                     children: [
                        _buildMockProductCard(context, "Apple", "1 kg", 120, 150, "20% Off", ProductUtils.getProductImage("Apple")),
                        _buildMockProductCard(context, "Banana", "1 doz", 50, 65, "23% Off", ProductUtils.getProductImage("Banana")),
                        _buildMockProductCard(context, "Carrot", "500g", 40, 50, "20% Off", ProductUtils.getProductImage("Carrot")),
                        _buildMockProductCard(context, "Garlic", "100g", 30, 45, "62% Off", ProductUtils.getProductImage("Garlic")),
                        _buildMockProductCard(context, "Mango", "1 kg", 180, 250, "28% Off", ProductUtils.getProductImage("Mango")),
                        _buildMockProductCard(context, "Onion", "1 kg", 30, 45, "62% Off", ProductUtils.getProductImage("Onion")),
                        _buildMockProductCard(context, "Orange", "1 kg", 60, 80, "25% Off", ProductUtils.getProductImage("Orange")),
                        _buildMockProductCard(context, "Watermelon", "1 pc", 40, 60, "33% Off", ProductUtils.getProductImage("Watermelon")),
                        _buildMockProductCard(context, "Spinach", "1 bch", 20, 30, "33% Off", ProductUtils.getProductImage("Spinach")),
                     ],
                   ),
                ),
              ),

              // 6. AI Price Trends (Premium Section)
              SliverToBoxAdapter(
                child: FadeInUp(
                  duration: const Duration(seconds: 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))
                        ],
                        border: Border.all(color: Colors.grey[100]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: Colors.green[50], shape: BoxShape.circle),
                                child: const Icon(Icons.auto_awesome, color: Colors.green, size: 20),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("AI Price Trends", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                  Text("Tomorrow's Market Forecast", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(8)),
                                child: Row(
                                  children: [
                                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                                    const SizedBox(width: 6),
                                    const Text("LIVE", style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Text("Market data predicts a 15% drop in Tomato prices tomorrow. Good time to wait!", style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.4)),
                          const SizedBox(height: 20),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Row(
                              children: [
                                _buildTrendChip("Tomato", "₹40", "₹34", false),
                                const SizedBox(width: 12),
                                _buildTrendChip("Onion", "₹35", "₹38", true),
                                const SizedBox(width: 12),
                                _buildTrendChip("Apple", "₹120", "₹112", false),
                                const SizedBox(width: 12),
                                _buildTrendChip("Mango", "₹180", "₹172", false),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 6.5 Sync Action Card
              SliverToBoxAdapter(
                child: FadeInRight(
                  delay: const Duration(milliseconds: 800),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: InkWell(
                      onTap: () async {
                        await Provider.of<FirestoreService>(context, listen: false).seedDemoData();
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Markets Synced Successfully!"), backgroundColor: Colors.green));
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF43A047)]),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.sync, color: Colors.white, size: 24),
                            SizedBox(width: 15),
                            Expanded(child: Text("Refresh Local Markets\nClick to sync latest vendor data", style: TextStyle(color: Colors.white, fontSize: 13, height: 1.2))),
                            Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50], 
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.green.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Find Nearby Vendors", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            Text("${_searchRadius.toStringAsFixed(1)} KM", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: Colors.green,
                            inactiveTrackColor: Colors.green.withOpacity(0.2),
                            thumbColor: Colors.green,
                            overlayColor: Colors.green.withOpacity(0.1),
                            trackHeight: 4,
                          ),
                          child: Slider(
                            value: _searchRadius,
                            min: 0.1, max: 20.0,
                            onChanged: (v) => setState(() => _searchRadius = v),
                          ),
                        ),
                        const Text("Showing sellers within your selective range.", style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
              ),

              // 7b. Explore Title
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text("Nearby Stores", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),

              // 8. Vendors Stream List
              StreamBuilder<List<UserModel>>(
                stream: Provider.of<FirestoreService>(context, listen: false).getVendors(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SliverToBoxAdapter(child: Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())));
                  }
                  
                  final vendors = snapshot.data ?? [];
                  var nearbyVendors = <Map<String, dynamic>>[];

                  for (var vendor in vendors) {
                      if (vendor.status == 'blocked') continue;
                      
                      // Filter by Category
                      if (_selectedCategory != 'All' && !vendor.categories.contains(_selectedCategory)) {
                         // Note: UserModel has List<String> categories
                         continue;
                      }

                      // Simple distance check
                      double distance = 999;
                      if (vendor.latitude != null && _userLocation != null) {
                         distance = _locationService.calculateDistance(_userLocation!['latitude'], _userLocation!['longitude'], vendor.latitude!, vendor.longitude!) / 1000.0;
                         if (distance < 0.05) distance = 0.01;
                      }
                      
                      if (distance <= _searchRadius) {
                        nearbyVendors.add({'vendor': vendor, 'distance': distance});
                      }
                  }
                  nearbyVendors.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));

                  if (nearbyVendors.isEmpty) {
                     return const SliverToBoxAdapter(child: Center(child: Padding(padding: EdgeInsets.all(32), child: Text("No vendors found nearby."))));
                  }

                   return SliverList(
                     delegate: SliverChildBuilderDelegate(
                       (context, index) {
                         final data = nearbyVendors[index];
                         return Padding(
                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                           child: _buildVendorCard(context, data['vendor'], data['distance']), 
                         );
                       },
                       childCount: nearbyVendors.length,
                     ),
                   );
                },
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // Map FAB
          Positioned(
            bottom: 100,
            right: 20,
            child: FloatingActionButton.extended(
              onPressed: () => context.push('/map'),
              label: const Text("View Map"),
              icon: const Icon(Icons.map),
              backgroundColor: const Color(0xFF1B5E20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String title, String imageUrl, bool isSelected, VoidCallback onTap) {
     final color = isSelected ? const Color(0xFF1B5E20) : Colors.black87;
     final bg = isSelected ? const Color(0xFFE8F5E9) : const Color(0xFFF9F9F9);

     return InkWell(
       onTap: onTap,
       borderRadius: BorderRadius.circular(16),
       child: Column(
         mainAxisSize: MainAxisSize.min,
         mainAxisAlignment: MainAxisAlignment.center,
         children: [
           Container(
             padding: const EdgeInsets.all(14),
             decoration: BoxDecoration(
               color: bg, 
               shape: BoxShape.circle,
               border: isSelected ? Border.all(color: const Color(0xFF1B5E20), width: 1.5) : Border.all(color: Colors.transparent),
               boxShadow: isSelected ? [BoxShadow(color: Colors.green.withOpacity(0.2), blurRadius: 8, offset: const Offset(0,4))] : [],
             ),
             child: Image.network(imageUrl, width: 40, height: 40, errorBuilder: (c,e,s)=>Icon(Icons.category, color: isSelected ? const Color(0xFF1B5E20) : Colors.grey)),
           ),
           const SizedBox(height: 8),
           Text(title, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.w600, color: color)),
         ],
       ),
     );
  }

  Widget _buildMockProductCard(BuildContext context, String name, String unit, int price, int originalPrice, String discount, String imageUrl) {
     return Container(
       width: 150,
       margin: const EdgeInsets.only(right: 12),
       decoration: BoxDecoration(
         // Gradient background like reference (Light Green to White)
         gradient: LinearGradient(
           begin: Alignment.topCenter,
           end: Alignment.bottomCenter,
           colors: [Colors.green[50]!, Colors.white], 
         ),
         borderRadius: BorderRadius.circular(12),
         boxShadow: [
           BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
         ],
       ),
       child: Column(
         crossAxisAlignment: CrossAxisAlignment.stretch,
         children: [
           // Image Section
           Expanded(
             child: Padding(
               padding: const EdgeInsets.all(12.0),
               child: CachedNetworkImage(
                 imageUrl: imageUrl,
                 fit: BoxFit.contain,
                 placeholder: (context, url) => Center(child: Icon(Icons.eco, size: 40, color: Colors.green[200])),
                 errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.grey),
               ),
             ),
           ),
           
           // Text Details
           Padding(
             padding: const EdgeInsets.symmetric(horizontal: 8.0),
             child: Column(
               children: [
                 Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, textAlign: TextAlign.center),
                 const SizedBox(height: 2),
                 Text("₹$price", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16), textAlign: TextAlign.center),
                 Text(unit, style: TextStyle(color: Colors.grey[600], fontSize: 12), textAlign: TextAlign.center),
                 const SizedBox(height: 8),
               ],
             ),
           ),

           // Button
           SizedBox(
             height: 36,
             child: ElevatedButton(
               onPressed: () {
                 ScaffoldMessenger.of(context).hideCurrentSnackBar();
                 ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                   content: Text("$name added!"),
                   backgroundColor: const Color(0xFF1B5E20),
                   duration: const Duration(seconds: 1),
                 ));
               },
               style: ElevatedButton.styleFrom(
                 backgroundColor: const Color(0xFF1B5E20), // Dark Green
                 foregroundColor: Colors.white,
                 shape: const RoundedRectangleBorder(
                   borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
                 ),
                 padding: EdgeInsets.zero,
                 elevation: 0,
               ),
               child: const Text("+ ADD", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
             ),
           ),
         ],
       ),
     );
  }

  Widget _buildTrendChip(String name, String from, String to, bool isUp) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey[100]!)),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: Colors.grey[50], 
            backgroundImage: NetworkImage(ProductUtils.getProductImage(name)),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text("$from → $to", style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const SizedBox(width: 8),
          Icon(isUp ? Icons.trending_up : Icons.trending_down, color: isUp ? Colors.red : Colors.green, size: 16),
        ],
      ),
    );
  }

  Widget _buildVendorCard(BuildContext context, UserModel v, double dist) {
    return Container(
      margin: ResponsiveLayout.isMobile(context) ? const EdgeInsets.only(bottom: 20) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), spreadRadius: 0, blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: InkWell(
        onTap: () => context.push('/v/${v.uid}'),
        borderRadius: BorderRadius.circular(24),
        hoverColor: Colors.green.withOpacity(0.05),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Vendor Avatar
                  Stack(
                    children: [
                      Container(
                        width: 60, height: 60,
                        decoration: BoxDecoration(color: Colors.green[50], shape: BoxShape.circle, border: Border.all(color: Colors.green.withOpacity(0.2))),
                        child: Center(child: Text(v.name.isNotEmpty ? v.name[0].toUpperCase() : 'V', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green))),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 16, height: 16,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                              Expanded(child: Text(v.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(12)),
                                child: Row(
                                  children: [
                                    const Icon(Icons.verified, size: 14, color: Colors.blue),
                                    const SizedBox(width: 4),
                                    Text("${(v.trustScore * 100).toInt()}%", style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(v.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            const SizedBox(width: 8),
                            const Icon(Icons.location_on, size: 14, color: Colors.redAccent),
                            const SizedBox(width: 4),
                            Expanded(child: Text(v.address ?? "Vasai", style: TextStyle(fontSize: 13, color: Colors.grey[600]), maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                        const SizedBox(height: 8),
                         // Market Status Badges
                        Row(
                          children: [
                             _buildStatusBadge("Open Now", Colors.green, Icons.access_time_filled),
                             const SizedBox(width: 8),
                             if (v.trustScore > 0.8) _buildStatusBadge("Top Rated", Colors.orange, Icons.emoji_events),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Product Preview (New)
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: Provider.of<FirestoreService>(context, listen: false).getVendorProducts(v.uid),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();
                
                final products = snapshot.data!.take(4).toList();
                
                return Container(
                  height: 90,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final p = products[index];
                      // Use a default image if none provided
                      final img = (p['imageUrl'] != null && p['imageUrl'].isNotEmpty) ? p['imageUrl'] : null;
                      
                      return InkWell(
                        onTap: () => context.push('/p/${p['id']}'),
                        child: Container(
                          width: 70,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey[50], 
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[200]!)
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CachedNetworkImage(
                                imageUrl: ProductUtils.getProductImage(p['name']), 
                                width: 30, height: 30, 
                                fit: BoxFit.cover, 
                                errorWidget: (c,u,e)=>Icon(Icons.eco, size: 24, color: Colors.green[300])
                              ),
                              const SizedBox(height: 4),
                              Text(p['name'], style: const TextStyle(fontSize: 10, overflow: TextOverflow.ellipsis), maxLines: 1),
                              Text("₹${p['price']}", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),

            // Action Bar
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey[100]),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                   Expanded(child: TextButton.icon(onPressed: () => context.push('/v/${v.uid}'), icon: const Icon(Icons.storefront, size: 18), label: const Text("Shop"))),
                   Container(width: 1, height: 20, color: Colors.grey[200]),
                   Expanded(
                     child: TextButton.icon(
                       onPressed: () async {
                          // Navigate to chat
                          final authService = Provider.of<AuthService>(context, listen: false);
                          final firestoreService = Provider.of<FirestoreService>(context, listen: false);
                          final currentUser = authService.currentUser;

                          if (currentUser != null) {
                             // Show loading feedback if needed, or just await
                             try {
                               // Ensure room exists so it shows in lists
                               final roomId = await firestoreService.getOrCreateChatRoom(
                                 currentUser.uid, 
                                 v.uid, 
                                 currentUser.displayName ?? 'User', 
                                 v.name
                               );
                               
                               if (context.mounted) {
                                 Navigator.push(
                                   context, 
                                   MaterialPageRoute(
                                     builder: (_) => ChatRoomScreen(
                                       chatRoomId: roomId,
                                       otherUserId: v.uid,
                                       otherUserName: v.name,
                                     )
                                   )
                                 );
                               }
                             } catch (e) {
                               ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error starting chat: $e")));
                             }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please login to chat")));
                          }
                       }, 
                       icon: const Icon(Icons.chat_bubble_outline, size: 18), 
                       label: const Text("Message")
                     )
                   ),
                    Container(width: 1, height: 20, color: Colors.grey[200]),
                    IconButton(
                      icon: const Icon(Icons.share, size: 18, color: Colors.grey),
                      onPressed: () {
                         Share.share("Check out ${v.name}'s shop on SmartVegis! https://smartvegis.com/v/${v.uid}");
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
