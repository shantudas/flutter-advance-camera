import 'package:flutter/material.dart';

/// Widget for zoom preset buttons (0.5x, 1x, 2x, etc.) - iPhone style
class ZoomPresetButtons extends StatelessWidget {
  final List<double> presets;
  final double currentZoom;
  final ValueChanged<double> onZoomChanged;

  const ZoomPresetButtons({
    super.key,
    required this.presets,
    required this.currentZoom,
    required this.onZoomChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: presets.map((preset) {
          final isSelected = (currentZoom - preset).abs() < 0.1;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: _ZoomPresetButton(
              zoom: preset,
              isSelected: isSelected,
              onTap: () => onZoomChanged(preset),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ZoomPresetButton extends StatelessWidget {
  final double zoom;
  final bool isSelected;
  final VoidCallback onTap;

  const _ZoomPresetButton({
    required this.zoom,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.yellow.withOpacity(0.9)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: Text(
            zoom < 1 ? '${zoom}x' : '${zoom.toInt()}x',
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white,
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
