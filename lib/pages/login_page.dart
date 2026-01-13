import 'package:flutter/material.dart';
import 'package:vcolor_app/services/auth_service.dart';
import 'package:vcolor_app/pages/register_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // Tambahkan Form Key untuk validasi
  bool _isLoading = false;
  bool _obscurePassword = true;

  void _handleLogin() async {
    // 1. Validasi Form
    if (_formKey.currentState!.validate()) {
      
      // 2. Tampilkan Loading
      setState(() => _isLoading = true);
      
      // 3. Panggil Service Login
      final error = await AuthService().signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      
      // 4. Cek Hasil (Jika widget masih aktif)
      if (mounted) {
        // Matikan Loading
        setState(() => _isLoading = false);
        
        if (error == null) {
          // --- SUKSES ---
          // Debug print untuk memastikan kode jalan
          print("Login Berhasil! Mencoba pindah halaman..."); 

          // Pindah ke Home dan hapus riwayat halaman login (agar tidak bisa di-back)
          Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
          
        } else {
          // --- GAGAL ---
          // Tampilkan pesan error di bawah layar
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(error),
            backgroundColor: Colors.red,
          ));
        }
      }
    }
  }

  void _handleGoogleLogin() async {
    setState(() => _isLoading = true);
    
    // Panggil fungsi login
    final error = await AuthService().signInWithGoogle();
    
    if (mounted) {
      setState(() => _isLoading = false);
      
      if (error == null) {
        // --- SUKSES: PINDAH KE HOME ---
        print("Login Google Berhasil, Pindah ke Home...");
        Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(error),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.palette_rounded, size: 60, color: Colors.black),
                  const SizedBox(height: 30),
                  const Text("Selamat Datang", textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 40),

                  // Email
                  _buildTextField(
                    controller: _emailController,
                    label: "Email",
                    icon: Icons.email_outlined,
                    validator: (val) => !val!.contains("@") ? "Email tidak valid" : null,
                  ),
                  const SizedBox(height: 20),

                  // Password
                  _buildTextField(
                    controller: _passwordController,
                    label: "Password",
                    icon: Icons.lock_outline,
                    isPassword: true,
                    obscureText: _obscurePassword,
                    onTogglePassword: () => setState(() => _obscurePassword = !_obscurePassword),
                    validator: (val) => val!.length < 6 ? "Minimal 6 karakter" : null,
                  ),
                  
                  const SizedBox(height: 30),

                  // Tombol Masuk
                  SizedBox(
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Masuk", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),

                  const SizedBox(height: 30),
                  
                  // Google Login
                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : _handleGoogleLogin,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      side: BorderSide(color: Colors.grey.shade300),
                      backgroundColor: Colors.white,
                    ),
                    icon: Image.asset('assets/icons/google_icon.png', height: 24, errorBuilder: (_,__,___) => const Icon(Icons.public)),
                    label: const Text("Masuk dengan Google", style: TextStyle(color: Colors.black87)),
                  ),

                  const SizedBox(height: 30),
                  
                  // Link Daftar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Belum punya akun? ", style: TextStyle(color: Colors.grey[600])),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
                        child: const Text("Daftar", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onTogglePassword,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(obscureText ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                onPressed: onTogglePassword,
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }
}