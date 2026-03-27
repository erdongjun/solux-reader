import 'package:flutter/material.dart';

class AutoScrollControl extends StatelessWidget {
  final bool isScrolling;
  final double speed;
  final VoidCallback onToggle;
  final Function(double) onSpeedChanged;

  const AutoScrollControl({
    super.key,
    required this.isScrolling,
    required this.speed,
    required this.onToggle,
    required this.onSpeedChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '自动滚动',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: Icon(isScrolling ? Icons.pause : Icons.play_arrow),
                onPressed: onToggle,
                color: isScrolling ? Colors.orange : Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('滚动速度'),
          const SizedBox(height: 8),
          Slider(
            value: speed,
            min: 0.5,
            max: 10.0,
            divisions: 19,
            label: '${speed.toStringAsFixed(1)}x',
            onChanged: onSpeedChanged,
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '${speed.toStringAsFixed(1)}倍速',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
