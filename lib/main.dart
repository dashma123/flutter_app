import 'package:flutter/material.dart';
import 'package:fluttersdk_wind/fluttersdk_wind.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WindTheme(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Prasy',
        theme: ThemeData(
          scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) =>LoginScreen(),
          '/signup': (context) => SignUpScreen(),
        },
      ),
    );
  }
}