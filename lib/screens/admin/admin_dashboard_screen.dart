import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../widgets/responsive_layout.dart';
import 'package:animations/animations.dart';
import 'analytics_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E2632),
          foregroundColor: Colors.white,
          elevation: 4,
          centerTitle: false,
        ),
        tabBarTheme: const TabBarThemeData(
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorSize: TabBarIndicatorSize.label,
        ),
      ),
      child: DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Admin Console', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1)),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'Go Back',
              onPressed: () => context.go('/user_home'),
            ),
            actions: [
              TextButton.icon(
                onPressed: () => context.go('/user_home'),
                icon: const Icon(Icons.visibility_outlined, color: Colors.blueAccent),
                label: const Text('View App', style: TextStyle(color: Colors.blueAccent)),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.auto_fix_high_rounded),
                tooltip: 'Sync Market Data',
                onPressed: () async {
                  await Provider.of<FirestoreService>(context, listen: false).seedDemoData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Market Synchronization Complete!'), backgroundColor: Colors.indigo));
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                tooltip: 'Logout',
                onPressed: () async {
                  await Provider.of<AuthService>(context, listen: false).signOut();
                  if (context.mounted) context.go('/login');
                },
              ),
              const SizedBox(width: 12),
            ],
            bottom: const TabBar(
              indicatorColor: Colors.blueAccent,
              indicatorWeight: 4,
              tabs: [
                Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.analytics_rounded), SizedBox(width: 8), Text('Analytics')])),
                Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.storefront_rounded), SizedBox(width: 8), Text('Markets')])),
                Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.people_alt_rounded), SizedBox(width: 8), Text('Users')])),
                Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.gavel_rounded), SizedBox(width: 8), Text('Support')])),
              ],
            ),
          ),
          body: const TabBarView(
            children: [
              AnalyticsScreen(),
              VendorManagementTab(),
              UserManagementTab(),
              ComplaintsTab(),
            ],
          ),
        ),
      ),
    );
  }
}

class VendorManagementTab extends StatelessWidget {
  const VendorManagementTab({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = Provider.of<FirestoreService>(context);

    return StreamBuilder<List<UserModel>>(
      stream: firestore.getUsers(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final vendors = snapshot.data!.where((u) => u.role == 'vendor').toList();

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: ResponsiveLayout.isMobile(context) ? 2 : 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: ResponsiveLayout.isMobile(context) ? 0.85 : 1.3,
          ),
          itemCount: vendors.length,
          itemBuilder: (context, index) {
            final v = vendors[index];
            return TweenAnimationBuilder(
              duration: Duration(milliseconds: 300 + (index * 50)),
              tween: Tween<double>(begin: 0, end: 1),
              builder: (context, double value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: 0.8 + (0.2 * value),
                    child: child,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                  border: Border.all(color: Colors.grey[100]!),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.green[50],
                      child: Text(v.name[0], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 20)),
                    ),
                    const SizedBox(height: 12),
                    Text(v.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(8)),
                      child: Text("${(v.trustScore * 100).toInt()}% Trust", style: const TextStyle(fontSize: 10, color: Colors.blue, fontWeight: FontWeight.bold)),
                    ),
                    const Spacer(),
                    DropdownButton<String>(
                      value: v.status,
                      isExpanded: true,
                      underline: const SizedBox(),
                      onChanged: (val) {
                         if (val != null) firestore.updateVendorStatus(v.uid, val);
                      },
                      items: ['pending', 'approved', 'blocked'].map((s) => 
                        DropdownMenuItem(value: s, child: Text(s.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))
                      ).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class UserManagementTab extends StatelessWidget {
  const UserManagementTab({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = Provider.of<FirestoreService>(context);

    return StreamBuilder<List<UserModel>>(
      stream: firestore.getUsers(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final users = snapshot.data!.where((u) => u.role == 'user').toList();

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: ResponsiveLayout.isMobile(context) ? 2 : 4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final u = users[index];
            return TweenAnimationBuilder(
              duration: Duration(milliseconds: 300 + (index * 50)),
              tween: Tween<double>(begin: 0, end: 1),
              builder: (context, double value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(backgroundColor: Colors.indigo[50], child: Icon(Icons.person_rounded, color: Colors.indigo[400])),
                    const SizedBox(height: 12),
                    Text(u.name, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 1),
                    Text(u.email, style: const TextStyle(fontSize: 10, color: Colors.grey), textAlign: TextAlign.center, maxLines: 1),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class ComplaintsTab extends StatelessWidget {
  const ComplaintsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = Provider.of<FirestoreService>(context);

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: firestore.getComplaints(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final complaints = snapshot.data!;

        if (complaints.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 64, color: Colors.indigo[100]),
                const SizedBox(height: 16),
                const Text('All clear! No pending issues.', style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: complaints.length,
          itemBuilder: (context, index) {
            final c = complaints[index];
            final status = c['status'] ?? 'pending';
            final color = status == 'pending' ? Colors.orange : Colors.green;
            
            return TweenAnimationBuilder(
              duration: Duration(milliseconds: 400 + (index * 100)),
              tween: Tween<double>(begin: 0, end: 1),
              builder: (context, double value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(-50 * (1 - value), 0),
                    child: child,
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: ListTile(
                  title: Text(c['subject'] ?? 'System Alert', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(c['message'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                        child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        c['timestamp'] != null 
                          ? DateFormat('dd MMM').format(DateTime.parse(c['timestamp'].toString())) 
                          : '',
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
