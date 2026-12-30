import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/room_model.dart';

class GiftBannerOverlay extends StatelessWidget {
  final GiftEventModel? event;

  const GiftBannerOverlay({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 360),
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(1.0, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutBack));
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: event == null
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey(event!.id),
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    fadeColor(event!.accentColor, 0.85),
                    fadeColor(AppColors.bg, 0.92),
                  ],
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: fadeColor(event!.accentColor, 0.9)),
                boxShadow: [
                  BoxShadow(
                    color: fadeColor(event!.accentColor, 0.45),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(event!.giftEmoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          event!.senderName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'أرسل ${event!.giftName} إلى ${event!.receiverName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: fadeColor(Colors.white, 0.9),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'x${event!.count}',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
