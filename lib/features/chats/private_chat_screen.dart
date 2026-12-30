import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar_with_frame.dart';
import '../../data/models/chat_model.dart';
import '../../data/models/user_model.dart';
import '../../state/app_controller.dart';
import '../rooms/widgets/gift_sheet.dart';

class PrivateChatScreen extends StatefulWidget {
  final String peerId;

  const PrivateChatScreen({super.key, required this.peerId});

  @override
  State<PrivateChatScreen> createState() => _PrivateChatScreenState();
}

class _PrivateChatScreenState extends State<PrivateChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppScope.of(context).markConversationRead(widget.peerId);
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendText(AppController controller) {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    controller.sendPrivateMessage(widget.peerId, text);
    _inputController.clear();
  }

  void _openGiftSheet(
    BuildContext context,
    AppController controller,
    UserModel peer,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => GiftSheet(
        recipients: [peer],
        initialRecipientId: peer.id,
        showQuantityPicker: false,
        onSend: (gift, _, __) {
          final ok = controller.sendGiftInChat(peerId: peer.id, gift: gift);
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

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final peer = controller.userById(widget.peerId);
    if (peer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('محادثة')),
        body: const Center(child: Text('المستخدم غير متوفر')),
      );
    }

    final convo = controller.conversationForPeer(peer.id);
    if (convo.messages.length != _lastCount) {
      _lastCount = convo.messages.length;
      _scrollToBottom();
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bgSecondary,
        titleSpacing: 0,
        title: Row(
          children: [
            AvatarWithFrame(
              emoji: peer.emoji,
              avatarColors: peer.avatarColors,
              size: 38,
              frame: controller.frameById(peer.equippedFrameId),
              isOnline: peer.isOnline,
              showOnlineDot: true,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${peer.countryFlag} ${peer.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    peer.isOnline ? 'متصل الآن' : 'غير متصل حالياً',
                    style: TextStyle(
                      color: peer.isOnline
                          ? AppColors.green
                          : AppColors.textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'مكالمة صوتية (تجريبي)',
            icon: const Icon(Icons.call_rounded, color: AppColors.cyan),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'مكالمة صوتية تجريبية مع ${peer.name} (تحتاج WebRTC/Agora في النسخة الفعلية)',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: convo.messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(peer.emoji, style: const TextStyle(fontSize: 48)),
                        const SizedBox(height: 8),
                        Text(
                          'ابدأ الكلام مع ${peer.name.split(' ').first}!',
                          style:
                              const TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    itemCount: convo.messages.length,
                    itemBuilder: (context, index) {
                      final msg = convo.messages[index];
                      final isMe = msg.senderId == controller.currentUser.id;
                      return _MessageBubble(message: msg, isMe: isMe);
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: const BoxDecoration(
                color: AppColors.bgSecondary,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 0.8),
                ),
              ),
              child: Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => _openGiftSheet(context, controller, peer),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        controller: _inputController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendText(controller),
                        decoration: const InputDecoration(
                          hintText: 'اكتب رسالتك...',
                          contentPadding: EdgeInsets.symmetric(horizontal: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.send_rounded, size: 20),
                    onPressed: () => _sendText(controller),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final PrivateMessageModel message;
  final bool isMe;

  const _MessageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final alignment = isMe ? Alignment.centerRight : Alignment.centerLeft;

    if (message.isGift) {
      return Align(
        alignment: alignment,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                fadeColor(AppColors.pink, 0.35),
                fadeColor(AppColors.primary, 0.35),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: fadeColor(AppColors.pink, 0.7)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message.giftEmoji ?? '🎁',
                  style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  message.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Align(
      alignment: alignment,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.74,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: isMe ? AppColors.brandGradient : null,
          color: isMe ? null : AppColors.cardElevated,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
        ),
        child: Text(
          message.text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            height: 1.35,
          ),
        ),
      ),
    );
  }
}
