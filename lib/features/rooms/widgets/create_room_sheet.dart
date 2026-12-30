import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/room_model.dart';
import '../../../state/app_controller.dart';
import '../voice_room_screen.dart';

class CreateRoomSheet extends StatefulWidget {
  const CreateRoomSheet({super.key});

  @override
  State<CreateRoomSheet> createState() => _CreateRoomSheetState();
}

class _CreateRoomSheetState extends State<CreateRoomSheet> {
  final _titleController = TextEditingController();
  final _announcementController = TextEditingController();
  RoomCategory _category = RoomCategory.chat;
  String _coverEmoji = '🎙️';

  static const _emojis = ['🎙️', '🎤', '🎮', '☕', '🌙', '🔥', '🎧', '🎉'];

  @override
  void dispose() {
    _titleController.dispose();
    _announcementController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك اكتب اسم الغرفة أولاً')),
      );
      return;
    }

    final controller = AppScope.of(context);
    final room = controller.createRoom(
      title: title,
      category: _category,
      announcement: _announcementController.text,
      coverEmoji: _coverEmoji,
    );

    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(
      MaterialPageRoute(builder: (_) => VoiceRoomScreen(roomId: room.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        RoomCategory.values.where((c) => c != RoomCategory.all).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        14,
        18,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: fadeColor(Colors.white, 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '🎙️ إنشاء غرفة صوتية جديدة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              maxLength: 36,
              decoration: const InputDecoration(
                labelText: 'اسم الغرفة',
                hintText: 'مثال: سهرة سوالف وضحك ✨',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _announcementController,
              maxLines: 2,
              maxLength: 90,
              decoration: const InputDecoration(
                labelText: 'ترحيب أو قوانين الغرفة (اختياري)',
                hintText: 'أهلاً بالجميع! استمتعوا بالوقت...',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'اختر أيقونة الغرفة',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final emoji in _emojis)
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _coverEmoji = emoji),
                    child: Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _coverEmoji == emoji
                            ? fadeColor(AppColors.primary, 0.3)
                            : AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _coverEmoji == emoji
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 20)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'التصنيف',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cat in categories)
                  ChoiceChip(
                    label: Text('${cat.emoji} ${cat.label}'),
                    selected: _category == cat,
                    onSelected: (_) => setState(() => _category = cat),
                    selectedColor: fadeColor(AppColors.pink, 0.3),
                    backgroundColor: AppColors.card,
                    side: BorderSide(
                      color:
                          _category == cat ? AppColors.pink : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      color: _category == cat
                          ? Colors.white
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _submit,
                  child: const Text(
                    'افتح الغرفة الآن 🚀',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
