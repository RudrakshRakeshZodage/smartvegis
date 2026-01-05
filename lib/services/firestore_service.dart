import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import '../models/user_model.dart';
import '../utils/product_utils.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- USER ---
  Future<void> updateUserRole(String uid, String role) async {
    await _db.collection('users').doc(uid).update({'role': role});
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  Future<void> toggleFavorite(String userId, String productId, bool isFavorite) async {
    if (isFavorite) {
       await _db.collection('users').doc(userId).update({
         'favorites': FieldValue.arrayUnion([productId])
       });
    } else {
       await _db.collection('users').doc(userId).update({
         'favorites': FieldValue.arrayRemove([productId])
       });
    }
  }

  Stream<UserModel> getUserStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>));
  }

  // Get All Users (Admin)
  Stream<List<UserModel>> getAllUsers() {
    return _db.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>)).toList();
    });
  }

  // --- PRODUCTS ---

  // Stream of all products (for User)
  Stream<List<Map<String, dynamic>>> getProducts() {
    return _db.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  // Stream of Vendor's products
  Stream<List<Map<String, dynamic>>> getVendorProducts(String vendorId) {
    return _db
        .collection('products')
        .where('vendorId', isEqualTo: vendorId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  Stream<Map<String, dynamic>?> getProductStream(String productId) {
    return _db.collection('products').doc(productId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return {'id': doc.id, ...doc.data()!};
    });
  }

  // Add Product (Vendor)
  Future<void> addProduct(Map<String, dynamic> productData) async {
    await _db.collection('products').add(productData);
  }

  // Update Product (Vendor)
  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    await _db.collection('products').doc(productId).update(data);
  }

  // Delete Product (Vendor)
  Future<void> deleteProduct(String productId) async {
    await _db.collection('products').doc(productId).delete();
  }

  // --- COMPLAINTS ---
  Future<void> addComplaint(Map<String, dynamic> complaintData) async {
    await _db.collection('complaints').add(complaintData);
  }

  Stream<List<Map<String, dynamic>>> getComplaints() {
    return _db.collection('complaints').orderBy('timestamp', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  Future<void> updateComplaintStatus(String complaintId, String status) async {
    await _db.collection('complaints').doc(complaintId).update({'status': status});
  }
  
  // --- VENDOR MANAGEMENT ---
  
  // Get All Vendors (for User Discovery)
  Stream<List<UserModel>> getVendors() {
    return _db.collection('users')
      .where('role', isEqualTo: 'vendor')
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
      });
  }

  // Update User Location (Vendor)
  Future<void> updateUserLocation(String uid, double lat, double lng, String address) async {
    await _db.collection('users').doc(uid).update({
      'latitude': lat,
      'longitude': lng,
      'address': address,
    });
  }

  // --- ADMIN ---
  Stream<List<Map<String, dynamic>>> getUnapprovedVendors() {
    return _db.collection('vendors').where('approved', isEqualTo: false).snapshots().map((snapshot) {
       return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  Future<void> approveVendor(String vendorId) async {
    await _db.collection('vendors').doc(vendorId).update({'approved': true});
  }
  
  // Get Vendor Profile (Additional Details like Trust Score)
  Stream<Map<String, dynamic>> getVendorProfile(String vendorId) {
    return _db.collection('vendors').doc(vendorId).snapshots().map((doc) {
      if (!doc.exists) return {};
      return {'id': doc.id, ...?doc.data()};
    });
  }

  // Create/Update Vendor Profile (called on registration or update)
  Future<void> updateVendorProfile(String vendorId, Map<String, dynamic> data) async {
    await _db.collection('vendors').doc(vendorId).set(data, SetOptions(merge: true));
  }
  // --- DEMO DATA SEEDING (Vasai Focus) ---
  Future<void> seedDemoData() async {
    // Central Vasai Point: 19.3800, 72.8300
    final vendors = [
      {
        'uid': 'vasai_v1',
        'name': 'Shree Ganesh Sabzi Bhandar',
        'email': 'ramesh@ganesh.com',
        'role': 'vendor',
        'address': 'Vasai Station Rd (0.1 km)',
        'latitude': 19.3805, 
        'longitude': 72.8305,
        'rating': 4.5,
        'trustScore': 0.90,
        'phone': '9876543210',
        'shopOpenTime': '7 AM', 'shopCloseTime': '10 PM',
        'status': 'approved', 'categories': ['Vegetables'],
      },
      {
        'uid': 'vasai_v2',
        'name': 'Maa Annapurna Bhaji Market',
        'email': 'suresh@annapurna.com',
        'role': 'vendor',
        'address': 'Manickpur (0.2 km)',
        'latitude': 19.3810,
        'longitude': 72.8295,
        'rating': 4.3,
        'trustScore': 0.88,
        'phone': '8765432109',
        'shopOpenTime': '6 AM', 'shopCloseTime': '9 PM',
        'status': 'approved', 'categories': ['Vegetables', 'Fruits'],
      },
      {
        'uid': 'vasai_v3',
        'name': 'Krushi Seva Kendra',
        'email': 'mahesh@krushi.com',
        'role': 'vendor',
        'address': 'Anand Nagar (0.3 km)',
        'latitude': 19.3790,
        'longitude': 72.8310,
        'rating': 4.2,
        'trustScore': 0.85,
        'phone': '7654321098',
        'shopOpenTime': '8 AM', 'shopCloseTime': '8 PM',
        'status': 'approved', 'categories': ['Organic', 'Vegetables'],
      },
      {
        'uid': 'vasai_v4',
        'name': 'Apna Bazaar Sabzi Kendra',
        'email': 'vinod@apnabazaar.com',
        'role': 'vendor',
        'address': 'Stella (0.4 km)',
        'latitude': 19.3820,
        'longitude': 72.8320,
        'rating': 4.1,
        'trustScore': 0.82,
        'phone': '6543210987',
        'shopOpenTime': '7 AM', 'shopCloseTime': '9 PM',
        'status': 'approved', 'categories': ['Fruits'],
      },
      {
        'uid': 'vasai_v5',
        'name': 'Green Farm Fresh',
        'email': 'green@farm.com',
        'role': 'vendor',
        'address': 'Vishal Nagar (0.5 km)',
        'latitude': 19.3780,
        'longitude': 72.8280,
        'rating': 4.7,
        'trustScore': 0.95,
        'phone': '9988776655',
        'shopOpenTime': '6 AM', 'shopCloseTime': '11 PM',
        'status': 'approved', 'categories': ['Organic', 'Vegetables'],
      },
      {
        'uid': 'vasai_v6',
        'name': 'Vasai Wholesale Mart',
        'email': 'bigmart@vasia.com',
        'role': 'vendor',
        'address': 'Ambadi Rd (0.7 km)',
        'latitude': 19.3840,
        'longitude': 72.8330,
        'rating': 4.0,
        'trustScore': 0.75,
        'phone': '7020304050',
        'shopOpenTime': '5 AM', 'shopCloseTime': '12 PM',
        'status': 'approved', 'categories': ['Vegetables', 'Fruits'],
      },
      {
        'uid': 'vasai_v7',
        'name': 'City Market Centre',
        'email': 'city@market.com',
        'role': 'vendor',
        'address': 'Bhabola (0.9 km)',
        'latitude': 19.3750,
        'longitude': 72.8250,
        'rating': 4.4,
        'trustScore': 0.89,
        'phone': '9123456780',
        'shopOpenTime': '8 AM', 'shopCloseTime': '10 PM',
        'status': 'approved', 'categories': ['Fruits', 'Vegetables'],
      },
       {
        'uid': 'vasai_v8',
        'name': 'Highway Organic Hub',
        'email': 'highway@organic.com',
        'role': 'vendor',
        'address': 'Evershine (1.0 km)',
        'latitude': 19.3850,
        'longitude': 72.8350,
        'rating': 4.8,
        'trustScore': 0.98,
        'phone': '8090102030',
        'shopOpenTime': '9 AM', 'shopCloseTime': '6 PM',
        'status': 'approved', 'categories': ['Organic'],
      },
    ];

    for (var v in vendors) {
      await _db.collection('users').doc(v['uid'] as String).set(v);
      
      // Add standard products for each vendor
      final products = [
        {'name': 'Tomato', 'price': 28.0},
        {'name': 'Onion', 'price': 32.0},
        {'name': 'Potato', 'price': 25.0},
        {'name': 'Chilli', 'price': 18.0},
        {'name': 'Coriander', 'price': 10.0},
        {'name': 'Apple', 'price': 120.0},
        {'name': 'Banana', 'price': 45.0},
        {'name': 'Orange', 'price': 60.0},
        {'name': 'Grapes', 'price': 55.0},
        {'name': 'Mango', 'price': 300.0},
        {'name': 'Spinach', 'price': 15.0},
        {'name': 'Cabbage', 'price': 20.0},
        {'name': 'Cauliflower', 'price': 25.0},
        {'name': 'Carrot', 'price': 40.0},
        {'name': 'Cucumber', 'price': 30.0},
        {'name': 'Ginger', 'price': 80.0},
        {'name': 'Garlic', 'price': 100.0},
        {'name': 'Lemon', 'price': 50.0},
        {'name': 'Brinjal', 'price': 35.0},
        {'name': 'Ladyfinger', 'price': 40.0},
        {'name': 'Watermelon', 'price': 40.0},
        {'name': 'Paneer', 'price': 220.0},
        {'name': 'Milk', 'price': 60.0},
      ];

      final rng = Random();
      for (var p in products) {
        final productId = '${v['uid']}_${p['name']}';
        final name = p['name'] as String;
        final basePrice = p['price'] as double;
        // Randomize price slightly (-5 to +10)
        final variance = rng.nextInt(15) - 5; 
        final finalPrice = (basePrice + variance) > 0 ? (basePrice + variance) : basePrice;

        await _db.collection('products').doc(productId).set({
          ...p,
          'id': productId,
          'price': finalPrice, // Overwrite with randomized price
          'vendorId': v['uid'],
          'vendorName': v['name'],
          'vendorRating': v['rating'],
          'availability': rng.nextDouble() > 0.1, // 10% chance of being out of stock
          'unit': ProductUtils.getProductQuantity(name),
          'imageUrl': ProductUtils.getProductImage(name),
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
    }
  }

  // Admin Features
  Stream<List<UserModel>> getUsers() {
    return _db.collection('users').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList());
  }

  Future<void> updateVendorStatus(String uid, String status) async {
    await _db.collection('users').doc(uid).update({'status': status});
  }


  // --- REAL-TIME CHAT ---

  // Get or Create a chat room between two users
  Future<String> getOrCreateChatRoom(String user1, String user2, String user1Name, String user2Name) async {
    // Unique ID based on sorted UIDs
    List<String> ids = [user1, user2];
    ids.sort();
    String roomId = ids.join('_');

    final roomRef = _db.collection('chat_rooms').doc(roomId);
    final doc = await roomRef.get();

    if (!doc.exists) {
      await roomRef.set({
        'roomId': roomId,
        'participants': ids,
        'participantNames': {
          user1: user1Name,
          user2: user2Name,
        },
        'lastMessage': '',
        'lastTimestamp': FieldValue.serverTimestamp(),
      });
    }
    return roomId;
  }

  // Stream of chat rooms for a user
  Stream<List<Map<String, dynamic>>> getChatRooms(String userId) {
    return _db
        .collection('chat_rooms')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  // Stream of messages in a room
  Stream<List<Map<String, dynamic>>> getMessages(String chatRoomId) {
    return _db
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  // Send a message
  Future<void> sendMessage(String chatRoomId, String senderId, String text) async {
    final messageData = {
      'senderId': senderId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    };

    await _db.collection('chat_rooms').doc(chatRoomId).collection('messages').add(messageData);

    // Update last message in room doc
    await _db.collection('chat_rooms').doc(chatRoomId).update({
      'lastMessage': text,
      'lastTimestamp': FieldValue.serverTimestamp(),
    });
  }
}
