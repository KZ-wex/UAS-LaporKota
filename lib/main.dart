import "package:flutter/material.dart";
import "package:firebase_core/firebase_core.dart";
import "firebase_options.dart";
import 'pages/login_page.dart'; // Mengarah ke file login baru

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Menginisialisasi Firebase menggunakan file config yang sudah ada di projectmu
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaporKota',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Menggunakan tema warna Navy Blue sesuai konsep kita
        primarySwatch: Colors.blue,
        primaryColor: const Color(0xFF0D47A1), 
      ),
      home: const LoginPage(), // Halaman pertama kali aplikasi dibuka
    );
  }
}
