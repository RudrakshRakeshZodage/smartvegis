import 'dart:ui';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'utils/theme.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'services/prediction_service.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';

// Screens
import 'screens/user/user_home_screen.dart';
import 'screens/vendor/vendor_dashboard_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/user/product_detail_screen.dart';
import 'screens/user/vendor_shop_screen.dart';

import 'screens/user/raise_complaint_screen.dart';
import 'screens/user/fair_price_check_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/user/vendor_map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final predictionService = PredictionService();
  await predictionService.initModels();
  
  try {
    if (kIsWeb) {
        await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } else if (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS) {
        await Firebase.initializeApp();
    } else {
        await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
  } catch (e) {
    print('Firebase Init Error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    
    final GoRouter router = GoRouter(
      initialLocation: kIsWeb ? '/login' : '/splash',
      refreshListenable: GoRouterRefreshStream(authService.authStateChanges),
      routes: [
        GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(path: '/user_home', builder: (context, state) => const UserHomeScreen()),
        GoRoute(path: '/vendor_home', builder: (context, state) => const VendorDashboardScreen()),
        GoRoute(path: '/admin_home', builder: (context, state) => const AdminDashboardScreen()),
        GoRoute(path: '/complaint', builder: (context, state) => const RaiseComplaintScreen()),
        GoRoute(path: '/map', builder: (context, state) => const VendorMapScreen()),
        GoRoute(path: '/fair_price', builder: (context, state) => const FairPriceCheckScreen()),
        
        // Deep Links
        GoRoute(
          path: '/p/:id',
          builder: (context, state) => ProductDetailScreen(productId: state.pathParameters['id']),
        ),
        GoRoute(
          path: '/v/:id',
          builder: (context, state) => VendorShopView(vendorId: state.pathParameters['id']),
        ),
        GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
      ],
      redirect: (context, state) async {
        final path = state.uri.path;
        final user = authService.currentUser;
        
        // Allowed paths for unauthenticated users
        final isAuthPath = path == '/login' || path == '/splash';
        final isDeepLink = path.startsWith('/p/') || path.startsWith('/v/');

        if (user == null) {
          if (isAuthPath || isDeepLink) return null;
          return '/login';
        }

        // Handle Authenticated Users
        try {
          // If they are on splash/login and logged in, find their home
          if (isAuthPath) {
            final userModel = await authService.getUserDetails(user.uid);
            if (userModel == null) return '/login'; // Something went wrong, log in again
            
            final role = userModel.role;
            if (role == 'admin') return '/admin_home';
            if (role == 'vendor') return '/vendor_home';
            return '/user_home';
          }
          
          // RBAC: Roles Based Access Control
          if (path == '/admin_home') {
            final userModel = await authService.getUserDetails(user.uid);
            if (userModel?.role != 'admin') return '/user_home';
          }
          
          if (path == '/vendor_home') {
             final userModel = await authService.getUserDetails(user.uid);
             if (userModel?.role != 'vendor' && userModel?.role != 'admin') return '/user_home';
          }

        } catch (e) {
          debugPrint("Redirect Error: $e");
          return '/login';
        }

        return null; // Stay where we are
      },
    );

    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => authService),
        Provider<FirestoreService>(create: (_) => FirestoreService()),
        Provider<PredictionService>(create: (_) => PredictionService()..initModels()),
        ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
        ChangeNotifierProvider<LanguageProvider>(create: (_) => LanguageProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp.router(
            title: 'SmartVegis',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            routerConfig: router,
            scrollBehavior: const MaterialScrollBehavior().copyWith(
              dragDevices: {
                PointerDeviceKind.mouse,
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.unknown,
              },
            ),
          );
        }
      ),
    );
  }
}

// Wrapper for VendorShopScreen to handle deep links
class VendorShopView extends StatelessWidget {
  final String? vendorId;
  const VendorShopView({super.key, this.vendorId});

  @override
  Widget build(BuildContext context) {
    if (vendorId == null) return const Scaffold(body: Center(child: Text("Missing Vendor ID")));
    
    final firestore = Provider.of<FirestoreService>(context, listen: false);
    return StreamBuilder(
      stream: firestore.getUserStream(vendorId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        if (!snapshot.hasData) return const Scaffold(body: Center(child: Text("Vendor not found")));
        return VendorShopScreen(vendor: snapshot.data!);
      },
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
