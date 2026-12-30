import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar_with_frame.dart';
import '../../state/app_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _editProfileDialog(BuildContext context, AppController controller) {
    showDialog(
      context: context,
      builder: (_) => _EditProfileDialog(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final user = controller.currentUser;
    final equippedFrame = controller.frameById(user.equippedFrameId);
    final ownedFrames = controller.frames
        .where((f) => controller.isFrameOwned(f.id))
        .toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
          children: [
            // Hero card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2D1B69), Color(0xFF1A1433)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Spacer(),
                      IconButton(
                        tooltip: 'تعديل الملف',
                        icon: const Icon(Icons.edit_rounded),
                        onPressed: () =>
                            _editProfileDialog(context, controller),
                      ),
                    ],
                  ),
                  AvatarWithFrame(
                    emoji: user.emoji,
                    avatarColors: user.avatarColors,
                    size: 78,
                    frame: equippedFrame,
                    isSpeaking: true,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${user.countryFlag} ${user.name}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    user.handle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _PillTag(
                        label: 'Lv.${user.level}',
                        color: AppColors.cyan,
                      ),
                      _PillTag(
                        label: 'VIP ${user.vipLevel}',
                        color: AppColors.gold,
                      ),
                    ],
                  ),
                  if (user.bio.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      user.bio,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatBox(label: 'متابعون', value: '${user.followers}'),
                      _StatBox(label: 'أتابع', value: '${user.following}'),
                      _StatBox(
                        label: 'هدايا مستلمة',
                        value: '${user.giftsReceived}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Wallet cards
            Row(
              children: [
                Expanded(
                  child: _WalletCard(
                    emoji: '🪙',
                    title: 'العملات',
                    value: '${controller.coins}',
                    color: AppColors.gold,
                    onTap: () => controller.setNavIndex(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _WalletCard(
                    emoji: '💎',
                    title: 'الألماس',
                    value: '${controller.diamonds}',
                    color: AppColors.cyan,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'الألماس يُجمع من الهدايا المستلمة في الغرف!',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Owned frames bag
            Row(
              children: [
                const Text(
                  'حقيبة الإطارات',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => controller.setNavIndex(2),
                  child: const Text('زيارة المتجر'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 108,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ownedFrames.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final frame = ownedFrames[index];
                  final equipped = controller.isFrameEquipped(frame.id);
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => controller.equipFrame(frame.id),
                    child: Container(
                      width: 96,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: equipped
                              ? frame.gradientColors.first
                              : AppColors.border,
                          width: equipped ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AvatarWithFrame(
                            emoji: user.emoji,
                            avatarColors: user.avatarColors,
                            size: 40,
                            frame: frame,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            frame.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (equipped)
                            const Text(
                              'مجهّز',
                              style: TextStyle(
                                color: AppColors.green,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            // Info tiles
            Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.security_rounded,
                        color: AppColors.green),
                    title: const Text('وضع البيانات التجريبية'),
                    subtitle: const Text(
                      'جاهز للربط مع Firebase / Supabase و LiveKit',
                    ),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline_rounded,
                        color: AppColors.primary),
                    title: const Text('عن تطبيق نِدا (Neda)'),
                    subtitle: const Text('إصدار 1.0.0 — نسخة MVP مستوحاة من Yoki'),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillTag extends StatelessWidget {
  final String label;
  final Color color;

  const _PillTag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: fadeColor(color, 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fadeColor(color, 0.55)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

class _WalletCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _WalletCard({
    required this.emoji,
    required this.title,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: fadeColor(color, 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: fadeColor(color, 0.4)),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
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

class _EditProfileDialog extends StatefulWidget {
  final AppController controller;

  const _EditProfileDialog({required this.controller});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _bioCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.controller.currentUser.name);
    _bioCtrl = TextEditingController(text: widget.controller.currentUser.bio);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.bgSecondary,
      title: const Text(
        'تعديل الملف الشخصي',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'الاسم'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bioCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'النبذة التعريفية'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.controller.updateProfile(
              name: _nameCtrl.text,
              bio: _bioCtrl.text,
            );
            Navigator.pop(context);
          },
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
