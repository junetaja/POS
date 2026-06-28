import 'package:flutter/material.dart';

class DashboardStatisticCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const DashboardStatisticCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 16,
        ), // Padding vertikal disesuaikan
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: const Color(0xFFFF7A00),
            ), // Sedikit diperkecil dari 32 ke 28
            const SizedBox(height: 4),

            //  PERBAIKAN: Dibungkus FittedBox agar teks fleksibel mengecil jika kepanjangan
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 1),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
