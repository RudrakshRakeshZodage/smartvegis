import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';

class ComplaintsManagementScreen extends StatelessWidget {
  const ComplaintsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complaints Management')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Provider.of<FirestoreService>(context, listen: false).getComplaints(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final complaints = snapshot.data ?? [];
          
          if (complaints.isEmpty) {
            return const Center(child: Text('No complaints found'));
          }

          return ListView.builder(
            itemCount: complaints.length,
            itemBuilder: (context, index) {
              final c = complaints[index];
              return Card(
                color: c['status'] == 'resolved' ? Colors.green[50] : Colors.red[50], 
                margin: const EdgeInsets.all(8),
                child: ExpansionTile(
                  title: Text(c['subject'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Status: ${c['status']}'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Message: ${c['message']}'),
                          const SizedBox(height: 8),
                          Text('Timestamp: ${c['timestamp']}'),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  Provider.of<FirestoreService>(context, listen: false)
                                      .updateComplaintStatus(c['id'], 'rejected');
                                },
                                child: const Text('Reject', style: TextStyle(color: Colors.red)),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Provider.of<FirestoreService>(context, listen: false)
                                      .updateComplaintStatus(c['id'], 'resolved');
                                },
                                child: const Text('Resolve'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
