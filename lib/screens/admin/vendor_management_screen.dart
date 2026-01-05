import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';

class VendorManagementScreen extends StatelessWidget {
  const VendorManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Vendors')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Provider.of<FirestoreService>(context, listen: false).getUnapprovedVendors(),
        builder: (context, snapshot) {
           if (snapshot.connectionState == ConnectionState.waiting) {
             return const Center(child: CircularProgressIndicator());
           }
           
           final vendors = snapshot.data ?? [];
           
           if (vendors.isEmpty) {
             return const Center(child: Text('No unapproved vendors pending.'));
           }

           return ListView.builder(
             itemCount: vendors.length,
             itemBuilder: (context, index) {
               final v = vendors[index];
               return Card(
                 margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                 child: ListTile(
                   leading: const CircleAvatar(child: Icon(Icons.store)),
                   title: Text(v['shopName'] ?? 'Unknown Shop'),
                   subtitle: Text('Location: ${v['location'] ?? 'Unknown'}'),
                   trailing: ElevatedButton(
                     onPressed: () async {
                       await Provider.of<FirestoreService>(context, listen: false).approveVendor(v['id']);
                       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vendor Approved')));
                     },
                     child: const Text('Approve'),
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
