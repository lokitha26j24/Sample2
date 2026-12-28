import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'utils/app_constants.dart';

class ServoraApp extends StatelessWidget {
  const ServoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
