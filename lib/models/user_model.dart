class UserModel {
  final String uid;
  final String email;
  final String name;
  final String role; // 'user', 'vendor', 'admin'
  final List<String> favorites;
  final List<String> categories;
  final String? fcmToken;
  
  // Location Data
  final double? latitude;
  final double? longitude;
  final String? address;
  final double rating;
  final String? phone;
  final String? shopOpenTime;
  final String? shopCloseTime;
  final double trustScore;
  final String status; // 'pending', 'approved', 'blocked'

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.favorites = const [],
    this.categories = const [],
    this.fcmToken,
    this.latitude,
    this.longitude,
    this.address,
    this.phone,
    this.shopOpenTime,
    this.shopCloseTime,
    this.rating = 4.5,
    this.trustScore = 0.85,
    this.status = 'approved',
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role,
      'status': status,
      'favorites': favorites,
      'fcmToken': fcmToken,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'categories': categories,
      'phone': phone,
      'shopOpenTime': shopOpenTime,
      'shopCloseTime': shopCloseTime,
      'rating': rating,
      'trustScore': trustScore,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? 'Unknown',
      role: map['role'] ?? 'user',
      status: map['status'] ?? 'approved',
      favorites: List<String>.from(map['favorites'] ?? []),
      fcmToken: map['fcmToken'],
      latitude: map['latitude'] != null ? (map['latitude'] as num).toDouble() : null,
      longitude: map['longitude'] != null ? (map['longitude'] as num).toDouble() : null,
      address: map['address'],
      categories: List<String>.from(map['categories'] ?? []),
      phone: map['phone'],
      shopOpenTime: map['shopOpenTime'],
      shopCloseTime: map['shopCloseTime'],
      rating: (map['rating'] ?? 4.5).toDouble(),
      trustScore: (map['trustScore'] ?? 0.85).toDouble(),
    );
  }
}
