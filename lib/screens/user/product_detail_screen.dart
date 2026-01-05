import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../common/chat_room_screen.dart';
import '../../utils/product_utils.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/responsive_layout.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic>? product;
  final String? productId;
  final UserModel? vendor;

  const ProductDetailScreen({super.key, this.product, this.productId, this.vendor});

  @override
  Widget build(BuildContext context) {
    final firestore = Provider.of<FirestoreService>(context, listen: false);
    
    // Always try to use a stream if we have an ID, to ensure real-time updates (e.g. price changes)
    final pId = productId ?? (product != null ? product!['id'] as String? : null);

    if (pId != null) {
      return StreamBuilder<Map<String, dynamic>?>(
        stream: firestore.getProductStream(pId),
        initialData: product, // Use passed data as immediate placeholder
        builder: (context, prodSnap) {
          // If stream is waiting and we have initial data (product), use it.
          // Otherwise show loader.
          final effectiveData = prodSnap.data ?? product;
          
          if (effectiveData == null) {
             if (prodSnap.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
             return const Scaffold(body: Center(child: Text("Product not found")));
          }
          
          return _buildWithVendor(context, effectiveData);
        },
      );
    }

    return const Scaffold(body: Center(child: Text("Invalid product reference")));
  }

  Widget _buildWithVendor(BuildContext context, Map<String, dynamic> currentProduct) {
    if (vendor != null) {
      return _buildContent(context, currentProduct, vendor!);
    }

    final firestore = Provider.of<FirestoreService>(context, listen: false);
    final vendorId = currentProduct['vendorId'] as String;

    return StreamBuilder<UserModel>(
      stream: firestore.getUserStream(vendorId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: Text("Vendor details not found")));
        }
        return _buildContent(context, currentProduct, snapshot.data!);
      },
    );
  }

  Widget _buildContent(BuildContext context, Map<String, dynamic> currentProduct, UserModel currentVendor) {
    final name = currentProduct['name'] as String;
    final quantity = ProductUtils.getProductQuantity(name);
    final firestore = Provider.of<FirestoreService>(context, listen: false);
    final auth = Provider.of<AuthService>(context, listen: false);
    final isDesktop = ResponsiveLayout.isDesktop(context) || ResponsiveLayout.isTablet(context);

    if (isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () => _shareProduct(currentProduct, currentVendor),
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 1,
                    child: Hero(
                      tag: 'product_${currentProduct['id']}',
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(32),
                        ),
                        padding: const EdgeInsets.all(60),
                        child: CachedNetworkImage(
                          imageUrl: ProductUtils.getProductImage(name),
                          fit: BoxFit.contain,
                          placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) => const Icon(Icons.eco, size: 100, color: Colors.green),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 60),
                  Expanded(
                    flex: 1,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                           Text(name, style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold)),
                           const SizedBox(height: 12),
                           Text(quantity, style: TextStyle(fontSize: 20, color: Colors.grey[600])),
                           const SizedBox(height: 32),
                           Text("₹${currentProduct['price']}", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.green)),
                           const SizedBox(height: 48),
                           const Divider(),
                           const SizedBox(height: 32),
                           
                           // Market Status Indicators (Desktop)
                           Container(
                             padding: const EdgeInsets.all(16),
                             decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(16)),
                             child: Row(
                               mainAxisAlignment: MainAxisAlignment.spaceAround,
                               children: [
                                  _buildDesktopStatusItem(
                                    currentProduct['availability'] == true ? Icons.check_circle : Icons.cancel, 
                                    currentProduct['availability'] == true ? "In Stock" : "Out of Stock",
                                    currentProduct['availability'] == true ? Colors.green : Colors.red
                                  ),
                                  Container(width: 1, height: 40, color: Colors.grey[300]),
                                  _buildDesktopStatusItem(Icons.trending_up, "High Demand", Colors.orange),
                                  Container(width: 1, height: 40, color: Colors.grey[300]),
                                  _buildDesktopStatusItem(Icons.verified_user_outlined, "Verified Fresh", Colors.blue),
                               ],
                             ),
                           ),

                           const SizedBox(height: 32),
                           const Text("Vendor Information", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                           const SizedBox(height: 24),
                           _buildVendorCard(context, currentVendor),
                           const SizedBox(height: 48),
                           _buildChatButton(context, currentVendor, auth, firestore),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            actions: [
              IconButton(onPressed: () => _shareProduct(currentProduct, currentVendor), icon: const Icon(Icons.share_outlined)),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'product_${currentProduct['id']}',
                child: Container(
                  color: Colors.green[50],
                  padding: const EdgeInsets.all(40),
                  child: CachedNetworkImage(
                    imageUrl: ProductUtils.getProductImage(name),
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    errorWidget: (context, url, error) => const Icon(Icons.eco, size: 80, color: Colors.green),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(quantity, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                        ],
                      ),
                      Text("₹${currentProduct['price']}", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Market Status Tags (Mobile)
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                       _buildStatusChip(
                         currentProduct['availability'] == true ? "In Stock" : "Out of Stock", 
                         currentProduct['availability'] == true ? Colors.green : Colors.red,
                         currentProduct['availability'] == true ? Icons.check_circle_outline : Icons.cancel_outlined
                       ),
                       _buildStatusChip("Selling Fast", Colors.orange, Icons.local_fire_department_outlined),
                       _buildStatusChip("Fresh Arrival", Colors.blue, Icons.new_releases_outlined),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text("Vendor Information", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildVendorCard(context, currentVendor),
                  const SizedBox(height: 48),
                  _buildChatButton(context, currentVendor, auth, firestore),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _shareProduct(Map<String, dynamic> currentProduct, UserModel currentVendor) {
    final productName = currentProduct['name'];
    final price = currentProduct['price'];
    final vendorName = currentVendor.name;
    Share.share(
      "Check out this fresh $productName for only ₹$price on SmartVegis!\n\n"
      "🛒 Buy from: $vendorName\n"
      "🔗 View Product: https://smartvegis-project-50c12.web.app/p/${currentProduct['id']}\n\n"
      "Download SmartVegis to get fresh farm produce delivered! 🥦"
    );
  }

  Widget _buildVendorCard(BuildContext context, UserModel currentVendor) {
     return InkWell(
        onTap: () => context.push('/v/${currentVendor.uid}'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              CircleAvatar(backgroundColor: Colors.green[100], child: Text(currentVendor.name.isNotEmpty ? currentVendor.name[0] : 'V', style: const TextStyle(color: Colors.green))),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(currentVendor.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(currentVendor.address ?? "Vasai", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      );
  }

  Widget _buildChatButton(BuildContext context, UserModel currentVendor, AuthService auth, FirestoreService firestore) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: () async {
          final currentUser = auth.currentUser;
          if (currentUser == null) {
             context.go('/login');
             return;
          }
          
          final currentUserModel = await auth.getUserDetails(currentUser.uid);
          final currentUserName = currentUserModel?.name ?? 'User';
          
          final roomId = await firestore.getOrCreateChatRoom(
            currentUser.uid, 
            currentVendor.uid,
            currentUserName,
            currentVendor.name,
          );
          
          if (context.mounted) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => ChatRoomScreen(
              chatRoomId: roomId, 
              otherUserName: currentVendor.name,
              otherUserId: currentVendor.uid,
            )));
          }
        },
        icon: const Icon(Icons.chat_bubble_outline),
        label: const Text("Chat with Vendor", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 0,
        ),
      ),
    );
  }

  // Helper Widgets for Status
  Widget _buildStatusChip(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildDesktopStatusItem(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
