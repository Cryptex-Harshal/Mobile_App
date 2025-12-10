import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/api_service.dart';

class SelfiePage extends StatefulWidget {
  const SelfiePage({super.key});

  @override
  State<SelfiePage> createState() => _SelfiePageState();
}

class _SelfiePageState extends State<SelfiePage> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool isCameraInitialized = false;
  XFile? capturedImage;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  Future<void> initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        throw Exception('No cameras available');
      }

      final frontCam = _cameras!.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras!.first,
      );

      _controller = CameraController(frontCam, ResolutionPreset.medium);
      await _controller!.initialize();

      if (!mounted) return;
      setState(() {
        isCameraInitialized = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera initialization failed: $e')),
        );
      }
      print("Camera initialization failed: $e");
    }
  }

  Future<void> takeSelfie() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Camera is not ready')),
      );
      return;
    }

    try {
      final XFile image = await _controller!.takePicture();
      if (!mounted) return;
      setState(() {
        capturedImage = image;
      });

      await uploadSelfieToServer(image);
    } catch (e) {
      print('Error taking picture: $e');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error taking picture: $e')));
      }
    }
  }

  Future<void> uploadSelfieToServer(XFile image) async {
    setState(() {
      isUploading = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final authToken = prefs.getString('auth_token');
    if (authToken == null || authToken.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication token missing')),
        );
      }
      setState(() {
        isUploading = false;
      });
      return;
    }

    final url = Uri.parse('${ApiService.baseUrl}api/v1/users/upload_image');
    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $authToken';
    request.headers['Accept'] = 'application/json';

    try {
      // ensure file exists
      if (image.path.isEmpty || !File(image.path).existsSync()) {
        throw Exception('Captured file not found');
      }

      request.files.add(await http.MultipartFile.fromPath('image', image.path));

      final streamedResponse = await request.send();
      final res = await http.Response.fromStream(streamedResponse);

      if (streamedResponse.statusCode == 200) {
        Map<String, dynamic> jsonBody = {};
        try {
          jsonBody = jsonDecode(res.body) as Map<String, dynamic>;
        } catch (e) {
          print('Failed to decode response JSON: $e');
        }

        final imageUrl = jsonBody['user']?['image_url'] as String?;
        if (imageUrl != null && imageUrl.isNotEmpty) {
          await prefs.setString('user_image_url', imageUrl);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('profile picture update')),
          );
        }
      } else {
        print('Upload failed: ${res.statusCode} - ${res.body}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Upload failed: ${res.statusCode}')),
          );
        }
      }
    } catch (e) {
      print('Upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Upload error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Take a Selfie')),
      body: Column(
        children: [
          Expanded(
            child: isCameraInitialized && _controller != null
                ? CameraPreview(_controller!)
                : const Center(child: CircularProgressIndicator()),
          ),
          if (capturedImage != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.file(File(capturedImage!.path), height: 200),
            ),
          const SizedBox(height: 10),
          isUploading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: CircularProgressIndicator(),
                )
              : ElevatedButton.icon(
                  onPressed: takeSelfie,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text("Capture Selfie"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}