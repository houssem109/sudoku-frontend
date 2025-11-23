import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  bool isDark = true;

  @override
  Widget build(BuildContext context) {
    final usersRef = FirebaseFirestore.instance
        .collection('users')
        .orderBy('totalPoints', descending: true)
        .limit(50)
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
          '🏆 Leaderboard',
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
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: bgGradient),
        child: StreamBuilder<QuerySnapshot>(
          stream: usersRef,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(
                  color: isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF),
                ),
              );
            }

            final docs = snapshot.data!.docs;

            return SafeArea(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final data = docs[i].data() as Map<String, dynamic>;
                  final username = data['username'] ?? data['email'] ?? "Unknown";
                  final points = data['totalPoints'] ?? 0;

                  // Special styling for top 3
                  Color rankColor;
                  IconData? medalIcon;

                  if (i == 0) {
                    rankColor = const Color(0xFFFFD700); // Gold
                    medalIcon = Icons.emoji_events;
                  } else if (i == 1) {
                    rankColor = const Color(0xFFC0C0C0); // Silver
                    medalIcon = Icons.emoji_events;
                  } else if (i == 2) {
                    rankColor = const Color(0xFFCD7F32); // Bronze
                    medalIcon = Icons.emoji_events;
                  } else {
                    rankColor = isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF);
                    medalIcon = null;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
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
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: (i < 3 ? rankColor : (isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF)))
                            .withOpacity(0.3),
                        width: i < 3 ? 2 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (i < 3 ? rankColor : (isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF)))
                              .withOpacity(0.2),
                          blurRadius: 10,
                          spreadRadius: 1,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Rank Badge
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: i < 3
                                  ? [rankColor.withOpacity(0.8), rankColor]
                                  : isDark
                                  ? [
                                const Color(0xFF5A189A),
                                const Color(0xFF9D4EDD),
                              ]
                                  : [
                                const Color(0xFF7B2CBF),
                                const Color(0xFF9D4EDD),
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: rankColor.withOpacity(0.4),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Center(
                            child: medalIcon != null
                                ? Icon(
                              medalIcon,
                              color: Colors.white,
                              size: 28,
                            )
                                : Text(
                              "${i + 1}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Username
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                username,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Rank #${i + 1}",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white60 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Points
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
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
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "$points pts",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}