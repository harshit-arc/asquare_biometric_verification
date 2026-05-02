import 'dart:io';
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class BiometricPage extends StatelessWidget {
  final File photo;
  final String roll;
  final String name;
  final String shift;

  const BiometricPage({
    required this.photo,
    required this.roll,
    required this.name,
    required this.shift,
  });

  Future<void> submit(BuildContext context) async {
    await ApiService.upload(
      "/api/biometric/save",
      {
        "roll_no": roll,
        "name": name,
        "shift": shift,
      },
      photo,
    );

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Biometric Saved")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Confirm Biometric")),
      body: Column(
        children: [
          Expanded(child: Image.file(photo)),
          ElevatedButton(
            onPressed: () => submit(context),
            child: Text("SUBMIT"),
          ),
        ],
      ),
    );
  }
}
