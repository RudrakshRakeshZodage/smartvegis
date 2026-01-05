import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // For debugPrint
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with Email & Password
  Future<UserModel?> signInWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      User? user = result.user;
      if (user != null) {
        return await getUserDetails(user.uid);
      }
      return null;
    } catch (e) {
      // OFFLINE DEMO MODE
      if (email.contains('smartvegis.com')) {
         print("Network Error during Demo Login. Switching to Offline Mode.");
         return UserModel(
           uid: email.contains('vendor') ? 'demo_vendor_123' : 'demo_user_123',
           email: email,
           name: email.contains('vendor') ? 'Demo Vendor' : 'Demo User',
           role: email.contains('vendor') ? 'vendor' : (email.contains('admin') ? 'admin' : 'user'),
         );
      }
      rethrow;
    }
  }

  // Register with Email & Password
  Future<UserModel?> registerWithEmail(String email, String password, String name, String role) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      User? user = result.user;
      
      if (user != null) {
        // Create User Model
        UserModel newUser = UserModel(
          uid: user.uid,
          email: email,
          name: name,
          role: role,
        );

        try {
          await _firestore.collection('users').doc(user.uid).set(newUser.toMap()).timeout(const Duration(seconds: 3));
        } catch (e) {
          print("Firestore sync failed (offline): $e");
        }
        
        return newUser;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Google Sign In
  Future<UserModel?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User canceled

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      User? user = result.user;

      if (user != null) {
        // Check if user exists
        try {
          DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get().timeout(const Duration(seconds: 5));
          if (!doc.exists) {
            // New Google User - Return 'pending' model so UI can ask for role
            return UserModel(
              uid: user.uid,
              email: user.email!,
              name: user.displayName ?? 'No Name',
              role: 'pending', // Special role to trigger UI prompt
            );
          } else {
            return UserModel.fromMap(doc.data() as Map<String, dynamic>);
          }
        } catch (e) {
             print("Firestore sync failed (offline/timeout): $e");
             // Fallback: Assume pending so they can select role.
             return UserModel(
               uid: user.uid,
               email: user.email!,
               name: user.displayName ?? 'Offline User',
               role: 'pending', 
             );
        }
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Complete Google Sign Up (Save Role)
  Future<void> completeGoogleSetup(String uid, String email, String name, String role) async {
    UserModel newUser = UserModel(
      uid: uid,
      email: email,
      name: name,
      role: role,
    );
     try {
       await _firestore.collection('users').doc(uid).set(newUser.toMap());
     } catch (e) {
       print("Firestore save failed: $e");
     }
  }

  // Get User Details from Firestore
  Future<UserModel?> getUserDetails(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get().timeout(const Duration(seconds: 3));
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print("Error fetching user details: $e");
      // Fallback for Demo Users if Firestore fails (e.g. API disabled)
      final currentUser = _auth.currentUser;
      if (currentUser != null && (currentUser.email?.contains('smartvegis.com') ?? false)) {
         String email = currentUser.email!;
         return UserModel(
           uid: uid,
           email: email,
           name: email.contains('vendor') ? 'Demo Vendor' : 'Demo User',
           role: email.contains('vendor') ? 'vendor' : (email.contains('admin') ? 'admin' : 'user'),
         );
      }
      return null;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
