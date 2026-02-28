
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:example_app_2/login_screen.dart';
import 'package:example_app_2/main_scaffold.dart'; // Import the new scaffold

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple, // Changed to deepPurple to match nav bar
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            // If logged in, go directly to the MainScaffold
            return const MainScaffold();
          } else {
            // If not logged in, show the LoginScreen
            return const LoginScreen();
          }
        },
      ),
    );
  }
}
