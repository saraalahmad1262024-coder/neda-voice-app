import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CoinBadge extends StatelessWidget {
  final int coins;
  final VoidCallback? onTap;
  final bool compact;

  const CoinBadge({
    super.key,
    required this.coins,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 11,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: fadeColor(AppColors.gold, 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fadeColor(AppColors.gold, 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🪙', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(
            _formatNumber(coins),
            style: TextStyle(
              color: AppColors.gold,
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add,
                size: 12,
                color: AppColors.bg,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: content,
    );
  }

  String _formatNumber(int value) {
    if (value >= 10000) {
      return '${(value / 1000).toStringAsFixed(1)}k';
    }
    return value.toString();
  }
}
