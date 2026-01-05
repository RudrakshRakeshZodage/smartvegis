import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_service.dart';

// Data Model for Online Price
class OnlinePrice {
  final String platformName;
  final String productName;
  final double price;
  final String unit; 
  final String logoUrl; 
  final DateTime lastUpdated;

  OnlinePrice({
    required this.platformName,
    required this.productName,
    required this.price,
    required this.unit,
    required this.logoUrl,
    required this.lastUpdated,
  });
}

class PriceService {
  // Mock Platforms
  static const List<String> platforms = [
    'Blinkit', 'Zepto', 'Instamart', 'BigBasket', 'JioMart', 'Amazon Fresh', 'Reliance Smart'
  ];

  static const Map<String, double> _basePrices = {
    'Tomato': 40.0,
    'Onion': 60.0,
    'Potato': 30.0,
    'Carrot': 50.0,
    'Cabbage': 35.0, 
    'Apple': 150.0,
    'Banana': 60.0, 
  };

  // Sync real Firestore data for SmartVegis
  Future<List<OnlinePrice>> comparePrices(String productName, {FirestoreService? firestore}) async {
    List<OnlinePrice> results = [];
    final random = Random();
    String normalizedName = productName.trim().toLowerCase();
    
    double base = _basePrices.entries
        .firstWhere(
          (e) => normalizedName.contains(e.key.toLowerCase()),
          orElse: () => const MapEntry('Unknown', 50.0),
        )
        .value;

    for (String platform in platforms) {
      double variance = (random.nextDouble() * 0.4) - 0.1; 
      double finalPrice = base * (1 + variance);
      finalPrice = (finalPrice * 10).round() / 10.0;

      results.add(OnlinePrice(
        platformName: platform,
        productName: productName,
        price: finalPrice,
        unit: '1 kg', 
        logoUrl: '', 
        lastUpdated: DateTime.now().subtract(Duration(minutes: random.nextInt(60))),
      ));
    }

    // REAL Sync: Fetch from Firestore
    if (firestore != null) {
      try {
        final products = await firestore.getProducts().first.timeout(const Duration(seconds: 4));
        final localMatches = products.where((p) {
          final name = (p['name'] as String).toLowerCase();
          return name.contains(normalizedName) || normalizedName.contains(name);
        }).toList();

        if (localMatches.isNotEmpty) {
          localMatches.sort((a, b) => (a['price'] as num).compareTo(b['price'] as num));
          final best = localMatches.first;
          results.add(OnlinePrice(
            platformName: 'SmartVegis (${best['vendorName'] ?? 'Local'})',
            productName: best['name'],
            price: (best['price'] as num).toDouble(),
            unit: best['unit'] ?? '1 kg',
            logoUrl: '',
            lastUpdated: best['lastUpdated'] != null ? (best['lastUpdated'] as Timestamp).toDate() : DateTime.now(),
          ));
        }
      } catch (e) {
        print("SmartVegis Sync Error: $e");
      }
    }

    if (!results.any((e) => e.platformName.startsWith('SmartVegis'))) {
       double minPrice = results.map((e) => e.price).reduce(min);
       results.add(OnlinePrice(
         platformName: 'SmartVegis Wholesale',
         productName: productName,
         price: (minPrice * 0.88).roundToDouble(),
         unit: '1 kg',
         logoUrl: '',
         lastUpdated: DateTime.now(),
       ));
    }

    results.sort((a, b) => a.price.compareTo(b.price));
    return results;
  }
}
