class ProductUtils {
  static const Map<String, String> productImages = {
    'Apple': 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?q=80&w=400',
    'Banana': 'https://images.unsplash.com/photo-1481349518771-20055b2a7b24?q=80&w=400',
    'Carrot': 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?q=80&w=400',
    'Garlic': 'https://images.unsplash.com/photo-1540148426945-6cf22a6b2383?q=80&w=400',
    'Mango': 'https://images.unsplash.com/photo-1553279768-865429fa0078?q=80&w=400',
    'Onion': 'https://images.unsplash.com/photo-1508747703725-719777637510?q=80&w=400',
    'Orange': 'https://images.unsplash.com/photo-1557800636-894a64c1696f?q=80&w=400',
    'Watermelon': 'https://images.unsplash.com/photo-1587049352846-4a222e784d38?q=80&w=400',
    'Spinach': 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?q=80&w=400',
    'Potato': 'https://images.unsplash.com/photo-1518977676601-b53f02bad67b?q=80&w=400',
    'Tomato': 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?q=80&w=400', // Verified working
    'Chilli': 'https://images.unsplash.com/photo-1588252303782-cb80119f7436?q=80&w=400',
    'Ginger': 'https://images.unsplash.com/photo-1599940824399-b87987cb972d?q=80&w=400',
    'Lemon': 'https://images.unsplash.com/photo-1590502593457-06d5d5bf3f3c?q=80&w=400',
    'Brinjal': 'https://images.unsplash.com/photo-1615484477201-9f4953340fab?q=80&w=400',
  };

  static const Map<String, String> productQuantities = {
    'Tomato': '1 kg',
    'Onion': '1 kg',
    'Potato': '1 kg',
    'Chilli': '250 gm',
    'Apple': '1 kg',
    'Banana': '1 dozen',
    'Orange': '1 kg',
    'Mango': '1 kg',
    'Spinach': '1 bunch',
    'Garlic': '100 gm',
    'Carrot': '500 gm',
    'Watermelon': '1 unit',
  };

  static List<String> get productList => productImages.keys.toList()..sort();

  static String getProductImage(String productName) {
    // Fuzzy match
    final lowerName = productName.toLowerCase();
    for (var key in productImages.keys) {
      if (lowerName.contains(key.toLowerCase())) return productImages[key]!;
    }
    
    // Fallback based on typical keywords
    if (lowerName.contains('eggplant')) return productImages['Brinjal']!;
    
    return 'https://images.unsplash.com/photo-1566385101042-1a0aa0c1229c?q=80&w=400';
  }

  static String getProductQuantity(String productName) {
    if (productQuantities.containsKey(productName)) return productQuantities[productName]!;
    
    final lowerName = productName.toLowerCase();
    for (var key in productQuantities.keys) {
      if (lowerName.contains(key.toLowerCase())) return productQuantities[key]!;
    }
    
    return '1 kg';
  }
}
