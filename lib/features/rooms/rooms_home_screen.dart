import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar_with_frame.dart';
import '../../core/widgets/coin_badge.dart';
import '../../data/models/room_model.dart';
import '../../state/app_controller.dart';
import 'voice_room_screen.dart';
import 'widgets/create_room_sheet.dart';

class RoomsHomeScreen extends StatelessWidget {
  const RoomsHomeScreen({super.key});

  void _openRoom(BuildContext context, RoomModel room) {
    final controller = AppScope.of(context);
    controller.joinRoom(room.id);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => VoiceRoomScreen(roomId: room.id)),
    );
  }

  void _openCreateRoom(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const CreateRoomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final rooms = controller.filteredRooms;
    final featured = controller.rooms.where((r) => r.isFeatured).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '🎙️',
                        style: TextStyle(fontSize: 20),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'نِدا • الغرف الصوتية',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'حفلات مباشرة، سوالف، وهدايا',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    CoinBadge(
                      coins: controller.coins,
                      onTap: () => controller.setNavIndex(2),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: controller.setRoomSearchQuery,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: AppColors.textMuted,
                    ),
                    hintText: 'ابحث عن غرفة أو مضيف أو تصنيف...',
                  ),
                ),
              ),
            ),
            if (featured.isNotEmpty &&
                controller.roomSearchQuery.trim().isEmpty &&
                controller.selectedCategory == RoomCategory.all)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 126,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    scrollDirection: Axis.horizontal,
                    itemCount: featured.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final room = featured[index];
                      return _FeaturedBannerCard(
                        room: room,
                        onTap: () => _openRoom(context, room),
                      );
                    },
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 54,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  scrollDirection: Axis.horizontal,
                  itemCount: RoomCategory.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = RoomCategory.values[index];
                    final selected = controller.selectedCategory == category;
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => controller.selectCategory(category),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          gradient: selected ? AppColors.brandGradient : null,
                          color: selected ? null : AppColors.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? Colors.transparent
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          '${category.emoji} ${category.label}',
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (rooms.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🔍', style: TextStyle(fontSize: 44)),
                      SizedBox(height: 8),
                      Text(
                        'لا توجد غرف مطابقة لبحثك حالياً',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final room = rooms[index];
                      return _RoomGridCard(
                        room: room,
                        onTap: () => _openRoom(context, room),
                      );
                    },
                    childCount: rooms.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.84,
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: controller.activeRoom != null ? 64 : 0,
        ),
        child: FloatingActionButton.extended(
          onPressed: () => _openCreateRoom(context),
          backgroundColor: AppColors.pink,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'إنشاء غرفة',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

class _FeaturedBannerCard extends StatelessWidget {
  final RoomModel room;
  final VoidCallback onTap;

  const _FeaturedBannerCard({required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 272,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: room.gradientColors,
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: fadeColor(room.gradientColors.first, 0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: fadeColor(Colors.black, 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '🔥 رائج الآن',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '🎧 ${room.listenersCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              '${room.coverEmoji} ${room.title}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              room.announcement,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fadeColor(Colors.white, 0.85),
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomGridCard extends StatelessWidget {
  final RoomModel room;
  final VoidCallback onTap;

  const _RoomGridCard({required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final host = controller.userById(room.hostId);
    final hostFrame = controller.frameById(host?.equippedFrameId);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: room.gradientColors,
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(19)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: fadeColor(Colors.black, 0.32),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            room.category.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: fadeColor(Colors.black, 0.32),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '🎧 ${room.listenersCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Center(
                      child: host != null
                          ? AvatarWithFrame(
                              emoji: host.emoji,
                              avatarColors: host.avatarColors,
                              size: 46,
                              frame: hostFrame,
                              isSpeaking: true,
                            )
                          : Text(
                              room.coverEmoji,
                              style: const TextStyle(fontSize: 38),
                            ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          host != null
                              ? '${host.countryFlag} ${host.name.split(' ').first}'
                              : 'مضيف الغرفة',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Text(
                        '${room.occupiedSeats}/9 🎙️',
                        style: const TextStyle(
                          color: AppColors.cyan,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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
