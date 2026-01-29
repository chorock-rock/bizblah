import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'providers/user_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/business_auth_screen.dart';
import 'screens/phone_auth_screen.dart';
import 'screens/brand_review_screen.dart';
import 'screens/home_screen.dart';
import 'screens/create_post_screen.dart';
import 'screens/post_detail_screen.dart';
import 'screens/mypage_screen.dart';
import 'services/business_api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase 초기화
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('Firebase 초기화 실패: $e');
  }
  
  runApp(const MyApp());
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/business-auth',
      builder: (context, state) => const BusinessAuthScreen(),
    ),
    GoRoute(
      path: '/phone-auth',
      builder: (context, state) {
        final businessInfo = state.extra as BusinessInfo;
        return PhoneAuthScreen(businessInfo: businessInfo);
      },
    ),
    GoRoute(
      path: '/review',
      builder: (context, state) => const BrandReviewScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/post/create',
      builder: (context, state) => const CreatePostScreen(),
    ),
    GoRoute(
      path: '/post/:id',
      builder: (context, state) {
        final postId = state.pathParameters['id']!;
        return PostDetailScreen(postId: postId);
      },
    ),
    GoRoute(
      path: '/mypage',
      builder: (context, state) => const MypageScreen(),
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserProvider(),
      child: MaterialApp.router(
        title: 'BIZBLAH',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
