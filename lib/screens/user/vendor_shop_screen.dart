import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/product_utils.dart';
import 'product_detail_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../widgets/responsive_layout.dart';

class VendorShopScreen extends StatefulWidget {
  final UserModel vendor;

  const VendorShopScreen({super.key, required this.vendor});

  @override
  State<VendorShopScreen> createState() => _VendorShopScreenState();
}

class _VendorShopScreenState extends State<VendorShopScreen> {
  final FirestoreService firestore = FirestoreService();
  String _sortBy = 'name';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: CustomScrollView(
            slivers: [
              // Elegant Shop Header
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(widget.vendor.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, shadows: [Shadow(color: Colors.black45, blurRadius: 10)])),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.green, Color(0xFF1B5E20)]),
                    ),
                    child: Center(child: Opacity(opacity: 0.2, child: Icon(Icons.storefront, size: 100, color: Colors.white))),
                  ),
                ),
                actions: [
                  IconButton(onPressed: () => Share.share("Buy fresh veggies from ${widget.vendor.name} on SmartVegis!"), icon: const Icon(Icons.share, color: Colors.white)),
                ],
              ),

              // Vendor Info Card
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.blue, size: 20),
                          const SizedBox(width: 8),
                          Text(widget.vendor.address ?? "Vasai", style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildQuickInfo(Icons.star, widget.vendor.rating.toStringAsFixed(1), Colors.amber),
                          const SizedBox(width: 8),
                          _buildQuickInfo(Icons.access_time, "7 AM - 9 PM", Colors.orange),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Inventory Header with Sort
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Today's Fresh Stock", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      DropdownButton<String>(
                        value: _sortBy,
                        underline: Container(),
                        icon: const Icon(Icons.sort, color: Colors.green),
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                        items: const [
                          DropdownMenuItem(value: 'name', child: Text("Sort by Name")),
                          DropdownMenuItem(value: 'price_low', child: Text("Price: Low to High")),
                          DropdownMenuItem(value: 'price_high', child: Text("Price: High to Low")),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _sortBy = val);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Product Stream
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: firestore.getVendorProducts(widget.vendor.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
                  }
                  
                  final displayProducts = snapshot.data ?? [];
                  
                  // Apply Sorting
                  if (_sortBy == 'price_low') {
                    displayProducts.sort((a, b) => (a['price'] as num).compareTo(b['price'] as num));
                  } else if (_sortBy == 'price_high') {
                    displayProducts.sort((a, b) => (b['price'] as num).compareTo(a['price'] as num));
                  } else {
                    displayProducts.sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
                  }

                  if (displayProducts.isEmpty) {
                    return const SliverFillRemaining(child: Center(child: Text("All items sold out! Check later.")));
                  }

                  final isDesktop = ResponsiveLayout.isDesktop(context);
                  final isTablet = ResponsiveLayout.isTablet(context);

                  if (isDesktop || isTablet) {
                    return SliverPadding(
                      padding: const EdgeInsets.all(24),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isDesktop ? 4 : 3, // More items per row like reference
                          crossAxisSpacing: 16, // Tighter spacing
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.65, // Vertical cards (Tall)
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildProductCard(context, displayProducts[index]),
                          childCount: displayProducts.length,
                        ),
                      ),
                    );
                  }

                  // Mobile Layout
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                         crossAxisCount: 2,
                         crossAxisSpacing: 10,
                         mainAxisSpacing: 10,
                         childAspectRatio: 0.58, // Increased height to prevent even small overflows
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildProductCard(context, displayProducts[index]),
                        childCount: displayProducts.length,
                      ),
                    ),
                  );
                },
              ),
              
              // Web Footer: Promote App
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B5E20), // Dark Green
                    borderRadius: BorderRadius.circular(20),
                    image: const DecorationImage(
                      image: NetworkImage('https://img.freepik.com/free-photo/vegetables-set-left-black-slate_1220-685.jpg'), // Subtle BG
                      fit: BoxFit.cover,
                      opacity: 0.2,
                    )
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.phone_android, color: Colors.white, size: 40),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Experience the full app!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            Text("Download SmartVegis for exclusive deals.", style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                           backgroundColor: Colors.white, 
                           foregroundColor: Colors.green[900],
                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)
                        ),
                        child: const Text("Get App", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 50)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Map<String, dynamic> p) {
    final name = p['name'] as String;
    final quantity = ProductUtils.getProductQuantity(name);
    final price = p['price'] as num;
    // Simulate a higher original price for the "discount" effect shown in reference images
    final originalPrice = (price * 1.25).round(); 
    final discount = 25; // 25% Off simulated

    return InkWell(
      onTap: () => context.push('/p/${p['id']}'),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
           boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Area with Badge
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Hero(
                        tag: 'product_${p['id']}',
                        child: CachedNetworkImage(
                          imageUrl: ProductUtils.getProductImage(name),
                          fit: BoxFit.contain,
                          placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          errorWidget: (context, url, error) => const Icon(Icons.eco, color: Colors.green, size: 40),
                        ),
                      ),
                    ),
                  ),
                  // Discount Badge
                  Positioned(
                    top: 0, 
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: const BoxDecoration(
                        color: Color(0xFF1B5E20), // Dark Green Badge
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(11), bottomRight: Radius.circular(11)),
                      ),
                      child: Text(
                        "$discount% Off", 
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Info Area
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(quantity, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                    const SizedBox(height: 6),
                    // Price Row
                    Row(
                       children: [
                         Text("₹$originalPrice", style: TextStyle(color: Colors.grey[400], fontSize: 11, decoration: TextDecoration.lineThrough)),
                         const SizedBox(width: 6),
                         Text("₹$price", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14)),
                       ],
                    ),
                    const SizedBox(height: 4),
                    
                    // Add Button (Full Width Green)
                    SizedBox(
                      width: double.infinity,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20), // SmartVegis Green
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        child: const Text("ADD", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickInfo(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}
