import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const BookTrackerApp());
}

class BookTrackerApp extends StatelessWidget {
  const BookTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bookshelf',
      debugShowCheckedModeBanner: false, // Ocultar la etiqueta de "DEBUG"
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 73, 58, 183)),
        useMaterial3: true,
      ),
      // Iniciamos la app en la pantalla principal
      home: const HomeScreen(),
    );
  }
}