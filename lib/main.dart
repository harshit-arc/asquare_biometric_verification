import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'database/local_db.dart';
import 'modules/auth/login_page.dart';
import 'modules/dashboard/dashboard_page.dart';
import 'modules/candidate/candidate_list_page.dart';
import 'modules/candidate/candidate_detail_page.dart';
import 'modules/splash/splash_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await LocalDb.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ASQUARE Biometric Verification',

      theme: ThemeData(
        fontFamily: 'Montserrat',
        scaffoldBackgroundColor: const Color(0xFF0B0F2F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4E73DF),
          brightness: Brightness.dark,
        ),
      ),

      initialRoute: "/",
      routes: {
        "/": (context) => SplashScreen(),
        "/login": (context) => const LoginPage(),
        "/dashboard": (context) => const DashboardPage(),
        "/candidates": (context) {
          final args = ModalRoute.of(context)!
              .settings.arguments as Map<String, dynamic>;
          return CandidateListPage(
            token: args["token"],
            centerCode: args["centerCode"],
            shift: args["shift"],
          );
        },
        "/candidate-detail": (context) {
          final args = ModalRoute.of(context)!
              .settings.arguments as Map<String, dynamic>;
          return CandidateDetailPage(
            token: args["token"],
            centerCode: args["centerCode"],
            shift: args["shift"],
            candidate: args["candidate"],
          );
        },
      },
    );
  }
}
