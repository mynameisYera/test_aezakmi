import 'package:aezakmi/features/home_page.dart';
import 'package:aezakmi/features/login_page.dart';
import 'package:aezakmi/firebase_options.dart';
import 'package:aezakmi/core/getit/get_injection.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await setupInjection();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: getIt<FirebaseAuth>().currentUser == null
          ? const LoginPage()
          : const HomePage(),
    );
  }
}