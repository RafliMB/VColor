import 'dart:io'; // Untuk File
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Import Image Picker
import 'package:firebase_auth/firebase_auth.dart';
import 'package:vcolor_app/services/database_service.dart';
import 'package:vcolor_app/services/storage_service.dart'; // Import Storage Service

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  
  // Variabel untuk Foto
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  
  bool _isLoading = false;
  User? user;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _nameController.text = user!.displayName ?? "";
      _emailController.text = user!.email ?? "";
    }
  }

  // --- LOGIKA PILIH GAMBAR ---
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery, // Bisa diganti ImageSource.camera
        imageQuality: 80, // Kompres sedikit agar ringan
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal mengambil gambar: $e")),
      );
    }
  }

  // --- LOGIKA SIMPAN PROFIL ---
  Future<void> _updateProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        String? newPhotoUrl;

        // 1. Jika user memilih foto baru, upload ke Storage
        if (_imageFile != null) {
          newPhotoUrl = await StorageService().uploadImage(
            _imageFile!, 
            "profile_images" // Folder di Firebase Storage
          );
          
          if (newPhotoUrl != null) {
            // Update foto di Authentication agar tampil di seluruh app
            await user!.updatePhotoURL(newPhotoUrl);
          }
        }

        // 2. Update Display Name di Auth Firebase
        if (_nameController.text.trim() != user!.displayName) {
          await user!.updateDisplayName(_nameController.text.trim());
        }
        
        // 3. Update Data lengkap di Firestore
        await DatabaseService(uid: user!.uid).updateUserData(
          _nameController.text.trim(), 
          _emailController.text.trim(),
          photoUrl: newPhotoUrl // Kirim URL foto baru (jika ada)
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profil berhasil diperbarui!")),
        );
        Navigator.pop(context); // Kembali ke halaman sebelumnya

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal update: $e")),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Colors.black87),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Edit Profil",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              
              // --- 1. FOTO PROFIL (Preview & Edit) ---
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey.shade200,
                      // Logika Display Gambar:
                      // 1. Jika ada file lokal baru dipilih -> Tampilkan File
                      // 2. Jika tidak, tapi ada URL dari Firebase -> Tampilkan Network
                      // 3. Jika tidak ada keduanya -> Tampilkan Icon Person
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!) as ImageProvider
                          : (user?.photoURL != null
                              ? NetworkImage(user!.photoURL!)
                              : null),
                      child: (_imageFile == null && user?.photoURL == null)
                          ? Icon(Icons.person, size: 60, color: Colors.grey.shade400)
                          : null,
                    ),
                  ),
                  
                  // Tombol Kamera
                  GestureDetector(
                    onTap: _pickImage, // Panggil fungsi ambil gambar
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // --- 2. FORM FIELDS ---
              _buildTextField(
                controller: _nameController,
                label: "Nama Lengkap",
                icon: Icons.person_outline_rounded,
                validator: (val) => val!.isEmpty ? "Nama tidak boleh kosong" : null,
              ),
              
              const SizedBox(height: 20),
              
              _buildTextField(
                controller: _emailController,
                label: "Email",
                icon: Icons.email_outlined,
                isReadOnly: true, 
                hint: "Email tidak dapat diubah",
              ),

              const SizedBox(height: 50),

              // --- 3. TOMBOL SIMPAN ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _updateProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black87,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          "Simpan Perubahan",
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget Helper untuk Text Field Modern
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isReadOnly = false,
    String? hint,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: isReadOnly,
          validator: validator,
          style: TextStyle(color: isReadOnly ? Colors.grey : Colors.black87),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.grey),
            filled: true,
            fillColor: isReadOnly ? Colors.grey.shade100 : Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.black87, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1),
            ),
          ),
        ),
      ],
    );
  }
}