import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

import '../../database/local_db.dart';
import '../../services/device_service.dart';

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

  /* =========================
     INIT CAMERA
  ========================= */
  Future<void> initializeCamera() async {
    try {

      final cameras = await availableCameras();

      final camera = cameras.first;

      _cameraController = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (!mounted) return;

      setState(() {
        isCameraReady = true;
      });

    } catch (e) {

      debugPrint(
        "CAMERA ERROR : $e",
      );
    }
  }

  /* =========================
     CAPTURE PHOTO
  ========================= */
  Future<void> capturePhoto() async {

    if (!isCameraReady) return;

    try {

      final image =
          await _cameraController!.takePicture();

      setState(() {
        capturedImagePath = image.path;
        submitted = false;
      });

    } catch (e) {

      debugPrint(
        "CAPTURE ERROR : $e",
      );
    }
  }

  /* =========================
     RESET PHOTO
  ========================= */
  void resetPhoto() {

    setState(() {

      capturedImagePath = null;
      submitted = false;

    });
  }

  /* =========================
     SAVE OFFLINE
  ========================= */
  Future<void> saveBiometric() async {

    if (capturedImagePath == null) {
      return;
    }

    setState(() {
      loading = true;
    });

    try {

      final rollNo =
          widget.candidate["roll_no"];

      final alreadyCaptured =
          LocalDb.isCaptured(rollNo);

      if (alreadyCaptured) {

        setState(() {
          loading = false;
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              "Candidate Already Captured",
            ),
          ),
        );

        return;
      }

      final deviceId =
          await DeviceService.getDeviceId();

      await LocalDb.insertBiometric(
        rollNo: rollNo,
        shift: widget.shift,
        photoPath: capturedImagePath!,
        deviceId: deviceId,
      );

      setState(() {

        loading = false;
        submitted = true;

      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Saved Offline Successfully",
          ),
        ),
      );

      await Future.delayed(
        const Duration(seconds: 1),
      );

      if (mounted) {
        Navigator.pop(context, true);
      }

    } catch (e) {

      debugPrint(
        "SAVE ERROR : $e",
      );

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            "Save Failed : $e",
          ),
        ),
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

      backgroundColor:
          const Color(0xFF0B0F2F),

      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: const Text(
          "Biometric Capture",
        ),
      ),

      body: Column(
        children: [

          const SizedBox(height: 12),

          Text(
            c["name"] ?? "",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            "Roll No : ${c["roll_no"]}",
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),

          const SizedBox(height: 15),

          Expanded(

            child: capturedImagePath != null

                ? Image.file(
                    File(
                      capturedImagePath!,
                    ),
                    fit: BoxFit.cover,
                  )

                : isCameraReady

                    ? CameraPreview(
                        _cameraController!,
                      )

                    : const Center(
                        child:
                            CircularProgressIndicator(),
                      ),
          ),

          Padding(
            padding:
                const EdgeInsets.all(16),

            child: Column(
              children: [

                if (capturedImagePath == null)

                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      onPressed:
                          capturePhoto,

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.deepPurple,
                      ),

                      child: const Text(
                        "CAPTURE PHOTO",
                      ),
                    ),
                  ),

                if (capturedImagePath != null &&
                    !submitted)

                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      onPressed:
                          resetPhoto,

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.red,
                      ),

                      child: const Text(
                        "RESET PHOTO",
                      ),
                    ),
                  ),

                const SizedBox(height: 10),

                if (capturedImagePath != null &&
                    !submitted)

                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      onPressed:
                          loading
                              ? null
                              : saveBiometric,

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.green,
                      ),

                      child: loading

                          ? const CircularProgressIndicator(
                              color:
                                  Colors.white,
                            )

                          : const Text(
                              "SAVE OFFLINE",
                            ),
                    ),
                  ),

                if (submitted)

                  const Padding(
                    padding:
                        EdgeInsets.only(
                      top: 12,
                    ),

                    child: Icon(
                      Icons.check_circle,
                      size: 80,
                      color: Colors.green,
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