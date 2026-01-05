import 'package:flutter/material.dart';
import '../../services/price_service.dart';
import '../../services/firestore_service.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class PriceComparisonScreen extends StatefulWidget {
  final String? initialQuery;
  const PriceComparisonScreen({super.key, this.initialQuery});

  @override
  State<PriceComparisonScreen> createState() => _PriceComparisonScreenState();
}

class _PriceComparisonScreenState extends State<PriceComparisonScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PriceService _priceService = PriceService();
  
  List<OnlinePrice>? _results;
  bool _isLoading = false;
  String? _searchedTerm;
  String _selectedPriceFilter = 'All';

  Widget _buildFilterChip(String label) {
    bool isSelected = _selectedPriceFilter == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        setState(() {
          _selectedPriceFilter = label;
        });
      },
      backgroundColor: Colors.white,
      selectedColor: Colors.black,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.grey[300]!)),
      showCheckmark: false,
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;
      _search();
    }
  }

  void _search() async {
    if (_searchController.text.isEmpty) return;
    
    setState(() {
      _isLoading = true;
      _searchedTerm = _searchController.text;
      _results = null;
    });

    try {
      final firestore = Provider.of<FirestoreService>(context, listen: false);
      final results = await _priceService.comparePrices(_searchedTerm!, firestore: firestore);
      setState(() {
        _results = results;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to load prices')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Prices', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search Vegetable/Fruit (e.g. Onion)',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _search,
                  child: const Text('Go'),
                ),
              ],
            ),
          ),
          
          // Price Filter Section
          if (_results != null && _results!.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text("Filter By Price", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                   const SizedBox(height: 8),
                   SingleChildScrollView(
                     scrollDirection: Axis.horizontal,
                     child: Row(
                       children: [
                         _buildFilterChip("All"),
                         const SizedBox(width: 8),
                         _buildFilterChip("Less than ₹ 20"),
                         const SizedBox(width: 8),
                         _buildFilterChip("₹ 20-₹ 50"),
                         const SizedBox(width: 8),
                         _buildFilterChip("₹ 50-₹ 100"),
                         const SizedBox(width: 8),
                         _buildFilterChip("More than ₹ 100"),
                       ],
                     ),
                   ),
                ],
              ),
            ),
          
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator())),

          if (!_isLoading && _results != null)
             Expanded(
               child: Builder(
                 builder: (context) {
                   // Apply Filter Logic
                   List<OnlinePrice> filteredResults = List.from(_results!);
                   if (_selectedPriceFilter != "All") {
                      filteredResults = filteredResults.where((item) {
                        if (_selectedPriceFilter == "Less than ₹ 20") return item.price < 20;
                        if (_selectedPriceFilter == "₹ 20-₹ 50") return item.price >= 20 && item.price <= 50;
                        if (_selectedPriceFilter == "₹ 50-₹ 100") return item.price > 50 && item.price <= 100;
                        if (_selectedPriceFilter == "More than ₹ 100") return item.price > 100;
                        return true;
                      }).toList();
                   }
                   
                   if (filteredResults.isEmpty) {
                      return const Center(child: Text("No prices found in this range"));
                   }

                   return ListView.builder(
                     padding: const EdgeInsets.all(16),
                     itemCount: filteredResults.length,
                     itemBuilder: (context, index) {
                       final item = filteredResults[index];
                       final isBestPrice = _selectedPriceFilter == "All" ? index == 0 : false; // Only highlight best if showing all or re-sort? Let's just keep strict highlighting for "All" or globally cheapest.
                       // Re-evaluating "Best Price" logic: The original list is sorted. If we filter, the first item is the cheapest in that range.
                       final isCheapestInView = index == 0;

                       return Card(
                    color: isBestPrice ? const Color(0xFFF1F8E9) : Colors.white,
                    elevation: isBestPrice ? 6 : 2,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: isBestPrice 
                        ? const BorderSide(color: Color(0xFF4CAF50), width: 2) 
                        : BorderSide(color: Colors.grey[200]!),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          // Platform Icon
                          _buildPlatformIcon(item.platformName),
                          const SizedBox(width: 16),
                          
                          // Platform Name & Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.platformName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 4),
                                if (isBestPrice)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)),
                                    child: const Text('BEST PRICE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                  )
                                else
                                  Text('Updated ${DateFormat('h:mm a').format(item.lastUpdated)}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                              ],
                            ),
                          ),
                          
                          // Price
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₹${item.price.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: isBestPrice ? const Color(0xFF2E7D32) : Colors.black87,
                                ),
                              ),
                              Text(item.unit, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
            if (!_isLoading && _results == null && _searchController.text.isEmpty)
             const Expanded(
               child: Center(
                 child: Column(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     Icon(Icons.shopping_basket_outlined, size: 64, color: Colors.grey),
                     SizedBox(height: 16),
                     Text('Search to compare prices across platforms'),
                   ],
                 ),
               ),
             ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformIcon(String platformName) {
    Color bgColor;
    Color textColor;
    String letter;
    IconData? icon;

    switch (platformName.toLowerCase()) {
      case 'smartvegis':
        bgColor = Colors.green;
        textColor = Colors.white;
        letter = 'S';
        icon = Icons.shopping_basket;
        break;
      case 'blinkit':
        bgColor = const Color(0xFFFFEB3B); // Yellow
        textColor = Colors.black;
        letter = 'B';
        icon = Icons.flash_on;
        break;
      case 'zepto':
        bgColor = const Color(0xFF9C27B0); // Purple
        textColor = Colors.white;
        letter = 'Z';
        icon = Icons.rocket_launch;
        break;
      case 'bigbasket':
        bgColor = const Color(0xFFC62828); // Red
        textColor = Colors.white;
        letter = 'BB';
        break;
      case 'instamart':
        bgColor = const Color(0xFFFF9800); // Orange
        textColor = Colors.white;
        letter = 'I';
        break;
      default:
        bgColor = Colors.grey[200]!;
        textColor = Colors.black;
        letter = platformName.isNotEmpty ? platformName[0] : '?';
    }

    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Center(
        child: icon != null 
          ? Icon(icon, color: textColor, size: 28)
          : Text(letter, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
    );
  }
}
