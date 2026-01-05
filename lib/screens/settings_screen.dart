import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.themeMode == ThemeMode.dark;
    final firebaseUser = Provider.of<AuthService>(context).currentUser;

    if (firebaseUser == null) return const Scaffold(body: Center(child: Text("Not Logged In")));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: StreamBuilder<UserModel>(
        stream: Provider.of<FirestoreService>(context).getUserStream(firebaseUser.uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final user = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            children: [
              _buildSectionHeader("Account"),
              _buildSettingTile(
                context,
                "Profile Details",
                user.name,
                Icons.person_outline,
                Colors.blue,
                () async {
                  String? newName = await _showEditDialog(context, "Update Name", user.name);
                  if (newName != null && newName.isNotEmpty && newName != user.name) {
                     await Provider.of<FirestoreService>(context, listen: false).updateUserProfile(user.uid, {'name': newName});
                  }
                },
              ),
              _buildSettingTile(context, "Email Address", user.email, Icons.email_outlined, Colors.orange, null),
              
              const SizedBox(height: 24),
              _buildSectionHeader("Preferences"),
              SwitchListTile(
                title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Enable battery saving theme'),
                secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: Colors.purple),
                value: isDark,
                onChanged: (val) => themeProvider.toggleTheme(val),
              ),
              Consumer<LanguageProvider>(
                builder: (context, langProvider, child) {
                  return ListTile(
                    title: Text(langProvider.translate('change_language'), style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      langProvider.currentLocale.languageCode == 'en' ? 'English' : 
                      langProvider.currentLocale.languageCode == 'hi' ? 'हिंदी (Hindi)' : 'मराठी (Marathi)'
                    ),
                    leading: const Icon(Icons.language, color: Colors.blueAccent),
                    trailing: DropdownButton<String>(
                      value: langProvider.currentLocale.languageCode,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'hi', child: Text('हिंदी')),
                        DropdownMenuItem(value: 'mr', child: Text('मराठी')),
                      ],
                      onChanged: (val) {
                         if (val != null) langProvider.changeLanguage(val);
                      },
                    ),
                  );
                }
              ),
              _buildSettingTile(context, "Notifications", "Alerts & Sounds", Icons.notifications_none, Colors.green, () {}),
              
              const SizedBox(height: 24),
              _buildSectionHeader("Security"),
              _buildSettingTile(context, "Change Password", "Update security key", Icons.lock_outline, Colors.red, () {}),
              _buildSettingTile(context, "Two-Factor Auth", "Disabled", Icons.security, Colors.teal, () {}),

              const SizedBox(height: 24),
              _buildSectionHeader("Support"),
              _buildSettingTile(context, "Help Center", "FAQs & Support", Icons.help_outline, Colors.amber, () {}),
              _buildSettingTile(context, "Terms of Service", "Legal info", Icons.description_outlined, Colors.indigo, () {}),

              if (user.role == 'admin') ...[
                const SizedBox(height: 24),
                _buildSectionHeader("Administrative"),
                _buildSettingTile(
                  context, 
                  "Admin Dashboard", 
                  "Manage markets, users, and reports", 
                  Icons.admin_panel_settings_rounded, 
                  Colors.indigo, 
                  () => context.go('/admin_home')
                ),
              ],
              
              const SizedBox(height: 24),
              _buildSectionHeader("Developer Zone"),
              _buildSettingTile(
                 context,
                 "Force Initialize Data",
                 "Inject 8 sample vendors & products",
                 Icons.cloud_upload_outlined,
                 Colors.deepPurple,
                 () async {
                    // Show confirmation
                    bool confirm = await showDialog(context: context, builder: (ctx) => AlertDialog(
                      title: const Text("Reset & Seed Data?"),
                      content: const Text("This will add sample vendors to your Firestore database. Do you want to proceed?"),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Continue")),
                      ]
                    )) ?? false;

                    if (confirm) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Seeding data... please wait.")));
                      await Provider.of<FirestoreService>(context, listen: false).seedDemoData();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Success! Demo data added."), backgroundColor: Colors.green));
                    }
                 }
              ),

              const SizedBox(height: 40),
              Center(
                child: Text("Version 1.0.0", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              ),
              const SizedBox(height: 20),
            ],
          );
        }
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(title.toUpperCase(), style: TextStyle(color: Colors.grey[400], fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
    );
  }

  Widget _buildSettingTile(BuildContext context, String title, String subtitle, IconData icon, Color iconColor, VoidCallback? onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: iconColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        trailing: onTap != null ? const Icon(Icons.chevron_right, size: 20) : null,
      ),
    );
  }

  Future<String?> _showEditDialog(BuildContext context, String title, String current) {
    final controller = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: TextField(controller: controller, decoration: const InputDecoration(border: OutlineInputBorder())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text("Save")),
        ],
      ),
    );
  }
}
