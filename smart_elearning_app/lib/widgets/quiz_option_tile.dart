import 'package:flutter/material.dart';

class QuizOptionTile extends StatefulWidget {
  const QuizOptionTile({
    required this.option,
    required this.optionIndex,
    required this.isSelected,
    required this.showCorrectAnswer,
    required this.isCorrect,
    required this.onSelect,
    super.key,
  });
  final String option;
  final int optionIndex;
  final bool isSelected;
  final bool showCorrectAnswer;
  final bool isCorrect;
  final VoidCallback onSelect;

  @override
  State<QuizOptionTile> createState() => _QuizOptionTileState();
}

class _QuizOptionTileState extends State<QuizOptionTile> {
  @override
  Widget build(BuildContext context) {
    Color getBackgroundColor() {
      if (!widget.showCorrectAnswer) {
        return widget.isSelected
            ? Colors.blue.withValues(alpha: 0.2)
            : Colors.grey.withValues(alpha: 0.1);
      } else {
        if (widget.isCorrect) {
          return Colors.green.withValues(alpha: 0.2);
        } else if (widget.isSelected && !widget.isCorrect) {
          return Colors.red.withValues(alpha: 0.2);
        }
        return Colors.grey.withValues(alpha: 0.1);
      }
    }

    Color getBorderColor() {
      if (!widget.showCorrectAnswer) {
        return widget.isSelected ? Colors.blue : Colors.transparent;
      } else {
        if (widget.isCorrect) {
          return Colors.green;
        } else if (widget.isSelected && !widget.isCorrect) {
          return Colors.red;
        }
        return Colors.transparent;
      }
    }

    return GestureDetector(
      onTap: widget.showCorrectAnswer ? null : widget.onSelect,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: getBackgroundColor(),
          border: Border.all(color: getBorderColor(), width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.isSelected ? Colors.blue : Colors.grey,
                  width: 2,
                ),
                color: widget.isSelected ? Colors.blue : Colors.transparent,
              ),
              child: widget.isSelected
                  ? const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 18,
                    )
                  : null,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                widget.option,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (widget.showCorrectAnswer)
              Icon(
                widget.isCorrect ? Icons.check_circle : Icons.cancel,
                color: widget.isCorrect ? Colors.green : Colors.red,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
