import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../utils/theme.dart';
import 'package:lottie/lottie.dart';
import '../../providers/language_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:ui';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController(); // For Registration
  
  bool _isLoading = false;
  bool _isLogin = true; 
  String _selectedRole = 'user';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthService>(context, listen: false);
      UserModel? user;
      if (_isLogin) {
        user = await auth.signInWithEmail(_emailController.text, _passwordController.text);
      } else {
        user = await auth.registerWithEmail(_emailController.text, _passwordController.text, _nameController.text, _selectedRole);
      }
      
      if (mounted && user != null) {
         _navigateBasedOnRole(user.role);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthService>(context, listen: false);
      UserModel? user = await auth.signInWithGoogle();
      
      if (mounted && user != null) {
        if (user.role == 'pending') {
           // Ask for Role
           String? selectedRole = await showDialog<String>(
             context: context,
             barrierDismissible: false,
             builder: (context) => AlertDialog(
               title: const Text('Select Your Role'),
               content: const Text('Do you want to buy vegetables or sell them?'),
               actions: [
                 TextButton(
                   onPressed: () => Navigator.pop(context, 'user'),
                   child: const Text('I am a Buyer (User)'),
                 ),
                 ElevatedButton(
                   onPressed: () => Navigator.pop(context, 'vendor'),
                   style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
                   child: const Text('I am a Seller (Vendor)', style: TextStyle(color: Colors.white)),
                 ),
               ],
             ),
           );

            if (selectedRole != null) {
              await auth.completeGoogleSetup(user.uid, user.email, user.name, selectedRole);
              if (mounted) _navigateBasedOnRole(selectedRole);
            } else {
              // User closed dialog, sign out
              await auth.signOut();
            }
        } else {
           _navigateBasedOnRole(user.role);
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Google Sign In Failed: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateBasedOnRole(String role) {
    if (!mounted) return;
    switch (role) {
      case 'admin':
        context.go('/admin_home');
        break;
      case 'vendor':
        context.go('/vendor_home');
        break;
      case 'user':
      default:
        context.go('/user_home');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 900;

    return Scaffold(
      body: Stack(
        children: [
          // Background Image (Full screen for mobile, Left side for desktop)
          Positioned.fill(
            child: isDesktop 
              ? Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: Container(
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/images/login_cover.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                            ),
                          ),
                          padding: const EdgeInsets.all(60),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                               FadeInUp(
                                 duration: const Duration(milliseconds: 800),
                                 child: const Text("SmartVegis", style: TextStyle(color: Colors.white, fontSize: 50, fontWeight: FontWeight.bold, letterSpacing: 1.5))
                               ),
                               const SizedBox(height: 15),
                               FadeInUp(
                                 delay: const Duration(milliseconds: 200),
                                 duration: const Duration(milliseconds: 800),
                                 child: const Text(
                                   "Connecting farmers, vendors, and fresh produce lovers.",
                                   style: TextStyle(color: Colors.white70, fontSize: 22, height: 1.5),
                                 ),
                               )
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(flex: 4, child: Container(color: Colors.white)),
                  ],
                )
              : Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                       image: AssetImage('assets/images/login_cover.png'),
                       fit: BoxFit.cover,
                    ),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(color: Colors.black.withOpacity(0.5)),
                  ),
                ),
          ),

          // Content Layer
          Center(
            child: isDesktop
              ? Row(
                  children: [
                    const Spacer(flex: 6),
                    Expanded(
                      flex: 4,
                      child: Center(
                         child: FadeInRight(
                           duration: const Duration(milliseconds: 800),
                           child: ConstrainedBox(
                             constraints: const BoxConstraints(maxWidth: 480),
                             child: _buildLoginForm(isDesktop: true),
                           ),
                         ),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: FadeInUp(
                      duration: const Duration(milliseconds: 800),
                      child: _buildGlassCard(
                        child: _buildLoginForm(isDesktop: false),
                      ),
                    ),
                  ),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, spreadRadius: 5),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.5), width: 1.5),
      ),
      child: child,
    );
  }

  Widget _buildLoginForm({required bool isDesktop}) {
    final lang = Provider.of<LanguageProvider>(context);
    final primaryColor = AppTheme.primaryGreen;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isDesktop) const SizedBox(height: 40),
          
          Hero(
            tag: 'app_logo',
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                   color: primaryColor.withOpacity(0.1),
                   shape: BoxShape.circle,
                ),
                child: Icon(Icons.eco, size: 50, color: primaryColor),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          Text(
            _isLogin ? lang.translate('welcome_back') : lang.translate('register'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.grey[900]),
          ),
          const SizedBox(height: 8),
          Text(
            _isLogin ? "Please sign in to continue" : "Create an account to get started",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 40),

          Form(
            key: _formKey,
            child: Column(
              children: [
                if (!_isLogin) ...[
                  _buildAnimatedField(
                    controller: _nameController, 
                    label: lang.translate('full_name'), 
                    icon: Icons.person_outline,
                    delay: 100
                  ),
                  const SizedBox(height: 20),
                  FadeInUp(
                    delay: const Duration(milliseconds: 150),
                    child: DropdownButtonFormField<String>(
                      value: _selectedRole,
                      decoration: _inputDecoration(lang.translate('select_role'), Icons.work_outline),
                      items: [
                        DropdownMenuItem(value: 'user', child: Text(lang.translate('buyer'))),
                        DropdownMenuItem(value: 'vendor', child: Text(lang.translate('seller'))),
                      ], 
                      onChanged: (v) => setState(() => _selectedRole = v!),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                _buildAnimatedField(
                   controller: _emailController, 
                   label: lang.translate('email'), 
                   icon: Icons.email_outlined,
                   delay: 200
                ),
                const SizedBox(height: 20),
                
                _buildAnimatedField(
                   controller: _passwordController, 
                   label: lang.translate('password'), 
                   icon: Icons.lock_outline, 
                   isPassword: true,
                   delay: 300
                ),
                
                const SizedBox(height: 30),

                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 8,
                            shadowColor: primaryColor.withOpacity(0.4),
                          ),
                          child: Text(
                            _isLogin ? lang.translate('login') : lang.translate('register'), 
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text("OR", style: TextStyle(color: Colors.grey[400]))),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 20),

                        OutlinedButton.icon(
                          onPressed: _googleSignIn,
                          icon: Image.network('https://upload.wikimedia.org/wikipedia/commons/5/53/Google_%22G%22_Logo.svg', height: 24, errorBuilder: (c,e,s) => const Icon(Icons.g_mobiledata)),
                          label: Text(lang.translate('continue_google'), style: const TextStyle(fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: Colors.grey[300]!),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        TextButton(
                          onPressed: () => setState(() => _isLogin = !_isLogin),
                          child: RichText(
                            text: TextSpan(
                              text: _isLogin ? "Don't have an account? " : "Already have an account? ",
                              style: TextStyle(color: Colors.grey[600]),
                              children: [
                                TextSpan(
                                  text: _isLogin ? "Sign Up" : "Login",
                                  style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          
          if (isDesktop) const SizedBox(height: 40),
          
          // Demo Section
          Center(
             child: Wrap(
               spacing: 12,
               alignment: WrapAlignment.center,
               children: [
                  _buildDemoChip('User', Colors.blue, 'user@smartvegis.com'),
                  _buildDemoChip('Vendor', Colors.orange, 'vendor@smartvegis.com'),
                  _buildDemoChip('Admin', Colors.red, 'admin@smartvegis.com'),
               ],
             ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedField({required TextEditingController controller, required String label, required IconData icon, bool isPassword = false, required int delay}) {
    return FadeInUp(
      delay: Duration(milliseconds: delay),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        decoration: _inputDecoration(label, icon),
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.grey[500]),
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey[200]!)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: AppTheme.primaryGreen, width: 2)),
    );
  }

  Widget _buildDemoChip(String label, Color color, String email) {
    return InkWell(
      onTap: () {
        setState(() {
          _isLogin = true;
          _emailController.text = email;
          _passwordController.text = '123456';
        });
        _submit();
      },
      child: Chip(
        avatar: CircleAvatar(backgroundColor: color, radius: 4),
        label: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        backgroundColor: color.withOpacity(0.1),
        side: BorderSide.none,
      ),
    );
  }
}
