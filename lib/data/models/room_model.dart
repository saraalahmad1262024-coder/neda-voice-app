import 'package:flutter/material.dart';

enum RoomCategory {
  all('الكل', '🔥'),
  chat('سوالف', '💬'),
  singing('غناء', '🎤'),
  games('ألعاب', '🎮'),
  friends('تعارف', '🤝'),
  culture('ثقافة', '📚');

  final String label;
  final String emoji;
  const RoomCategory(this.label, this.emoji);
}

class SeatModel {
  final int index; // 0 = host, 1..8 = guest seats
  final String? userId;
  final bool isMuted;
  final bool isSpeaking;
  final bool isLocked;

  const SeatModel({
    required this.index,
    this.userId,
    this.isMuted = false,
    this.isSpeaking = false,
    this.isLocked = false,
  });

  bool get isEmpty => userId == null;

  SeatModel copyWith({
    String? userId,
    bool clearUser = false,
    bool? isMuted,
    bool? isSpeaking,
    bool? isLocked,
  }) {
    return SeatModel(
      index: index,
      userId: clearUser ? null : (userId ?? this.userId),
      isMuted: isMuted ?? this.isMuted,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isLocked: isLocked ?? this.isLocked,
    );
  }
}

enum RoomMessageType { chat, system, gift }

class RoomMessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final RoomMessageType type;
  final String? giftEmoji;
  final int? giftCount;
  final DateTime timestamp;

  const RoomMessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.type = RoomMessageType.chat,
    this.giftEmoji,
    this.giftCount,
    required this.timestamp,
  });
}

class GiftEventModel {
  final String id;
  final String senderName;
  final String receiverName;
  final String giftName;
  final String giftEmoji;
  final int count;
  final Color accentColor;

  const GiftEventModel({
    required this.id,
    required this.senderName,
    required this.receiverName,
    required this.giftName,
    required this.giftEmoji,
    required this.count,
    required this.accentColor,
  });
}

class RoomModel {
  final String id;
  final String title;
  final String announcement;
  final String hostId;
  final RoomCategory category;
  final String coverEmoji;
  final List<Color> gradientColors;
  final int listenersCount;
  final int roomLevel;
  final List<String> tags;
  final List<SeatModel> seats;
  final List<RoomMessageModel> messages;
  final bool isFeatured;

  const RoomModel({
    required this.id,
    required this.title,
    required this.announcement,
    required this.hostId,
    required this.category,
    required this.coverEmoji,
    required this.gradientColors,
    required this.listenersCount,
    this.roomLevel = 1,
    this.tags = const [],
    required this.seats,
    required this.messages,
    this.isFeatured = false,
  });

  int get occupiedSeats => seats.where((s) => !s.isEmpty).length;

  RoomModel copyWith({
    String? title,
    String? announcement,
    int? listenersCount,
    List<SeatModel>? seats,
    List<RoomMessageModel>? messages,
  }) {
    return RoomModel(
      id: id,
      title: title ?? this.title,
      announcement: announcement ?? this.announcement,
      hostId: hostId,
      category: category,
      coverEmoji: coverEmoji,
      gradientColors: gradientColors,
      listenersCount: listenersCount ?? this.listenersCount,
      roomLevel: roomLevel,
      tags: tags,
      seats: seats ?? this.seats,
      messages: messages ?? this.messages,
      isFeatured: isFeatured,
    );
  }
}
