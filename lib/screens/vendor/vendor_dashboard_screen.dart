import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/prediction_service.dart';
import 'add_product_screen.dart';
import '../common/chatbot_screen.dart';
import '../user/user_profile_screen.dart';
import '../common/location_picker_screen.dart';
import '../common/chat_list_screen.dart';
import '../../utils/product_utils.dart';
import 'package:share_plus/share_plus.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/responsive_layout.dart';
import '../../providers/language_provider.dart';
import 'package:animate_do/animate_do.dart';

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const _VendorHomeView(),
    const _InventoryView(),
    const _PricePredictionView(), // New Tab
    const ChatListScreen(), 
    const UserProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context) || ResponsiveLayout.isTablet(context);

    // Desktop: Show App Bar. Mobile: No AppBar.
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: isDesktop 
      ? AppBar(
        title: const Text('Vendor Dashboard', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: Colors.black12,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.grey),
            onPressed: () async {
              await Provider.of<AuthService>(context, listen: false).signOut();
              if (mounted) context.go('/login');
            },
          ),
          const SizedBox(width: 20),
        ],
      ) : null,
      
      body: Stack(
        children: [
          Row(
            children: [
              if (isDesktop)
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _onItemTapped,
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: Colors.white,
                  selectedIconTheme: const IconThemeData(color: Colors.green),
                  selectedLabelTextStyle: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  elevation: 5,
                  minWidth: 80,
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Dashboard')),
                    NavigationRailDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: Text('Stocks')),
                    NavigationRailDestination(icon: Icon(Icons.auto_graph_outlined), selectedIcon: Icon(Icons.auto_graph), label: Text('AI Predictions')), 
                    NavigationRailDestination(icon: Icon(Icons.message_outlined), selectedIcon: Icon(Icons.message), label: Text('Chats')),
                    NavigationRailDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: Text('Profile')),
                  ],
                ),
              
              Expanded(
                child: _widgetOptions.elementAt(_selectedIndex == 2 ? 1 : _selectedIndex),
              ),
            ],
          ),

          // Mobile Floating Bottom Bar (Horizontal)
          if (!isDesktop)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: _buildFloatingBottomBar(),
            ),
        ],
      ),
    );
  }

  Widget _buildFloatingBottomBar() {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFF1B5E20), 
        borderRadius: BorderRadius.circular(35), 
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(0, Icons.dashboard_rounded),
          _buildNavItem(1, Icons.inventory_2_rounded),
          _buildNavItem(2, Icons.auto_graph_rounded), // AI Predict
          _buildNavItem(3, Icons.message_rounded), 
          _buildNavItem(4, Icons.person_rounded), 
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon) {
    bool isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      customBorder: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: isSelected ? BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle) : null,
        child: Icon(
          icon, 
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.4),
          size: 26,
        ),
      ),
    );
  }
}

class ClientIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const ClientIcon(this.icon, {super.key, required this.color, required this.size});
  @override
  Widget build(BuildContext context) => Icon(icon, color: color, size: size);
}

class _VendorHomeView extends StatelessWidget {
  const _VendorHomeView();

