import 'package:flutter/material.dart';
import 'package:lamp_animation/new.dart';

import 'lamp_simple.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Poppins',
      ),
      home: lamp_advanced(),
    );
  }
}

