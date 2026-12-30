import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar_with_frame.dart';
import '../../core/widgets/coin_badge.dart';
import '../../data/models/store_model.dart';
import '../../state/app_controller.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Row(
                  children: [
                    const Text(
                      '🛍️ المتجر والهدايا',
                      style:
                          TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                    ),
                    const Spacer(),
                    CoinBadge(coins: controller.coins),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.bgSecondary,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: TabBar(
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.textSecondary,
                  labelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                  tabs: const [
                    Tab(text: 'الإطارات'),
                    Tab(text: 'الهدايا'),
                    Tab(text: 'شحن العملات'),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Expanded(
                child: TabBarView(
                  children: [
                    _FramesTab(),
                    _GiftsTab(),
                    _CoinsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FramesTab extends StatelessWidget {
  const _FramesTab();

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final user = controller.currentUser;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
      itemCount: controller.frames.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final frame = controller.frames[index];
        final owned = controller.isFrameOwned(frame.id);
        final equipped = controller.isFrameEquipped(frame.id);

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: equipped ? frame.gradientColors.first : AppColors.border,
              width: equipped ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              AvatarWithFrame(
                emoji: user.emoji,
                avatarColors: user.avatarColors,
                size: 56,
                frame: frame,
                isSpeaking: frame.isAnimated,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            frame.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (frame.isAnimated) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: fadeColor(AppColors.cyan, 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'متوهج',
                              style: TextStyle(
                                color: AppColors.cyan,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      frame.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (!owned)
                          Text(
                            '🪙 ${frame.price}',
                            style: const TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          )
                        else
                          Text(
                            equipped ? 'مجهّز حالياً ✓' : 'مملوك في حقيبتك',
                            style: TextStyle(
                              color: equipped
                                  ? AppColors.green
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        const Spacer(),
                        if (equipped)
                          OutlinedButton(
                            onPressed: controller.unequipFrame,
                            child: const Text('إزالة'),
                          )
                        else if (owned)
                          ElevatedButton(
                            onPressed: () {
                              controller.equipFrame(frame.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'تم تجهيز إطار "${frame.name}" بنجاح ✨',
                                  ),
                                ),
                              );
                            },
                            child: const Text('تجهيز'),
                          )
                        else
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.pink,
                            ),
                            onPressed: () {
                              final ok = controller.buyFrame(frame);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'مبروك! تم شراء وتجهيز "${frame.name}" 🎉'
                                        : 'رصيد العملات غير كافٍ — اشحن من تبويب العملات!',
                                  ),
                                ),
                              );
                            },
                            child: const Text('شراء'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GiftsTab extends StatelessWidget {
  const _GiftsTab();

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
      itemCount: controller.gifts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) {
        final gift = controller.gifts[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: fadeColor(gift.accentColor, 0.45)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(gift.emoji, style: const TextStyle(fontSize: 42)),
              const SizedBox(height: 8),
              Text(
                gift.name,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                gift.effectLabel.isEmpty ? gift.category : gift.effectLabel,
                style: TextStyle(
                  color: gift.accentColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: fadeColor(AppColors.gold, 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '🪙 ${gift.price}',
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CoinsTab extends StatelessWidget {
  const _CoinsTab();

  void _topUp(BuildContext context, CoinPackageModel pkg) {
    final controller = AppScope.of(context);
    controller.topUpCoins(pkg);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم شحن +${pkg.totalCoins} عملة تجريبياً بنجاح! 🪙',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              const Text('🪙', style: TextStyle(fontSize: 38)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'رصيدك الحالي',
                    style: TextStyle(
                      color: AppColors.bg,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${controller.coins} عملة',
                    style: const TextStyle(
                      color: AppColors.bg,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: fadeColor(AppColors.bg, 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'وضع تجريبي',
                  style: TextStyle(
                    color: AppColors.bg,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final pkg in controller.coinPackages)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: pkg.isPopular ? AppColors.gold : AppColors.border,
                width: pkg.isPopular ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                const Text('💰', style: TextStyle(fontSize: 30)),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${pkg.coins} عملة',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (pkg.isPopular) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'الأكثر طلباً',
                              style: TextStyle(
                                color: AppColors.bg,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '+${pkg.bonus} هدية مجانية',
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        pkg.isPopular ? AppColors.gold : AppColors.primary,
                    foregroundColor:
                        pkg.isPopular ? AppColors.bg : Colors.white,
                  ),
                  onPressed: () => _topUp(context, pkg),
                  child: Text(
                    pkg.priceLabel,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
