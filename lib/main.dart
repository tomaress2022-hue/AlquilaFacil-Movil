import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const AlquilaFacilApp());
}

class AlquilaFacilApp extends StatelessWidget {
  const AlquilaFacilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AlquilaFacil',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
