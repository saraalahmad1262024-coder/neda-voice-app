import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar_with_frame.dart';
import '../../core/widgets/coin_badge.dart';
import '../../data/models/room_model.dart';
import '../../data/models/user_model.dart';
import '../../state/app_controller.dart';
import '../chats/private_chat_screen.dart';
import 'widgets/gift_banner_overlay.dart';
import 'widgets/gift_sheet.dart';
import 'widgets/seat_widget.dart';

class VoiceRoomScreen extends StatefulWidget {
  final String roomId;

  const VoiceRoomScreen({super.key, required this.roomId});

  @override
  State<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends State<VoiceRoomScreen> {
  final _messageController = TextEditingController();
  final _chatScrollController = ScrollController();
  int _lastMessageCount = 0;

  @override
  void dispose() {
    _messageController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(AppController controller) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    controller.sendRoomMessage(widget.roomId, text);
    _messageController.clear();
  }

  void _openGiftSheet(
    BuildContext context,
    AppController controller,
    RoomModel room, {
    String? initialRecipientId,
  }) {
    final seatedUsers = <UserModel>[];
    for (final seat in room.seats) {
      if (seat.userId != null) {
        final u = controller.userById(seat.userId!);
        if (u != null && !seatedUsers.any((e) => e.id == u.id)) {
          seatedUsers.add(u);
        }
      }
    }
    if (seatedUsers.isEmpty) {
      final host = controller.userById(room.hostId);
      if (host != null) seatedUsers.add(host);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => GiftSheet(
        recipients: seatedUsers,
        initialRecipientId: initialRecipientId ?? room.hostId,
        onSend: (gift, recipientId, count) {
          final ok = controller.sendGiftInRoom(
            roomId: room.id,
            gift: gift,
            receiverId: recipientId,
            count: count,
          );
          if (!ok && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('رصيد العملات غير كافٍ — اشحن من المتجر!'),
              ),
            );
          }
        },
      ),
    );
  }

  void _onSeatTap(
    BuildContext context,
    AppController controller,
    RoomModel room,
    SeatModel seat,
  ) {
    if (seat.isEmpty) {
      final error = controller.takeSeat(room.id, seat.index);
      if (error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      }
      return;
    }

    final user = controller.userById(seat.userId!);
    if (user == null) return;
    final isMe = user.id == controller.currentUser.id;
    final frame = controller.frameById(user.equippedFrameId);

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AvatarWithFrame(
                emoji: user.emoji,
                avatarColors: user.avatarColors,
                size: 68,
                frame: frame,
                isSpeaking: seat.isSpeaking && !seat.isMuted,
              ),
              const SizedBox(height: 10),
              Text(
                '${user.countryFlag} ${user.name}',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              Text(
                'المستوى ${user.level} • VIP ${user.vipLevel}',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (user.bio.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  user.bio,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              if (isMe)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          controller.toggleMyMute(room.id);
                          Navigator.pop(sheetContext);
                        },
                        icon: Icon(
                          seat.isMuted
                              ? Icons.mic_rounded
                              : Icons.mic_off_rounded,
                        ),
                        label: Text(seat.isMuted ? 'تشغيل المايك' : 'كتم المايك'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.danger,
                        ),
                        onPressed: () {
                          controller.leaveSeat(room.id);
                          Navigator.pop(sheetContext);
                        },
                        icon: const Icon(Icons.arrow_downward_rounded),
                        label: const Text('النزول من المايك'),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  PrivateChatScreen(peerId: user.id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        label: const Text('دردشة خاصة'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.pink,
                        ),
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _openGiftSheet(
                            context,
                            controller,
                            room,
                            initialRecipientId: user.id,
                          );
                        },
                        icon: const Icon(Icons.card_giftcard_rounded),
                        label: const Text('إرسال هدية'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final room = controller.roomById(widget.roomId);

    if (room == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('الغرفة')),
        body: const Center(child: Text('تم إغلاق هذه الغرفة')),
      );
    }

    if (room.messages.length != _lastMessageCount) {
      _lastMessageCount = room.messages.length;
      _scrollToBottom();
    }

    final hostSeat = room.seats.first;
    final hostUser =
        hostSeat.userId != null ? controller.userById(hostSeat.userId!) : null;
    final guestSeats = room.seats.skip(1).toList();
    final mySeatIndex = controller.currentUserSeatIndex(room.id);
    final isMuted = mySeatIndex != null && room.seats[mySeatIndex].isMuted;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              room.gradientColors.first,
              AppColors.bgSecondary,
              AppColors.bg,
            ],
            stops: const [0.0, 0.42, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: fadeColor(Colors.black, 0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        room.coverEmoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            room.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                'Lv.${room.roomLevel}',
                                style: const TextStyle(
                                  color: AppColors.gold,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '🎧 ${room.listenersCount}',
                                style: TextStyle(
                                  color: fadeColor(Colors.white, 0.8),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    CoinBadge(
                      coins: controller.coins,
                      compact: true,
                      onTap: () {
                        Navigator.of(context).pop();
                        controller.setNavIndex(2);
                      },
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'تصغير الغرفة',
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 34, minHeight: 34),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    ),
                    IconButton(
                      tooltip: 'مغادرة',
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 34, minHeight: 34),
                      onPressed: () {
                        controller.leaveActiveRoom();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.exit_to_app_rounded),
                    ),
                  ],
                ),
              ),
              // Announcement pill
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: fadeColor(Colors.black, 0.25),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: fadeColor(Colors.white, 0.12)),
                ),
                child: Row(
                  children: [
                    const Text('📢', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        room.announcement,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: fadeColor(Colors.white, 0.86),
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Host seat
              SeatWidget(
                seat: hostSeat,
                user: hostUser,
                frame: controller.frameById(hostUser?.equippedFrameId),
                isHost: true,
                isCurrentUser: hostUser?.id == controller.currentUser.id,
                onTap: () => _onSeatTap(context, controller, room, hostSeat),
              ),
              const SizedBox(height: 14),
              // 8 Guest seats (4 x 2)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: guestSeats.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 4,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (context, index) {
                    final seat = guestSeats[index];
                    final user = seat.userId != null
                        ? controller.userById(seat.userId!)
                        : null;
                    return SeatWidget(
                      seat: seat,
                      user: user,
                      frame: controller.frameById(user?.equippedFrameId),
                      isCurrentUser: user?.id == controller.currentUser.id,
                      onTap: () => _onSeatTap(context, controller, room, seat),
                      onLongPress: room.hostId == controller.currentUser.id &&
                              seat.isEmpty
                          ? () => controller.toggleSeatLock(room.id, seat.index)
                          : null,
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              // Gift animation overlay
              Align(
                alignment: Alignment.centerRight,
                child: GiftBannerOverlay(event: controller.latestGiftEvent),
              ),
              // Live room chat feed
              Expanded(
                child: ListView.builder(
                  controller: _chatScrollController,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  itemCount: room.messages.length,
                  itemBuilder: (context, index) {
                    final msg = room.messages[index];
                    return _RoomChatBubble(message: msg);
                  },
                ),
              ),
              // Bottom action bar
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                decoration: BoxDecoration(
                  color: fadeColor(AppColors.bg, 0.88),
                  border: const Border(
                    top: BorderSide(color: AppColors.border, width: 0.8),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: TextField(
                          controller: _messageController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(controller),
                          decoration: InputDecoration(
                            hintText: 'قل مرحباً للجميع...',
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 14),
                            suffixIcon: IconButton(
                              icon: const Icon(
                                Icons.send_rounded,
                                size: 19,
                                color: AppColors.primary,
                              ),
                              onPressed: () => _sendMessage(controller),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (mySeatIndex != null)
                      _CircleActionButton(
                        icon: isMuted
                            ? Icons.mic_off_rounded
                            : Icons.mic_rounded,
                        color: isMuted ? AppColors.danger : AppColors.green,
                        onTap: () => controller.toggleMyMute(room.id),
                      )
                    else
                      _CircleActionButton(
                        icon: Icons.mic_none_rounded,
                        color: AppColors.primary,
                        onTap: () {
                          final open = room.seats.indexWhere(
                            (s) => s.isEmpty && !s.isLocked,
                          );
                          if (open == -1) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('لا توجد مقاعد فارغة حالياً'),
                              ),
                            );
                          } else {
                            controller.takeSeat(room.id, open);
                          }
                        },
                      ),
                    const SizedBox(width: 8),
                    _CircleActionButton(
                      icon: Icons.card_giftcard_rounded,
                      color: AppColors.pink,
                      gradient: AppColors.brandGradient,
                      onTap: () => _openGiftSheet(context, controller, room),
                    ),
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

class _RoomChatBubble extends StatelessWidget {
  final RoomMessageModel message;

  const _RoomChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    if (message.type == RoomMessageType.system) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: fadeColor(AppColors.cyan, 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          message.text,
          style: const TextStyle(
            color: AppColors.cyan,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    if (message.type == RoomMessageType.gift) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: fadeColor(AppColors.pink, 0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fadeColor(AppColors.pink, 0.45)),
        ),
        child: Text(
          '${message.giftEmoji ?? '🎁'} ${message.senderName} ${message.text} ×${message.giftCount ?? 1}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: fadeColor(Colors.black, 0.34),
            borderRadius: BorderRadius.circular(14),
          ),
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${message.senderName}: ',
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextSpan(
                  text: message.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Gradient? gradient;
  final VoidCallback onTap;

  const _CircleActionButton({
    required this.icon,
    required this.color,
    this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          gradient: gradient,
          color: gradient == null ? fadeColor(color, 0.22) : null,
          shape: BoxShape.circle,
          border: gradient == null ? Border.all(color: color) : null,
        ),
        child: Icon(icon, color: Colors.white, size: 21),
      ),
    );
  }
}
