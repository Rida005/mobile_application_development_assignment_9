import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// EmptyState — displayed when the API returns zero products.
///
/// Shows:
/// - A custom SVG-style illustration (drawn with Flutter widgets)
/// - A descriptive message
/// - An "Add Product" call-to-action button
class EmptyState extends StatelessWidget {
  /// Called when the user taps "Add Product".
  final VoidCallback onAddProduct;

  const EmptyState({super.key, required this.onAddProduct});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── Illustration ──
            _EmptyIllustration(),

            const SizedBox(height: 28),

            const Text(
              'No products found',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 10),

            const Text(
              'Your workspace is currently a clean slate.\nStart by adding your first product to the repository.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: 200,
              child: ElevatedButton.icon(
                onPressed: onAddProduct,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Product'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A simple geometric illustration that conveys "empty" — a box with dashed borders.
class _EmptyIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer dashed box (simulated with a custom painter)
          CustomPaint(
            size: const Size(80, 80),
            painter: _DashedBoxPainter(),
          ),
          // Box icon
          Icon(
            Icons.inbox_outlined,
            size: 42,
            color: AppColors.accent.withOpacity(0.6),
          ),
        ],
      ),
    );
  }
}

class _DashedBoxPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    const dashWidth = 5.0;
    const dashSpace = 4.0;

    // Draw dashed rectangle
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(8),
      ));

    final dashPath = _createDashedPath(path, dashWidth, dashSpace);
    canvas.drawPath(dashPath, paint);
  }

  Path _createDashedPath(Path source, double dashWidth, double dashSpace) {
    final Path dest = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        dest.addPath(
          metric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }
    return dest;
  }

  @override
  bool shouldRepaint(_DashedBoxPainter oldDelegate) => false;
}
