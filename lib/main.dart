import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sudoku_flutter/pages/leaderboard_page.dart';
import 'package:sudoku_flutter/pages/profile_page.dart';
import 'package:sudoku_flutter/pages/stats_page.dart';
import 'auth/RegisterPage.dart';
import 'auth/auth_gate.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sudoku',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const AuthGate(),
      routes: {
      '/leaderboard': (_) => const LeaderboardPage(),
        '/register': (_) => const RegisterPage(),
        '/profile': (_) => const ProfilePage(),
        '/stats': (_) => const StatsPage(),

      },
    );
  }

}
