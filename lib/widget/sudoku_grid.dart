import 'package:flutter/material.dart';

class SudokuGrid extends StatelessWidget {
  final List<List<int>> grid;
  final List<List<bool>> fixed;
  final bool isDark;
  final Function(int, int) onCellTap;

  const SudokuGrid({
    super.key,
    required this.grid,
    required this.fixed,
    required this.isDark,
    required this.onCellTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF0F0A1F),
              const Color(0xFF1A1625),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: (isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF))
                  .withOpacity(0.4),
              blurRadius: 18,
              spreadRadius: 1,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(8),
        child: AspectRatio(
          aspectRatio: 1,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 81,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 9,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemBuilder: (ctx, idx) {
              final i = idx ~/ 9;
              final j = idx % 9;
              return _buildCell(i, j);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int i, int j) {
    final value = grid[i][j];
    final isFixed = fixed[i][j];

    final baseColor = isDark ? const Color(0xFF231E35) : Colors.white;
    final borderColor =
    isDark ? const Color(0xFF9D4EDD) : const Color(0xFF7B2CBF);
    final textColor = isFixed
        ? (isDark ? Colors.white : Colors.black87)
        : (isDark ? const Color(0xFF9D4EDD) : const Color(0xFF5A189A));

    // Thicker borders for 3x3 grid separation
    final isTopEdge = i % 3 == 0;
    final isLeftEdge = j % 3 == 0;

    return GestureDetector(
      onTap: () => onCellTap(i, j),
      child: Container(
        decoration: BoxDecoration(
          color: baseColor.withOpacity(0.9),
          borderRadius: BorderRadius.circular(6),
          border: Border(
            top: BorderSide(
              color: borderColor,
              width: isTopEdge ? 3.0 : 0.5,
            ),
            left: BorderSide(
              color: borderColor,
              width: isLeftEdge ? 3.0 : 0.5,
            ),
            right: BorderSide(
              color: borderColor,
              width: j == 8 ? 3.0 : 0.5,
            ),
            bottom: BorderSide(
              color: borderColor,
              width: i == 8 ? 3.0 : 0.5,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          value == 0 ? '' : value.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: isFixed ? FontWeight.bold : FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}