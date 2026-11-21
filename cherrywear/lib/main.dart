import 'package:flutter/material.dart';
import 'screens/root_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const cherry = Color(0xFF9B1738);
    const blush = Color(0xFFFFF0F3);
    return MaterialApp(
      title: 'Cherrywear',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: cherry,
          primary: cherry,
          surface: blush,
        ),
        scaffoldBackgroundColor: blush,
        useMaterial3: true,
      ),
      home: const RootScreen(),
    );
  }
}
