import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../state/app_controller.dart';
import '../chats/chats_list_screen.dart';
import '../profile/profile_screen.dart';
import '../rooms/rooms_home_screen.dart';
import '../rooms/voice_room_screen.dart';
import '../store/store_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final activeRoom = controller.activeRoom;
    final unread = controller.totalUnreadMessages;

    const screens = [
      RoomsHomeScreen(),
      ChatsListScreen(),
      StoreScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: controller.navIndex,
            children: screens,
          ),
          if (activeRoom != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => VoiceRoomScreen(roomId: activeRoom.id),
                    ),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        activeRoom.gradientColors.first,
                        activeRoom.gradientColors.last,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: fadeColor(Colors.black, 0.45),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: fadeColor(Colors.black, 0.25),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          activeRoom.coverEmoji,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              activeRoom.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'اضغط للعودة إلى الغرفة • ${activeRoom.listenersCount} مستمع',
                              style: TextStyle(
                                color: fadeColor(Colors.white, 0.82),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'مغادرة الغرفة',
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: controller.leaveActiveRoom,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.bgSecondary,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 0.8),
          ),
        ),
        child: NavigationBar(
          backgroundColor: AppColors.bgSecondary,
          indicatorColor: fadeColor(AppColors.primary, 0.25),
          selectedIndex: controller.navIndex,
          onDestinationSelected: controller.setNavIndex,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.mic_none_rounded),
              selectedIcon: Icon(Icons.mic_rounded, color: AppColors.primary),
              label: 'الغرف',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(Icons.chat_bubble_outline_rounded),
              ),
              selectedIcon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(
                  Icons.chat_bubble_rounded,
                  color: AppColors.primary,
                ),
              ),
              label: 'الرسائل',
            ),
            const NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon:
                  Icon(Icons.storefront_rounded, color: AppColors.primary),
              label: 'المتجر',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon:
                  Icon(Icons.person_rounded, color: AppColors.primary),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }
}
