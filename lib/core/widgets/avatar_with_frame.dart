import 'package:flutter/material.dart';
import '../../data/models/store_model.dart';
import '../theme/app_theme.dart';

class AvatarWithFrame extends StatelessWidget {
  final String emoji;
  final List<Color> avatarColors;
  final double size;
  final AvatarFrameModel? frame;
  final bool isSpeaking;
  final bool isOnline;
  final bool showOnlineDot;

  const AvatarWithFrame({
    super.key,
    required this.emoji,
    required this.avatarColors,
    this.size = 56,
    this.frame,
    this.isSpeaking = false,
    this.isOnline = false,
    this.showOnlineDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final ringColors = frame?.gradientColors ??
        (isSpeaking
            ? const [AppColors.green, AppColors.cyan]
            : [fadeColor(Colors.white, 0.18), fadeColor(Colors.white, 0.08)]);

    final ringPadding = frame != null ? 3.2 : (isSpeaking ? 2.6 : 1.5);
    final outerSize = size + ringPadding * 2;

    return SizedBox(
      width: outerSize + (frame?.badgeText.isNotEmpty == true ? 4 : 0),
      height: outerSize + (frame?.badgeText.isNotEmpty == true ? 6 : 0),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (isSpeaking)
            Container(
              width: outerSize + 8,
              height: outerSize + 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: fadeColor(
                      frame != null ? ringColors.first : AppColors.green,
                      0.55,
                    ),
                    blurRadius: 14,
                    spreadRadius: 1.5,
                  ),
                ],
              ),
            ),
          Container(
            width: outerSize,
            height: outerSize,
            padding: EdgeInsets.all(ringPadding),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: ringColors,
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              boxShadow: frame != null
                  ? [
                      BoxShadow(
                        color: fadeColor(ringColors.first, 0.45),
                        blurRadius: 10,
                        spreadRadius: 0.5,
                      ),
                    ]
                  : null,
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: avatarColors,
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                border: Border.all(
                  color: AppColors.bg,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                emoji,
                style: TextStyle(fontSize: size * 0.46),
              ),
            ),
          ),
          if (showOnlineDot)
            Positioned(
              left: 2,
              bottom: 2,
              child: Container(
                width: size * 0.24,
                height: size * 0.24,
                decoration: BoxDecoration(
                  color: isOnline ? AppColors.green : AppColors.textMuted,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.bg, width: 2),
                ),
              ),
            ),
          if (frame != null && size >= 52)
            Positioned(
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: frame!.gradientColors),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.bg, width: 1.2),
                ),
                child: Text(
                  frame!.badgeText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
