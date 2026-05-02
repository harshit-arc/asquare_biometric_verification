import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../services/api_service.dart';

class CandidateDetailPage extends StatefulWidget {
  final String token;
  final String centerCode;
  final String shift;
  final Map<String, dynamic> candidate;

  const CandidateDetailPage({
    super.key,
    required this.token,
    required this.centerCode,
    required this.shift,
    required this.candidate,
  });

  @override
  State<CandidateDetailPage> createState() =>
      _CandidateDetailPageState();
}

class _CandidateDetailPageState
    extends State<CandidateDetailPage> {

  CameraController? _cameraController;
  bool isCameraReady = false;
  bool loading = false;
  bool submitted = false;
  String? capturedImagePath;

  @override
  void initState() {
    super.initState();
    initializeCamera();
  }

  Future<void> initializeCamera() async {
    final cameras = await availableCameras();
    final camera = cameras.first;

    _cameraController =
        CameraController(camera, ResolutionPreset.medium);

    await _cameraController!.initialize();

    if (!mounted) return;

    setState(() {
      isCameraReady = true;
    });
  }

  Future<void> capturePhoto() async {
    if (!isCameraReady) return;

    final image =
        await _cameraController!.takePicture();

    setState(() {
      capturedImagePath = image.path;
      submitted = false;
    });
  }

  void resetPhoto() {
    setState(() {
      capturedImagePath = null;
      submitted = false;
    });
  }

  // ✅ FIXED VERSION
  Future<void> saveBiometric() async {
    if (capturedImagePath == null) return;

    setState(() => loading = true);

    try {
      final file = File(capturedImagePath!);

      if (!await file.exists()) {
        throw Exception("Image not found");
      }

      final bytes = await file.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception("Image empty");
      }

      print("IMAGE SIZE: ${bytes.length}");

      final base64Image = base64Encode(bytes);

      await ApiService.saveBiometric(
        token: widget.token,
        rollNo: widget.candidate["roll_no"],
        shift: widget.shift,
        photoBase64: base64Image,
        deviceId: "DEVICE_001",
      );

      setState(() {
        loading = false;
        submitted = true;
      });

      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        Navigator.pop(context, true);
      }

    } catch (e) {
      print("SAVE ERROR: $e");
      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Save failed")),
      );
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final c = widget.candidate;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F2F),
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: const Text("Biometric Capture"),
      ),
      body: Column(
        children: [

          const SizedBox(height: 10),

          Text(
            c["name"],
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold),
          ),

          Text(
            "Roll: ${c["roll_no"]}",
            style: const TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: capturedImagePath != null
                ? Image.file(
                    File(capturedImagePath!),
                    fit: BoxFit.cover,
                  )
                : isCameraReady
                    ? CameraPreview(_cameraController!)
                    : const Center(
                        child: CircularProgressIndicator()),
          ),

          const SizedBox(height: 15),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                if (capturedImagePath == null)
                  ElevatedButton(
                    onPressed: capturePhoto,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      minimumSize:
                          const Size(double.infinity, 55),
                    ),
                    child: const Text("CAPTURE PHOTO"),
                  ),

                if (capturedImagePath != null && !submitted)
                  ElevatedButton(
                    onPressed: resetPhoto,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize:
                          const Size(double.infinity, 55),
                    ),
                    child: const Text("RESET PHOTO"),
                  ),

                const SizedBox(height: 10),

                if (capturedImagePath != null && !submitted)
                  ElevatedButton(
                    onPressed: loading ? null : saveBiometric,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize:
                          const Size(double.infinity, 55),
                    ),
                    child: loading
                        ? const CircularProgressIndicator(
                            color: Colors.white)
                        : const Text("SUBMIT BIOMETRIC"),
                  ),

                if (submitted)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 80,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}