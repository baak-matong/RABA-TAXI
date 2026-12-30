import 'package:flutter/material.dart';
import 'features/rider/presentation/rider_home_screen.dart';

class RabaApp extends StatelessWidget {
  const RabaApp({super.key});

  static const blue = Color(0xFF079FE0);

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'RABA Taxi & Delivery',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue),
      scaffoldBackgroundColor: const Color(0xFFF7F9FC),
      useMaterial3: true,
      fontFamily: 'Roboto',
    ),
    home: const RiderHomeScreen(),
  );
}
