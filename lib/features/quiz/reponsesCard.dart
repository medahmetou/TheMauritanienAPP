import 'package:flutter/material.dart';

class ReponsesCard extends StatelessWidget {
  final String reponse;
  final VoidCallback? onTap; // Made nullable to allow disabling taps
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;

  const ReponsesCard({
    super.key,
    required this.reponse,
    this.onTap, // Not required anymore (nullable)
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
  });

  @override
  Widget build(BuildContext context) {
    Color getBackgroundColor() {
      if (!showResult) {
        return isSelected ? Colors.blue.shade100 : Colors.white;
      }

      if (isCorrect) {
        return Colors.green.shade100;
      }

      if (isSelected && !isCorrect) {
        return Colors.red.shade100;
      }

      return Colors.white;
    }

    Color getBorderColor() {
      if (!showResult) {
        return isSelected ? Colors.blue : Colors.grey.shade300;
      }

      if (isCorrect) {
        return Colors.green;
      }

      if (isSelected && !isCorrect) {
        return Colors.red;
      }

      return Colors.grey.shade300;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap:
            onTap, // InkWell accepts null → disables tap when showResults=true
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: getBackgroundColor(),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: getBorderColor(), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(reponse, style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}
