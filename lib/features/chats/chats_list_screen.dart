import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar_with_frame.dart';
import '../../state/app_controller.dart';
import 'private_chat_screen.dart';

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen> {
  String _search = '';

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
    return 'منذ ${diff.inDays} ي';
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final query = _search.trim().toLowerCase();

    final onlineUsers = controller.users
        .where((u) => u.id != controller.currentUser.id && u.isOnline)
        .toList();

    final convos = controller.conversations.where((c) {
      if (query.isEmpty) return true;
      final peer = controller.userById(c.peerId);
      if (peer == null) return false;
      return peer.name.toLowerCase().contains(query) ||
          (c.lastMessage?.text.toLowerCase().contains(query) ?? false);
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  const Text(
                    '💬 الرسائل الخاصة',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                  ),
                  const Spacer(),
                  if (controller.totalUnreadMessages > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: fadeColor(AppColors.pink, 0.2),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.pink),
                      ),
                      child: Text(
                        '${controller.totalUnreadMessages} غير مقروءة',
                        style: const TextStyle(
                          color: AppColors.pink,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (val) => setState(() => _search = val),
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                  ),
                  hintText: 'ابحث في المحادثات...',
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Text(
                'متصلون الآن',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(
              height: 86,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: onlineUsers.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final user = onlineUsers[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PrivateChatScreen(peerId: user.id),
                        ),
                      );
                    },
                    child: SizedBox(
                      width: 62,
                      child: Column(
                        children: [
                          AvatarWithFrame(
                            emoji: user.emoji,
                            avatarColors: user.avatarColors,
                            size: 48,
                            frame: controller.frameById(user.equippedFrameId),
                            isOnline: user.isOnline,
                            showOnlineDot: true,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.name.split(' ').first,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 12),
            Expanded(
              child: convos.isEmpty
                  ? const Center(
                      child: Text(
                        'لا توجد محادثات مطابقة',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                      itemCount: convos.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        final convo = convos[index];
                        final peer = controller.userById(convo.peerId);
                        if (peer == null) return const SizedBox.shrink();
                        final last = convo.lastMessage;
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          tileColor: convo.unreadCount > 0
                              ? fadeColor(AppColors.primary, 0.1)
                              : Colors.transparent,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    PrivateChatScreen(peerId: peer.id),
                              ),
                            );
                          },
                          leading: AvatarWithFrame(
                            emoji: peer.emoji,
                            avatarColors: peer.avatarColors,
                            size: 48,
                            frame: controller.frameById(peer.equippedFrameId),
                            isOnline: peer.isOnline,
                            showOnlineDot: true,
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${peer.countryFlag} ${peer.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14.5,
                                  ),
                                ),
                              ),
                              if (peer.vipLevel > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.goldGradient,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'VIP${peer.vipLevel}',
                                    style: const TextStyle(
                                      color: AppColors.bg,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              last == null
                                  ? 'ابدأ المحادثة الآن 👋'
                                  : (last.isGift
                                      ? '${last.giftEmoji ?? '🎁'} ${last.text}'
                                      : last.text),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: convo.unreadCount > 0
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (last != null)
                                Text(
                                  _formatTime(last.timestamp),
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                              const SizedBox(height: 5),
                              if (convo.unreadCount > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.pink,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${convo.unreadCount}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
