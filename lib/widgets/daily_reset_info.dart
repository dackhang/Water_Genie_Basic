import 'package:flutter/material.dart';
import '../services/water_intake_service.dart';

class DailyResetInfo extends StatelessWidget {
  const DailyResetInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF3B9CF7).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF3B9CF7).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: const Color(0xFF3B9CF7),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Progress resets daily at midnight',
              style: TextStyle(
                fontSize: 12,
                color: const Color(0xFF3B9CF7),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
