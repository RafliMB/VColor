import 'package:flutter/material.dart';
import 'constants.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/main_nav_page.dart';
import 'pages/search_page.dart';
import 'pages/color_detail_page.dart';
import 'pages/visualization_page.dart';
import 'pages/profile_page.dart';
import 'pages/edit_profile_page.dart';
import 'pages/favorite_colors_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VColor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.lemonYellow,
        fontFamily: 'Poppins',
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/main': (context) => const MainNavScreen(),
        '/search': (context) => const SearchResultScreen(),
        '/visualization': (context) => const VisualizationScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/edit_profile': (context) => const EditProfileScreen(),
        '/favorite': (context) => const FavoriteColorsScreen(),
        '/detail': (context) => const ColorDetailScreen(), 
      },
    );
  }
}