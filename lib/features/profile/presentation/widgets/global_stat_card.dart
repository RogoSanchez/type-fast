import 'package:flutter/material.dart';

/// Card de estadística con el mismo estilo que HistoryScreen
/// (fondo `0xFF151A24`, esquinas 12).
class GlobalStatCard extends StatelessWidget {
  const GlobalStatCard({
    super.key,
    required this.label,
    required this.value,
  });

  static const _accent = Color(0xFF00E5FF);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF151A24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.white54),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: _accent),
            ),
          ],
        ),
      ),
    );
  }
}