import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../utils/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
       duration: const Duration(seconds: 3), // Animation matches auth check roughly
       vsync: this,
    )..forward();
    
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _checkAuth();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkAuth() async {
    // Wait for animation
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    // Explicit check for safety
    final auth = Provider.of<AuthService>(context, listen: false);
    if (auth.currentUser == null) {
       context.go('/login');
    } else {
       context.go('/user_home'); // Router will redirect to correct dashboard if needed
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryGreen,
              Colors.lightGreenAccent,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Logo Scale
              ZoomIn(
                duration: const Duration(seconds: 1),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  height: 140,
                  width: 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 25, spreadRadius: 5)
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/icon/icon.jpeg',
                      fit: BoxFit.cover,
                      errorBuilder: (c, o, s) => const Icon(Icons.eco, size: 80, color: AppTheme.primaryGreen),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              
              // App Name Fade
              FadeTransition(
                opacity: _animation,
                child: const Text(
                  'SMARTVEGIS',
                  style: TextStyle(
                    fontSize: 32, 
                    fontWeight: FontWeight.bold, 
                    color: Colors.white,
                    letterSpacing: 2,
                    shadows: [Shadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 2))]
                  ),
                ),
              ),
              const SizedBox(height: 50),

              // 0 to 100% Loading Text
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Column(
                    children: [
                      SizedBox(
                        width: 200,
                        child: LinearProgressIndicator(
                          value: _controller.value,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${(_controller.value * 100).toInt()}%',
                        style: const TextStyle(
                          color: Colors.white, 
                          fontSize: 18, 
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 50),
              const Text("Freshness you can trust...", style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic)),
            ],
          ),
        ),
      ),
    );
  }
}
