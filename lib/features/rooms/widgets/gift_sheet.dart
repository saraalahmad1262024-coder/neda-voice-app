import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coin_badge.dart';
import '../../../data/models/store_model.dart';
import '../../../data/models/user_model.dart';
import '../../../state/app_controller.dart';

class GiftSheet extends StatefulWidget {
  final List<UserModel> recipients;
  final String? initialRecipientId;
  final bool showQuantityPicker;
  final void Function(GiftModel gift, String recipientId, int count) onSend;

  const GiftSheet({
    super.key,
    required this.recipients,
    this.initialRecipientId,
    this.showQuantityPicker = true,
    required this.onSend,
  });

  @override
  State<GiftSheet> createState() => _GiftSheetState();
}

class _GiftSheetState extends State<GiftSheet> {
  String? _selectedGiftId;
  late String _selectedRecipientId;
  int _count = 1;

  static const _quantities = [1, 5, 10];

  @override
  void initState() {
    super.initState();
    _selectedRecipientId = widget.initialRecipientId ??
        (widget.recipients.isNotEmpty ? widget.recipients.first.id : '');
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final gifts = controller.gifts;
    _selectedGiftId ??= gifts.first.id;
    final selectedGift = gifts.firstWhere(
      (g) => g.id == _selectedGiftId,
      orElse: () => gifts.first,
    );
    final totalCost = selectedGift.price * _count;
    final canAfford = controller.coins >= totalCost;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: fadeColor(Colors.white, 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Text(
                  '🎁 إرسال هدية',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                CoinBadge(
                  coins: controller.coins,
                  onTap: () {
                    Navigator.of(context).pop();
                    controller.setNavIndex(2);
                  },
                ),
              ],
            ),
            if (widget.recipients.length > 1) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.recipients.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final user = widget.recipients[index];
                    final selected = user.id == _selectedRecipientId;
                    return ChoiceChip(
                      label: Text('${user.emoji} ${user.name.split(' ').first}'),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedRecipientId = user.id),
                      selectedColor: fadeColor(AppColors.primary, 0.35),
                      backgroundColor: AppColors.card,
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: gifts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.86,
              ),
              itemBuilder: (context, index) {
                final gift = gifts[index];
                final isSelected = gift.id == _selectedGiftId;
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _selectedGiftId = gift.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? fadeColor(gift.accentColor, 0.2)
                          : AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? gift.accentColor : AppColors.border,
                        width: isSelected ? 1.6 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(gift.emoji, style: const TextStyle(fontSize: 27)),
                        const SizedBox(height: 4),
                        Text(
                          gift.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '🪙 ${gift.price}',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (widget.showQuantityPicker) ...[
                  for (final q in _quantities)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _count = q),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _count == q
                                ? fadeColor(AppColors.pink, 0.25)
                                : AppColors.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _count == q
                                  ? AppColors.pink
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            'x$q',
                            style: TextStyle(
                              color: _count == q
                                  ? Colors.white
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  const Spacer(),
                ],
                Expanded(
                  flex: widget.showQuantityPicker ? 0 : 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: canAfford ? AppColors.brandGradient : null,
                      color: canAfford ? null : AppColors.cardElevated,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 12,
                        ),
                      ),
                      onPressed: canAfford
                          ? () {
                              Navigator.of(context).pop();
                              widget.onSend(
                                selectedGift,
                                _selectedRecipientId,
                                _count,
                              );
                            }
                          : null,
                      child: Text(
                        canAfford
                            ? 'إرسال ($totalCost 🪙)'
                            : 'رصيد غير كافٍ',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
