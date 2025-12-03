import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SudokuDrawer extends StatelessWidget {
  final bool isDark;
  final Function(bool) onThemeToggle;

  const SudokuDrawer({
    super.key,
    required this.isDark,
    required this.onThemeToggle,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? "Guest";

    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF0F0A1F),
              const Color(0xFF1A1625),
              const Color(0xFF9D4EDD).withOpacity(0.4),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  color: Colors.transparent,
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: const Color(0xFF9D4EDD),
                  child: Text(
                    (email.isNotEmpty ? email[0] : '?').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                ),
                accountName: const Text(
                  "Sudoku Player",
                  style: TextStyle(color: Colors.white),
                ),
                accountEmail: Text(
                  email,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),

              // Profile
              ListTile(
                leading: const Icon(Icons.person, color: Colors.white),
                title: const Text(
                  "Profil",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/profile');
                },
              ),

              // Leaderboard
              ListTile(
                leading: const Icon(Icons.leaderboard, color: Colors.white),
                title: const Text(
                  "Classement",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/leaderboard');
                },
              ),
              ListTile(
                leading: const Icon(Icons.bar_chart, color: Colors.white),
                title: const Text("Statistiques", style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/stats');
                },
              ),

              const Divider(color: Colors.white24),

              // Dark Mode Toggle
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode, color: Colors.white),
                title: const Text(
                  "Mode sombre",
                  style: TextStyle(color: Colors.white),
                ),
                value: isDark,
                onChanged: onThemeToggle,
              ),

              const Spacer(),

              // Logout
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  "Déconnexion",
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}