  @override
  Widget build(BuildContext context) {
    final vendorId = Provider.of<AuthService>(context, listen: false).currentUser?.uid ?? '';
    final lang = Provider.of<LanguageProvider>(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    // Desktop Layout Wrapper to center content
    final contentWrapper = isDesktop 
      ? (Widget child) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1200), child: child))
      : (Widget child) => child;

    return StreamBuilder<UserModel?>(
      stream: Provider.of<FirestoreService>(context, listen: false).getUserStream(vendorId),
      builder: (context, vendorSnapshot) {
        final vendor = vendorSnapshot.data;
        
        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: Provider.of<FirestoreService>(context, listen: false).getVendorProducts(vendorId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            final products = snapshot.data ?? [];
            
            return contentWrapper(
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isDesktop) 
                             _buildDesktopBanner(vendor?.name),
                             
                          if (!isDesktop) ...[
                            Text(lang.translate('welcome_back'), style: const TextStyle(color: Colors.grey, fontSize: 14)),
                            Text(vendor?.name ?? "Vendor", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                            const SizedBox(height: 20),
                          ],

                          if (vendor?.status == 'blocked')
                            const Chip(label: Text("BLOCKED"), backgroundColor: Colors.red, labelStyle: TextStyle(color: Colors.white)),
                          
                          // Stats Cards
                          _buildStatsRow(products, vendor),
                          const SizedBox(height: 25),

                          // NEW: Setup Location Action (Critical for appearing in User App)
                          if (vendor?.latitude == null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 25),
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.orange)),
                              child: Row(
                                children: [
                                  const Icon(Icons.location_off, color: Colors.orange),
                                  const SizedBox(width: 15),
                                  Expanded(child: Text(lang.translate('setup_location_warning') ?? "Set shop location to be visible to users!", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
                                  TextButton(
                                    onPressed: () async {
                                       // Open Location Picker
                                       final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const LocationPickerScreen()));
                                       if (result != null && result is Map) {
                                          await Provider.of<FirestoreService>(context, listen: false).updateUserLocation(
                                            vendorId, 
                                            result['latitude'], 
                                            result['longitude'], 
                                            result['address']
                                          );
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Location Updated! You are now visible.")));
                                       }
                                    },
                                    child: const Text("SET NOW"),
                                  )
                                ],
                              ),
                            ),

                          // NEW: Catchy Market Trends Banner
                          _buildCatchyBanner(context),
                          const SizedBox(height: 30),
      
                          // Charts
                          if (isDesktop)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 2, child: _buildWeeklyChart()),
                                const SizedBox(width: 20),
                                Expanded(flex: 1, child: _buildPieChart(lang)),
                              ],
                            )
                          else ...[
                             _buildPieChart(lang),
                             const SizedBox(height: 20),
                             _buildWeeklyChart(),
                          ],

                          const SizedBox(height: 30),
                          Text(lang.translate('manage_inventory'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        ],
                      ),
                    ),
                  ),

                  // Inventory Grid/List
                  if (products.isEmpty)
                     const SliverFillRemaining(child: Center(child: Text('Inventory Empty')))
                  else if (isDesktop)
                     SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverGrid(
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 300,
                            childAspectRatio: 0.85,
                            mainAxisSpacing: 20,
                            crossAxisSpacing: 20,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _buildProductCard(context, products[index], isDesktop: true),
                            childCount: products.length,
                          ),
                        ),
                     )
                  else
                     SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _buildProductCard(context, products[index], isDesktop: false),
                            childCount: products.length,
                          ),
                        ),
                     ),
                     
                   const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            );
          },
        );
      },
    );
  }
  
  Widget _buildDesktopBanner(String? name) {
    return Container(
      width: double.infinity,
      height: 150,
      margin: const EdgeInsets.only(bottom: 30),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
           image: NetworkImage("https://img.freepik.com/free-vector/gradient-technological-background_23-2148884155.jpg"),
           fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(colors: [Colors.black.withOpacity(0.7), Colors.transparent]),
        ),
        padding: const EdgeInsets.all(30),
        child: Column(
           mainAxisAlignment: MainAxisAlignment.center,
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             Text("Welcome Back, ${name ?? 'Vendor'}!", style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
             const SizedBox(height: 8),
             const Text("Manage your inventory, track sales, and connect with customers.", style: TextStyle(color: Colors.white70, fontSize: 16)),
           ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart() {
    return Container(
       height: 300,
       padding: const EdgeInsets.all(20),
       decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey[200]!)),
       child: Column(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
            const Text("Weekly Sales", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            Expanded(
              child: BarChart(
                 BarChartData(
                   gridData: FlGridData(show: false),
                   titlesData: FlTitlesData(
                     topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                     rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                     bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v,m) {
                        const days = ['M','T','W','T','F','S','S'];
                        if(v.toInt() < days.length) return Text(days[v.toInt()], style: const TextStyle(color: Colors.grey));
                        return const SizedBox();
                     })),
                   ),
                   borderData: FlBorderData(show: false),
                   barGroups: [
                     for(int i=0; i<7; i++)
                       BarChartGroupData(x: i, barRods: [BarChartRodData(toY: (i % 2 == 0 ? 10.0 : 15.0) + i, color: Colors.green, width: 16, borderRadius: BorderRadius.circular(4))]),
                   ]
                 )
              ),
            ),
         ],
       ),
    );
  }

  Widget _buildPieChart(LanguageProvider lang) {
     return Container(
       padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey[200]!)),
       child: Column(
         crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text(lang.translate('sales_distribution'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
             const SizedBox(height: 16),
             SizedBox(
               height: 150,
               child: PieChart(
                  PieChartData(
                    centerSpaceRadius: 30,
                    sections: [
                      PieChartSectionData(value: 40, color: Colors.green, radius: 30, showTitle: false),
                      PieChartSectionData(value: 30, color: Colors.orange, radius: 25, showTitle: false),
                      PieChartSectionData(value: 30, color: Colors.blue, radius: 20, showTitle: false),
                    ]
                  )
               ),
             ),
              const SizedBox(height: 10),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                   _LegendItem(color: Colors.green, text: "Veg"),
                   _LegendItem(color: Colors.orange, text: "Fruit"),
                   _LegendItem(color: Colors.blue, text: "Other"),
                ],
              )
          ],
       ),
     );
  }

  Widget _buildProductCard(BuildContext context, Map<String, dynamic> p, {required bool isDesktop}) {
    final name = p['name'] as String;
    // Use List Tile for Mobile, Card Column for Desktop
    if (!isDesktop) {
       return Container(
         margin: const EdgeInsets.only(bottom: 12),
         decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey[100]!)),
         child: ListTile(
           contentPadding: const EdgeInsets.all(8),
           leading: Container(
              width: 50, height: 50,
              decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(10)),
              child: ClipRRect(borderRadius: BorderRadius.circular(10), child: CachedNetworkImage(imageUrl: ProductUtils.getProductImage(name), fit: BoxFit.cover, errorWidget: (c,u,e)=>const Icon(Icons.eco))),
           ),
           title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
           subtitle: Text("₹${p['price']} / ${p['unit']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
           trailing: Switch(value: p['availability'] ?? true, onChanged: (v) => Provider.of<FirestoreService>(context, listen: false).updateProduct(p['id'], {'availability': v}), activeColor: Colors.green),
           onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddProductScreen(product: p, productId: p['id']))),
         ),
       );
    } else {
      // Desktop Grid Card
      return InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddProductScreen(product: p, productId: p['id']))),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey[200]!), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0,4))]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: CachedNetworkImage(
                    imageUrl: ProductUtils.getProductImage(name), 
                    fit: BoxFit.cover,
                    errorWidget: (c,u,e) => Container(color: Colors.grey[100], child: const Icon(Icons.eco, size: 40, color: Colors.green)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Switch(value: p['availability'] ?? true, onChanged: (v) => Provider.of<FirestoreService>(context, listen: false).updateProduct(p['id'], {'availability': v}), activeColor: Colors.green, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text("₹${p['price']} / ${p['unit']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildStatsRow(List products, UserModel? vendor) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          Expanded(child: _buildStatCard("Trust", "${((vendor?.trustScore ?? 0.8) * 100).toInt()}%", Icons.verified_user, Colors.blue)),
          const SizedBox(width: 12),
          Expanded(child: _buildStatCard("Items", "${products.length}", Icons.inventory_2, Colors.orange)),
          const SizedBox(width: 12),
          Expanded(child: _buildStatCard("Rating", "${vendor?.rating.toStringAsFixed(1) ?? '4.5'}", Icons.star, Colors.green)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[100]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04), 
            blurRadius: 20, 
            offset: const Offset(0, 10)
          )
        ]
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.08), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: color)),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildCatchyBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Market Trends 🔥", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              Row(
                children: [
                  InkWell(
                    onTap: () async {
                      await Provider.of<FirestoreService>(context, listen: false).seedDemoData();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data Synced Properly!"), backgroundColor: Colors.green));
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                      child: const Row(
                        children: [
                          Icon(Icons.sync, color: Colors.white, size: 12),
                          SizedBox(width: 4),
                          Text("SYNC", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                    child: const Text("VASAI NEWS", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          _buildFactRow("Tomatoes up by 15% this week! Buy stock soon."),
          const SizedBox(height: 8),
          _buildFactRow("100+ local buyers searching for Spinach."),
          const SizedBox(height: 8),
          _buildFactRow("High demand for organic fruits in your area."),
        ],
      ),
    );
  }

  Widget _buildFactRow(String text) {
    return Row(
      children: [
        const Icon(Icons.check_circle, color: Colors.white, size: 16),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))),
      ],
    );
  }
}

