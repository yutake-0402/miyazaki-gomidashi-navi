import 'package:flutter/material.dart';
import '../models/garbage_data.dart';

class GarbageChip extends StatelessWidget {
  final GarbageType type;
  final bool large;

  const GarbageChip({super.key, required this.type, this.large = false});

  @override
  Widget build(BuildContext context) {
    final fontSize = large ? 13.0 : 11.0;
    final padding = large
        ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6)
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 4);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: type.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: type.color.withValues(alpha: 0.35),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(type.emoji, style: TextStyle(fontSize: fontSize)),
          const SizedBox(width: 4),
          Text(
            type.label,
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
