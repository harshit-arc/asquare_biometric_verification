import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {

  final TextEditingController centerController =
      TextEditingController();
  final TextEditingController passwordController =
      TextEditingController();

  bool loading = false;
  bool obscure = true;

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _controller.forward();
  }

  Future<void> login() async {

    if (centerController.text.isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter all fields")),
      );
      return;
    }

    setState(() => loading = true);

    try {

      final res = await ApiService.login(
        centerCode: centerController.text.trim(),
        password: passwordController.text.trim(),
      );

      final prefs =
          await SharedPreferences.getInstance();

      String? deviceId =
          prefs.getString("device_id");

      if (deviceId == null) {
        deviceId =
            ApiService.generateDeviceId();
        await prefs.setString(
            "device_id", deviceId);
      }

      Navigator.pushReplacementNamed(
        context,
        "/dashboard",
        arguments: {
          "token": res["token"],
          "center_code":
              centerController.text.trim(),
        },
      );

    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login Failed")),
      );
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0B0F2F),
              Color(0xFF1E2A78),
              Color(0xFF4E73DF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Center(
          child: FadeTransition(
            opacity: _animation,
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [

                  /* ======================
                     LOGO
                  ====================== */
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0.7, end: 1),
                    duration: const Duration(milliseconds: 600),
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: child,
                      );
                    },
                    child: Image.asset(
                      "assets/asquare-logo.png",
                      height: 95,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "ASQUARE",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "BIOMETRIC VERIFICATION",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                      letterSpacing: 1.5,
                    ),
                  ),

                  const SizedBox(height: 40),

                  /* ======================
                     GLASS CARD
                  ====================== */
                  Container(
                    padding:
                        const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius:
                          BorderRadius.circular(22),
                      border: Border.all(
                          color: Colors.white24),
                    ),
                    child: Column(
                      children: [

                        TextField(
                          controller:
                              centerController,
                          style: const TextStyle(
                              color: Colors.white),
                          decoration:
                              const InputDecoration(
                            labelText:
                                "Center Code",
                            labelStyle:
                                TextStyle(
                                    color:
                                        Colors.white70),
                            enabledBorder:
                                UnderlineInputBorder(
                              borderSide:
                                  BorderSide(
                                      color:
                                          Colors
                                              .white30),
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        TextField(
                          controller:
                              passwordController,
                          obscureText: obscure,
                          style: const TextStyle(
                              color: Colors.white),
                          decoration:
                              InputDecoration(
                            labelText:
                                "Password",
                            labelStyle:
                                const TextStyle(
                                    color:
                                        Colors.white70),
                            enabledBorder:
                                const UnderlineInputBorder(
                              borderSide:
                                  BorderSide(
                                      color:
                                          Colors
                                              .white30),
                            ),
                            suffixIcon:
                                IconButton(
                              icon: Icon(
                                obscure
                                    ? Icons.visibility
                                    : Icons
                                        .visibility_off,
                                color:
                                    Colors.white70,
                              ),
                              onPressed: () {
                                setState(() {
                                  obscure =
                                      !obscure;
                                });
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 35),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(
                                      0xFF4E73DF),
                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(16),
                              ),
                              elevation: 6,
                            ),
                            onPressed:
                                loading ? null : login,
                            child: loading
                                ? const CircularProgressIndicator(
                                    color:
                                        Colors.white,
                                  )
                                : const Text(
                                    "LOGIN",
                                    style:
                                        TextStyle(
                                      fontSize:
                                          16,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                      letterSpacing:
                                          1,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    "Secure Biometric Authentication System",
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
