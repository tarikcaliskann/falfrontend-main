// lib/pages/upload_page.dart
import 'dart:convert';
import 'dart:io' as io show File;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';
import 'result_page.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  XFile? _pickedFile;
  final ImagePicker _picker = ImagePicker();
  bool isSending = false;

  Future<void> _pickFromGallery() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() => _pickedFile = file);
    }
  }

  Future<void> _captureFromCamera() async {
    final file = await _picker.pickImage(source: ImageSource.camera);
    if (file != null) {
      setState(() => _pickedFile = file);
    }
  }

  Future<void> _cropImage() async {
    if (_pickedFile == null) return;
    final cropped = await ImageCropper().cropImage(
      sourcePath: _pickedFile!.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Fotoğrafı Kırp',
          toolbarColor: Colors.deepPurple,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: false,
          aspectRatioPresets: [
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.original,
          ],
        ),
        IOSUiSettings(
          title: 'Fotoğrafı Kırp',
          aspectRatioLockEnabled: false,
        ),
      ],
    );
    if (cropped != null) {
      setState(() => _pickedFile = XFile(cropped.path));
    }
  }

  Future<void> _sendAndNavigate() async {
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen bir fotoğraf seçin veya çekin.')),
      );
      return;
    }
    setState(() => isSending = true);

    try {
      // resmi oku, base64'e çevir
      final bytes = await _pickedFile!.readAsBytes();
      final base64Image = base64Encode(bytes);

      final token = ''; // TODO: AuthService'den gerçek token al
      final comment = await FalApiService.sendFal(base64Image);



      if (comment != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultPage(
              imageFile: kIsWeb
                  ? _pickedFile!
                  : io.File(_pickedFile!.path),
              falComment: comment,
            ),
          ),
        );
      } else {
        throw Exception('Yorum alınamadı.');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata oluştu: $e')),
      );
    } finally {
      setState(() => isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // fotoğraf önizleme widget'ı
    Widget preview;
    if (_pickedFile == null) {
      preview = Text(
        '🔮 Fotoğraf seçilmedi.',
        style: GoogleFonts.crimsonPro(
          color: Colors.white70,
          fontSize: 18,
        ),
        textAlign: TextAlign.center,
      );
    } else if (kIsWeb) {
      preview = FutureBuilder<Uint8List>(
        future: _pickedFile!.readAsBytes(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.done && snap.hasData) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                snap.data!,
                height: 200,
                fit: BoxFit.cover,
              ),
            );
          }
          return const SizedBox(
            height: 200,
            child: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        },
      );
    } else {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          io.File(_pickedFile!.path),
          height: 200,
          fit: BoxFit.cover,
        ),
      );
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1F1B2E), Color(0xFF3A2F55)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // placeholder üstte boşluk
              const SizedBox(),
              // ortadaki içerik
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '📸 Fotoğrafını Yükle',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 28,
                          color: const Color(0xFFF9C784),
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      preview,
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed:
                                isSending ? null : _captureFromCamera,
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Kamera'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.deepPurple.shade400,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed:
                                isSending ? null : _pickFromGallery,
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Galeri'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.deepPurple.shade400,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: isSending ? null : _cropImage,
                            icon: const Icon(Icons.crop),
                            label: const Text('Kırp'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange.shade300,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed:
                            isSending ? null : _sendAndNavigate,
                        icon: isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                            : const Icon(Icons.auto_fix_high),
                        label: Text(
                            isSending ? 'Yükleniyor...' : 'Yorumu Al'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF9C784),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // footer
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.copyright,
                        color: Colors.white54, size: 16),
                    SizedBox(width: 8),
                    Text('© 2025 FalBakma',
                        style: TextStyle(color: Colors.white54)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