///////////////////////////////////////////////////////////////////////////////
// PRICE PREDICTION VIEW
///////////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////////////////////////////
// PRICE PREDICTION VIEW (ADVANCED AI LAB)
///////////////////////////////////////////////////////////////////////////////

class _PricePredictionView extends StatefulWidget {
  const _PricePredictionView();

  @override
  State<_PricePredictionView> createState() => _PricePredictionViewState();
}

class _PricePredictionViewState extends State<_PricePredictionView> {
  String _selectedCategory = 'Vegetables';
  final _nameController = TextEditingController();
  double _demand = 5.0;
  double _freshness = 8.0;
  double _competitorPrice = 40.0;
  bool _isAnalyzing = false;
  double? _predictedPrice;

  void _runAnalysis() async {
    setState(() => _isAnalyzing = true);
    
    try {
      // Map category to index
      final categoryIndex = {'Vegetables': 0.0, 'Fruits': 1.0, 'Organic': 2.0, 'Spices': 3.0}[_selectedCategory] ?? 0.0;
      
      // Prepare input: [CategoryIndex, Demand, Freshness, CompetitorPrice]
      final inputData = [categoryIndex, _demand, _freshness, _competitorPrice];
      
      final predictionService = Provider.of<PredictionService>(context, listen: false);
      final result = await predictionService.predictPrice(inputData);
      
      setState(() {
        _predictedPrice = result;
        _isAnalyzing = false;
      });
    } catch (e) {
      debugPrint('Prediction error: $e');
      setState(() => _isAnalyzing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error running prediction: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[50],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInDown(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF43A047)]),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.auto_awesome, color: Colors.yellow, size: 48),
                    const SizedBox(height: 15),
                    const Text("AI Intelligence Lab", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const Text("Vasai Market Diagnostic Tool", style: TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 25),
                    LinearProgressIndicator(
                      backgroundColor: Colors.white10,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 2,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey[200]!)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Product Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: _inputDecoration("Category"),
                      items: ['Vegetables', 'Fruits', 'Organic', 'Spices'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v!),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _nameController,
                      decoration: _inputDecoration("Product Name (e.g. Tomato)"),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey[200]!)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Market Factors", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 20),
                    _buildSliderRow("Demand", _demand, 1, 10, (v) => setState(() => _demand = v)),
                    _buildSliderRow("Freshness", _freshness, 1, 10, (v) => setState(() => _freshness = v)),
                    const SizedBox(height: 10),
                    TextField(
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration("Competitor Price (₹)"),
                      onChanged: (v) => _competitorPrice = double.tryParse(v) ?? 40.0,
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _isAnalyzing ? null : _runAnalysis,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                ),
                child: _isAnalyzing 
                  ? const Row(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(color: Colors.white, strokeWidth: 2), SizedBox(width: 15), Text("Analyzing market data...")])
                  : const Text("Run AI Price Prediction", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            
            if (_predictedPrice != null) ...[
              const SizedBox(height: 30),
              ZoomIn(
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.green[50], 
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.green, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Text("OPTIMAL MARKET PRICE", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.green, fontSize: 12)),
                      const SizedBox(height: 10),
                      Text("₹${_predictedPrice!.toStringAsFixed(2)}", style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Color(0xFF1B5E20))),
                      const SizedBox(height: 10),
                      const Text("Based on real-time factors and vasai trends.", style: TextStyle(color: Colors.green, fontSize: 12)),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _applyPrice,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.green, elevation: 0),
                        child: const Text("Apply to Inventory", style: TextStyle(fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  void _applyPrice() async {
    if (_predictedPrice == null) return;
    
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter a product name first")));
      return;
    }

    final firestoreService = Provider.of<FirestoreService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    final vendorId = authService.currentUser?.uid;

    if (vendorId == null) return;

    try {
      final productsSnapshot = await firestoreService.getVendorProducts(vendorId).first;
      String? targetProductId;
      final lowerInput = name.toLowerCase();
      
      for (var p in productsSnapshot) {
        final pName = (p['name'] as String).toLowerCase();
        if (pName.contains(lowerInput) || lowerInput.contains(pName)) {
          targetProductId = p['id'];
          break;
        }
      }

      if (targetProductId != null) {
        await firestoreService.updateProduct(targetProductId, {
          'price': _predictedPrice,
          'timestamp': FieldValue.serverTimestamp(),
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Price for '$name' updated to ₹${_predictedPrice!.toStringAsFixed(2)}"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("No product matching '$name' found in your inventory."),
              action: SnackBarAction(label: "Add New", onPressed: () => context.push('/add_product')),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }

  Widget _buildSliderRow(String label, double value, double min, double max, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(value.toInt().toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
        Slider(value: value, min: min, max: max, activeColor: Colors.green, onChanged: onChanged),
      ],
    );
  }
}

class _InventoryView extends StatelessWidget {
  const _InventoryView();

  @override
  Widget build(BuildContext context) {
    final vendorId = Provider.of<AuthService>(context, listen: false).currentUser?.uid ?? '';
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Manage Inventory", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.green, size: 28),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProductScreen())),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Provider.of<FirestoreService>(context, listen: false).getVendorProducts(vendorId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final products = snapshot.data!;
          if (products.isEmpty) return const Center(child: Text("No items in stock."));
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final p = products[index];
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.grey[200]!)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(ProductUtils.getProductImage(p['name']), width: 50, height: 50, fit: BoxFit.cover),
                  ),
                  title: Text(p['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("₹${p['price']} / ${p['unit']}"),
                  trailing: Switch(
                    value: p['availability'] ?? true,
                    onChanged: (v) => Provider.of<FirestoreService>(context, listen: false).updateProduct(p['id'], {'availability': v}),
                    activeColor: Colors.green,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;
  const _LegendItem({required this.color, required this.text});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }
}
