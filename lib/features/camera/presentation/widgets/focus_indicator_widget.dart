import 'package:flutter/material.dart';

/// Widget displaying animated focus indicator at tap point - iPhone style
class FocusIndicatorWidget extends StatelessWidget {
  final Offset? focusPoint;
  final bool visible;
  final Size previewSize;

  const FocusIndicatorWidget({
    super.key,
    required this.focusPoint,
    required this.visible,
    required this.previewSize,
  });

  @override
  Widget build(BuildContext context) {
    if (!visible || focusPoint == null) {
      return const SizedBox.shrink();
    }

    return AnimatedOpacity(
      opacity: visible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.yellow, width: 2),
        ),
        child: Stack(
          children: [
            // Top-left corner
            Positioned(
              top: -2,
              left: -2,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.yellow, width: 3),
                    left: BorderSide(color: Colors.yellow, width: 3),
                  ),
                ),
              ),
            ),
            // Top-right corner
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.yellow, width: 3),
                    right: BorderSide(color: Colors.yellow, width: 3),
                  ),
                ),
              ),
            ),
            // Bottom-left corner
            Positioned(
              bottom: -2,
              left: -2,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.yellow, width: 3),
                    left: BorderSide(color: Colors.yellow, width: 3),
                  ),
                ),
              ),
            ),
            // Bottom-right corner
            Positioned(
              bottom: -2,
              right: -2,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.yellow, width: 3),
                    right: BorderSide(color: Colors.yellow, width: 3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
