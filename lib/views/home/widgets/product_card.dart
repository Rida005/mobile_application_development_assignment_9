import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/product.dart';

/// ProductCard — a single product list item showing name, price, and actions.
///
/// Displays:
/// - Product name (bold)
/// - Formatted price (blue, bold)
/// - EDIT action (pencil icon + text)
/// - DELETE action (trash icon + text, in red)
///
/// This widget is purely presentational — it delegates actions via callbacks.
class ProductCard extends StatelessWidget {
  final Product product;

  /// Called when the user taps EDIT.
  final VoidCallback onEdit;

  /// Called when the user taps DELETE.
  final VoidCallback onDelete;

  const ProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Product name ──
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 4),

            // ── Price ──
            Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: AppTheme.priceStyle,
            ),

            const SizedBox(height: 10),

            const Divider(height: 1),

            const SizedBox(height: 8),

            // ── Action row ──
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // EDIT button
                _ActionButton(
                  icon: Icons.edit_outlined,
                  label: 'EDIT',
                  color: AppColors.textSecondary,
                  onTap: onEdit,
                ),

                const SizedBox(width: 4),

                // DELETE button
                _ActionButton(
                  icon: Icons.delete_outline,
                  label: 'DELETE',
                  color: AppColors.error,
                  onTap: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Small icon + text button used for the EDIT and DELETE actions on a card.
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
