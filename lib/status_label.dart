import 'package:flutter/material.dart';

/// Coloured label: Expired = red, Soon = orange, OK = green.
class StatusLabel extends StatelessWidget {
  final String status;

  const StatusLabel(this.status, {super.key});

  Color get color {
    if (status == 'Expired') return Colors.red;
    if (status == 'Soon') return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
