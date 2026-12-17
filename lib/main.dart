import 'package:astrabar/dashboard.dart';
import 'package:astrabar/splash.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_preview/device_preview.dart';

// void main() {
//   runApp(MyApp());
// }

void main() {
  runApp(
    DevicePreview(
      enabled: true, // Set to false to disable in production
      builder: (context) => MyApp(), // Wrap MyApp with DevicePreview
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        fontFamily: GoogleFonts.poppins().fontFamily,
        appBarTheme: AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.transparent,
          titleTextStyle: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      home: DecisionStarterPage(),
    );
  }
}

class DecisionStarterPage extends StatefulWidget {
  const DecisionStarterPage({super.key});

  @override
  DecisionStarterPageState createState() => DecisionStarterPageState();
}

class DecisionStarterPageState extends State<DecisionStarterPage> {
  Future<Widget> checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    if (isLoggedIn) {
      // int userid = int.tryParse(prefs.getString('XUSERID') ?? "0") ?? 0;
      return MyAppX();
    } else {
      return SplashScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: checkLoginStatus(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body:
                Center(child: CircularProgressIndicator()), // Loading indicator
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text("Error loading data")),
          );
        } else {
          // Once ready, replace with the correct page
          return snapshot.data!;
        }
      },
    );
  }
}
