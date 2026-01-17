import 'dart:math';

import 'package:flutter/material.dart';

class ColorPickerWidget extends StatelessWidget {
  const ColorPickerWidget({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
  });

  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;

  static const int _columns = 10;
  static const int _rows = 10;

  List<Color> _buildPalette() {
    final colors = <Color>[];

    for (var row = 0; row < _rows; row++) {
      for (var col = 0; col < _columns; col++) {
        if (row == 0) {
          final t = col / (_columns - 1);
          colors.add(Color.lerp(Colors.white, Colors.black, t)!);
          continue;
        }

        final hue = (col / _columns) * 360;
        final saturation = 0.15 + (row / (_rows - 1)) * 0.85;
        final lightness = 0.92 - (row / (_rows - 1)) * 0.52;
        colors.add(HSLColor.fromAHSL(1, hue, saturation, lightness).toColor());
      }
    }

    return colors;
  }

  @override
  Widget build(BuildContext context) {
    final palette = _buildPalette();
    final size = min(MediaQuery.of(context).size.width, 360.0);
    final cellSize = (size - 16) / _columns;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Wrap(
        spacing: 0,
        runSpacing: 0,
        children: [
          for (final color in palette)
            GestureDetector(
              onTap: () => onColorSelected(color),
              child: Container(
                width: cellSize,
                height: cellSize,
                decoration: BoxDecoration(
                  color: color,
                  border: Border.all(
                    color: selectedColor == color
                        ? Colors.white
                        : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
