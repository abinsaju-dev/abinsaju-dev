import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const ProductStoreApp());
}

class ProductStoreApp extends StatelessWidget {
  const ProductStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Product Store',

      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.indigo,
      ),

      home: const HomeScreen(),
    );
  }
}