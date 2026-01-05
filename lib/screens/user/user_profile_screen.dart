import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../settings_screen.dart';
import '../../models/user_model.dart';
import 'product_detail_screen.dart';
import 'package:go_router/go_router.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;

    if (user == null) return const Center(child: Text('Not Logged In'));

    return Scaffold(
      body: StreamBuilder<UserModel>(
        stream: Provider.of<FirestoreService>(context).getUserStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          
          final userModel = snapshot.data;
          final favorites = userModel?.favorites ?? [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Header
              Center(
                child: Column(
                  children: [
                    const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
                    const SizedBox(height: 12),
                    Text(userModel?.name ?? 'User', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(userModel?.email ?? '', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Settings Tile
              Card(
                child: ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text('Settings'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    context.push('/settings');
                  },
                ),
              ),
              const SizedBox(height: 12),
              
              // Help & Support Tile
              Card(
                child: ListTile(
                  leading: const Icon(Icons.help_outline, color: Colors.blue),
                  title: const Text('Help & Support'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _showComplaintDialog(context, user!.uid, user.email!),
                ),
              ),
              const SizedBox(height: 24),


              const SizedBox(height: 24),

              // Favorites Section
              const Text('Favorites', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              
              if (favorites.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: Text('No favorites yet')),
                )
              else
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: Provider.of<FirestoreService>(context).getProducts(), // Optimized in real app to fetchByIds
                  builder: (context, prodSnap) {
                     if (!prodSnap.hasData) return const LinearProgressIndicator();
                     final allProducts = prodSnap.data!;
                     final favProducts = allProducts.where((p) => favorites.contains(p['id'])).toList();

                     if (favProducts.isEmpty) return const Text('Loading favorites...');

                     return Column(
                       children: favProducts.map((p) => Card(
                         child: ListTile(
                           leading: const Icon(Icons.favorite, color: Colors.pink),
                           title: Text(p['name']),
                           subtitle: Text('₹${p['price']}'),
                           onTap: () {
                              context.push('/p/${p['id']}');
                           },
                         ),
                       )).toList(),
                     );
                  }
                ),

              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                   await auth.signOut();
                   if (context.mounted) context.go('/login');
                },
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red[100], foregroundColor: Colors.red),
              ),
            ],
          );
        }
      ),
    );
  }
  
  void _showComplaintDialog(BuildContext context, String uid, String email) {
    final subjectController = TextEditingController();
    final messageController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Raise a Complaint'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: subjectController, decoration: const InputDecoration(labelText: 'Subject')),
            const SizedBox(height: 12),
            TextField(controller: messageController, decoration: const InputDecoration(labelText: 'Message'), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (subjectController.text.isNotEmpty && messageController.text.isNotEmpty) {
                 await Provider.of<FirestoreService>(context, listen: false).addComplaint({
                   'userId': uid,
                   'userEmail': email,
                   'subject': subjectController.text,
                   'message': messageController.text,
                   'status': 'pending',
                   'timestamp': DateTime.now().toString(), // Using string for simple sorting/display
                 });
                 if (context.mounted) {
                   Navigator.pop(context);
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Complaint Submitted!'), backgroundColor: Colors.green));
                 }
              }
            }, 
            child: const Text('Submit')
          ),
        ],
      ),
    );
  }
}
