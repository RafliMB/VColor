import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:vcolor_app/firebase_options.dart';
import 'package:vcolor_app/pages/home_page.dart';
import 'services/auth_service.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/main_nav_page.dart';
import 'pages/search_page.dart';
import 'pages/color_detail_page.dart';
import 'pages/visualization_page.dart';
import 'pages/profile_page.dart';
import 'pages/edit_profile_page.dart';
import 'pages/favorite_colors_page.dart';
import 'pages/color_detector_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamProvider<User?>.value(
      value: AuthService().user,
      initialData: null,
      child: MaterialApp(
        title: 'VColor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          // Setup Modern Theme
          useMaterial3: true,
          fontFamily: 'Poppins',
          // Gunakan background putih gading/abu sangat muda agar bersih
          scaffoldBackgroundColor: const Color(0xFFF8F9FD), 
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C63FF), // Ganti dengan warna brand utama Anda
            surface: const Color(0xFFF8F9FD),
          ),
          // Hapus divider default pada list
          dividerTheme: const DividerThemeData(color: Colors.transparent),
        ),
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const HomeScreen(),
          '/register': (context) => const RegisterScreen(),
          '/main': (context) => const MainNavScreen(),
          '/search': (context) => const SearchResultScreen(),
          '/visualization': (context) => const VisualizationScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/edit_profile': (context) => const EditProfileScreen(),
          '/favorite': (context) => const FavoriteColorsScreen(),
          '/detail': (context) => const ColorDetailScreen(),
          '/detector': (context) => const ColorDetectorPage(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<User?>(context);
    return user == null ? const LoginScreen() : const MainNavScreen();
  }
}