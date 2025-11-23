import 'package:flutter/material.dart';

class NumberDialog extends StatelessWidget {
  final int initial;

  const NumberDialog({
    super.key,
    required this.initial,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF0F0A1F),
      title: const Text(
        'Choisir un nombre (0 pour effacer)',
        style: TextStyle(color: Colors.white),
      ),
      content: Wrap(
        spacing: 8,
        children: List.generate(
          10,
              (i) => ElevatedButton(
            onPressed: () => Navigator.of(context).pop(i.toString()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9D4EDD),
              foregroundColor: Colors.white,
            ),
            child: Text(i.toString()),
          ),
        ),
      ),
    );
  }
}