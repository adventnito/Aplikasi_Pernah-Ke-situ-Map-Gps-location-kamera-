import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'pages/home_page.dart';

void main() async {
  // Tambahan ini penting untuk GPS!
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PernakKeSituApp());
}

class PernakKeSituApp extends StatelessWidget {
  const PernakKeSituApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pernah Ke Situ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          primary: const Color(0xFF2E7D32),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}