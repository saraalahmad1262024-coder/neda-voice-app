import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/avatar_with_frame.dart';
import '../../../data/models/room_model.dart';
import '../../../data/models/store_model.dart';
import '../../../data/models/user_model.dart';

class SeatWidget extends StatelessWidget {
  final SeatModel seat;
  final UserModel? user;
  final AvatarFrameModel? frame;
  final bool isHost;
  final bool isCurrentUser;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const SeatWidget({
    super.key,
    required this.seat,
    required this.user,
    required this.frame,
    this.isHost = false,
    this.isCurrentUser = false,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final avatarSize = isHost ? 66.0 : 50.0;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (user != null)
                AvatarWithFrame(
                  emoji: user!.emoji,
                  avatarColors: user!.avatarColors,
                  size: avatarSize,
                  frame: frame,
                  isSpeaking: seat.isSpeaking && !seat.isMuted,
                )
              else
                Container(
                  width: avatarSize + 6,
                  height: avatarSize + 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fadeColor(Colors.white, 0.08),
                    border: Border.all(
                      color: seat.isLocked
                          ? fadeColor(AppColors.gold, 0.55)
                          : fadeColor(Colors.white, 0.22),
                      width: 1.4,
                    ),
                  ),
                  child: Icon(
                    seat.isLocked
                        ? Icons.lock_rounded
                        : Icons.mic_none_rounded,
                    color: seat.isLocked
                        ? AppColors.gold
                        : fadeColor(Colors.white, 0.65),
                    size: isHost ? 28 : 22,
                  ),
                ),
              if (isHost)
                Positioned(
                  top: -9,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: fadeColor(AppColors.gold, 0.45),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Text(
                      '👑 مضيف',
                      style: TextStyle(
                        color: AppColors.bg,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              if (user != null && seat.isMuted)
                Positioned(
                  right: -2,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3.5),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.bg, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.mic_off_rounded,
                      color: Colors.white,
                      size: 11,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          SizedBox(
            width: isHost ? 110 : 72,
            child: Text(
              user != null
                  ? (isCurrentUser ? 'أنت' : user!.name.split(' ').first)
                  : (seat.isLocked ? 'مغلق' : '${seat.index + 1}'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: user != null
                    ? (isCurrentUser ? AppColors.cyan : Colors.white)
                    : fadeColor(Colors.white, 0.6),
                fontSize: isHost ? 12.5 : 11,
                fontWeight: user != null ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
