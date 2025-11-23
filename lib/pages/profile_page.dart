import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isDark = true;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final userDoc = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots();

    final bgGradient = LinearGradient(
      colors: isDark
          ? [
        const Color(0xFF0F0A1F),
        const Color(0xFF1A1625),
      ]
          : [
        Colors.grey.shade100,
        Colors.purple.shade50,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black87,
        ),
        title: Text(
          '👤 Profile',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF5A189A),
                const Color(0xFF9D4EDD),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              setState(() {
                isDark = !isDark;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: bgGradient),
        child: StreamBuilder<DocumentSnapshot>(
          stream: userDoc,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(
                  color: isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF),
                ),
              );
            }

            final data = snapshot.data!.data() as Map<String, dynamic>?;

            if (data == null) {
              return Center(
                child: Text(
                  "No profile data found.",
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontSize: 18,
                  ),
                ),
              );
            }

            final username = data['username'] ?? "-";
            final email = data['email'] ?? "-";
            final points = data['totalPoints'] ?? 0;
            final lastGame = data['lastGameAt'] != null
                ? (data['lastGameAt'] as Timestamp).toDate()
                : null;

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Avatar
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF))
                                .withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF),
                        child: Text(
                          (username.isNotEmpty ? username[0] : email[0]).toUpperCase(),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Info Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [
                            const Color(0xFF0F0A1F),
                            const Color(0xFF231E35),
                          ]
                              : [
                            Colors.white,
                            Colors.purple.shade50,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF))
                              .withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF))
                                .withOpacity(0.2),
                            blurRadius: 15,
                            spreadRadius: 1,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Username
                          _buildInfoRow(
                            icon: Icons.person,
                            label: "Username",
                            value: username,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 20),

                          // Email
                          _buildInfoRow(
                            icon: Icons.email,
                            label: "Email",
                            value: email,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 20),

                          // Divider
                          Divider(
                            color: (isDark ? Colors.white : Colors.black)
                                .withOpacity(0.2),
                            thickness: 1,
                          ),
                          const SizedBox(height: 20),

                          // Total Points
                          Center(
                            child: Column(
                              children: [
                                Text(
                                  "Total Points",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: isDark ? Colors.white70 : Colors.black54,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: isDark
                                          ? [
                                        const Color(0xFF5A189A),
                                        const Color(0xFF9D4EDD),
                                      ]
                                          : [
                                        const Color(0xFF7B2CBF),
                                        const Color(0xFF9D4EDD),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF))
                                            .withOpacity(0.4),
                                        blurRadius: 10,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    "$points pts",
                                    style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Divider
                          Divider(
                            color: (isDark ? Colors.white : Colors.black)
                                .withOpacity(0.2),
                            thickness: 1,
                          ),
                          const SizedBox(height: 20),

                          // Last Game
                          _buildInfoRow(
                            icon: Icons.timer,
                            label: "Last Game",
                            value: lastGame != null
                                ? "${lastGame.day}/${lastGame.month}/${lastGame.year} at ${lastGame.hour}:${lastGame.minute.toString().padLeft(2, '0')}"
                                : "No games played yet",
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF))
                .withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF),
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white60 : Colors.black45,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}