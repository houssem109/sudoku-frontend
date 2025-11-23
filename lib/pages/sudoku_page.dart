import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/api_service.dart';
import '../models/puzzle.dart';
import '../services/score_service.dart';
import '../widget/number_dialog.dart';
import '../widget/sudoku_drawer.dart';
import '../widget/sudoku_grid.dart';

class SudokuPage extends StatefulWidget {
  const SudokuPage({super.key});

  @override
  State<SudokuPage> createState() => _SudokuPageState();
}

class _SudokuPageState extends State<SudokuPage> {
  final ApiService api = ApiService();

  List<List<int>> grid = List.generate(9, (_) => List.filled(9, 0));
  List<List<bool>> fixed = List.generate(9, (_) => List.filled(9, false));

  String difficulty = 'easy';
  bool loading = false;
  bool solvedByCheat = false;
  bool isDark = true;

  late DateTime startTime;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    startTime = DateTime.now();
    _startTimer();
    fetchNew();
  }

  void _startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  // -------------------------
  // LOAD NEW PUZZLE
  // -------------------------
  Future<void> fetchNew() async {
    setState(() {
      loading = true;
      solvedByCheat = false;
    });

    startTime = DateTime.now();

    try {
      Puzzle p = await api.getPuzzle(difficulty);

      setState(() {
        grid = p.grid.map((r) => List<int>.from(r)).toList();
        fixed = List.generate(
          9,
              (i) => List.generate(9, (j) => grid[i][j] != 0),
        );
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    } finally {
      setState(() => loading = false);
    }
  }

  // -------------------------
  // SOLVE (CHEAT)
  // -------------------------
  Future<void> solve() async {
    setState(() => loading = true);
    try {
      final p = await api.solve(grid);
      setState(() {
        grid = p.grid.map((r) => List<int>.from(r)).toList();
        solvedByCheat = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
            Text("La solution est affichée — aucun point pour cette partie."),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de résoudre')),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  // -------------------------
  // VALIDATE SOLUTION
  // -------------------------
  Future<void> check() async {
    if (solvedByCheat) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("❌ Aucun point — vous avez utilisé 'Résoudre'"),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      bool ok = await api.check(grid);

      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('❌ Solution incorrecte')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('🎉 Solution correcte !')),
          );
          await onPuzzleSolved();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  // -------------------------
  // SAVE SCORE
  // -------------------------
  Future<void> onPuzzleSolved() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final duration = DateTime.now().difference(startTime);
    final score = ScoreService.computeScore(difficulty, duration);

    await FirebaseFirestore.instance.collection('users').doc(uid).set(
      {
        'totalPoints': FieldValue.increment(score),
        'lastGameAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    if (mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1A1625) : Colors.white,
          title: const Text("Bravo 🎉"),
          content: Text(
            "Tu as gagné : $score points\n"
                "Temps: ${duration.inSeconds}s",
            style: const TextStyle(fontSize: 18),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                fetchNew();
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
  }

  // -------------------------
  // CELL CLICK HANDLER
  // -------------------------
  Future<void> onCellTap(int i, int j) async {
    if (fixed[i][j]) return;

    final valStr = await showDialog<String>(
      context: context,
      builder: (_) => NumberDialog(initial: grid[i][j]),
    );

    if (valStr != null) {
      setState(() {
        grid[i][j] = int.tryParse(valStr) ?? 0;
      });
    }
  }

  // -------------------------
  // ACTION BUTTON
  // -------------------------
  Widget buildActionButton(String label, IconData icon, VoidCallback onTap) {
    final btnColor = isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF);
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: btnColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 6,
        shadowColor: btnColor.withOpacity(0.7),
      ),
    );
  }

  // -------------------------
  // UI
  // -------------------------
  @override
  Widget build(BuildContext context) {
    final secondsElapsed = DateTime.now().difference(startTime).inSeconds;

    final bgGradient = LinearGradient(
      colors: isDark
          ? [
        const Color(0xFF0F0A1F),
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
      drawer: SudokuDrawer(
        isDark: isDark,
        onThemeToggle: (value) {
          setState(() {
            isDark = value;
          });
        },
      ),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black87,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Sudoku',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.timer, size: 16, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  '${secondsElapsed}s',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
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
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              dropdownColor: const Color(0xFF0F0A1F),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              value: difficulty,
              onChanged: (v) {
                if (v != null) {
                  setState(() => difficulty = v);
                  fetchNew();
                }
              },
              items: [
                'beginner',
                'easy',
                'medium',
                'hard',
                'expert',
                'master',
                'extreme'
              ]
                  .map(
                    (d) => DropdownMenuItem(
                  value: d,
                  child: Text(
                    d.toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              )
                  .toList(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchNew,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: bgGradient),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Sudoku Grid
              SudokuGrid(
                grid: grid,
                fixed: fixed,
                isDark: isDark,
                onCellTap: onCellTap,
              ),
              const SizedBox(height: 10),
              // Action Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    buildActionButton('Nouvelle', Icons.refresh, fetchNew),
                    buildActionButton('Valider', Icons.check, check),
                    buildActionButton('Résoudre', Icons.lightbulb, solve),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}