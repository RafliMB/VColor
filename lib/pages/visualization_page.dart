import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vcolor_app/services/api_service.dart';
import 'package:vcolor_app/pages/color_detector_page.dart';
import 'result_display_page.dart';

class VisualizationScreen extends StatefulWidget {
  const VisualizationScreen({super.key});

  @override
  State<VisualizationScreen> createState() => _VisualizationScreenState();
}

class _VisualizationScreenState extends State<VisualizationScreen>
    with WidgetsBindingObserver {
  
  CameraController? _controller;
  bool _isCameraInitialized = false;
  bool _isUploading = false;
  bool _isColorSelected = false; 

  final ImagePicker _picker = ImagePicker();

  Color selectedColor = Colors.white;
  String colorName = "Warna";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Inisialisasi kamera langsung di initState agar lebih stabil
    _initializeCamera();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ambil argumen hanya sekali
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    
    if (args != null && args.containsKey('color')) {
      selectedColor = args['color'];
      colorName = args['name'] ?? "Warna";
      _isColorSelected = true;
    } else {
      _isColorSelected = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;

    // App background/foreground handling
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      // Dispose controller lama jika ada
      await _controller?.dispose();

      _controller = CameraController(
        cameras[0],
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      try {
        await _controller!.initialize();
        if (mounted) {
          setState(() => _isCameraInitialized = true);
        }
      } catch (e) {
        debugPrint("Camera Error: $e");
      }
    }
  }

  @override
  void dispose() {
    // 1. Hapus observer dulu
    WidgetsBinding.instance.removeObserver(this);
    
    // 2. Dispose controller dengan aman
    _controller?.dispose();
    
    super.dispose();
  }

  Future<void> _processImage(XFile image) async {
    if (_isUploading) return;

    setState(() => _isUploading = true);

    try {
      String hexColor = '#${selectedColor.value.toRadixString(16).padLeft(8, '0').substring(2)}';
      final result = await ApiService().uploadAndProcess(image, hexColor);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultDisplayPage(
            imageUrl: result['result_url'],
            originalUrl: result['original_url'],
            maskId: result['mask_id'],
            sourceId: result['source_id'],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal memproses: $e"), 
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    try {
      if (_controller!.value.isTakingPicture) return; // Cegah double tap
      
      await _controller!.setFlashMode(FlashMode.off); 
      final XFile image = await _controller!.takePicture();
      await _processImage(image);
    } catch (e) {
      debugPrint("Camera Error: $e");
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        await _processImage(image);
      }
    } catch (e) {
      debugPrint("Gallery Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Jika kamera belum siap, tampilkan loading hitam
    if (!_isCameraInitialized || _controller == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    // Hitung skala agar kamera full screen tanpa gepeng
    var camera = _controller!.value;
    final size = MediaQuery.of(context).size;
    var scale = size.aspectRatio * camera.aspectRatio;
    if (scale < 1) scale = 1 / scale;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. CAMERA PREVIEW
          Transform.scale(
            scale: scale,
            child: Center(child: CameraPreview(_controller!)),
          ),

          // 2. OVERLAY GRADIENT (Bawah)
          Positioned(
            bottom: 0, left: 0, right: 0, height: 250,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withAlpha(220),
                    Colors.black.withAlpha(100),
                    Colors.transparent
                  ],
                ),
              ),
            ),
          ),

          // 3. HEADER (Tombol Back & Info Warna)
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Tombol Back
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: ClipOval( 
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                ),
                
                // Info Warna (Hanya jika user memilih warna)
                if (_isColorSelected)
                  ClipRRect( 
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3), 
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 14, height: 14,
                              decoration: BoxDecoration(
                                color: selectedColor,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              colorName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // 4. INSTRUKSI TEKS
          Positioned(
            bottom: 160, left: 0, right: 0,
            child: Column(
              children: [
                Text(
                  "Arahkan kamera ke dinding",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withAlpha(230),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Pastikan pencahayaan cukup",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withAlpha(150),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // 5. CONTROLS AREA
          Positioned(
            bottom: 50, left: 0, right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // TOMBOL GALERI
                  GestureDetector(
                    onTap: _pickFromGallery,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(30),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white38),
                          ),
                          child: const Icon(Icons.photo_library_outlined,
                              color: Colors.white, size: 24),
                        ),
                        const SizedBox(height: 4),
                        const Text("Galeri", style: TextStyle(color: Colors.white70, fontSize: 10))
                      ],
                    ),
                  ),

                  // TOMBOL SHUTTER
                  GestureDetector(
                    onTap: _takePicture,
                    child: Container(
                      height: 80, width: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        color: Colors.white12,
                        boxShadow: [
                          BoxShadow(color: Colors.black.withAlpha(50), blurRadius: 10)
                        ]
                      ),
                      child: Center(
                        child: Container(
                          height: 64, width: 64,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: _isUploading
                              ? const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3),
                                )
                              : const Icon(Icons.camera_alt, color: Colors.black, size: 32),
                        ),
                      ),
                    ),
                  ),

                  // TOMBOL DETEKSI WARNA (BARU)
                  GestureDetector(
                    onTap: () {
                      // Pastikan Anda sudah import halaman ini di paling atas
                      Navigator.pushNamed(context, '/detector');
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(30),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white38),
                          ),
                          child: const Icon(
                            Icons.colorize, // Ikon pipet
                            color: Colors.yellow, 
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Deteksi", 
                          style: TextStyle(color: Colors.white70, fontSize: 10)
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 6. LOADING OVERLAY
          if (_isUploading)
            Container(
              color: Colors.black87,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 20),
                    const Text(
                      "Memproses Gambar...",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "AI sedang mengecat dinding Anda",
                      style: const TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}