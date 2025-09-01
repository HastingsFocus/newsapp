import 'package:flutter/material.dart';
import '../screens/auth/login_page.dart';
import '../screens/auth/signup_page.dart';
import '../screens/auth/profile_setup_page.dart';
import '../screens/auth/splash_page.dart';
import '../screens/home/home_page.dart';
import '../screens/profile/profile_page.dart';

class AppRoutes {
  // Route names
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const profileSetup = '/profile-setup';
  static const home = '/home';
  static const profile = '/profile';

  // Route generator
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case signup:
        return MaterialPageRoute(builder: (_) => const SignupPage());
      case profileSetup:
        return MaterialPageRoute(builder: (_) => const ProfileSetupPage());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfilePage());
      default:
        return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(child: Text('Page not found')),
            ));
    }
  }
}
