class PrivateMessageModel {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final bool isGift;
  final String? giftEmoji;

  const PrivateMessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.isGift = false,
    this.giftEmoji,
  });
}

class PrivateConversationModel {
  final String peerId;
  final List<PrivateMessageModel> messages;
  final int unreadCount;

  const PrivateConversationModel({
    required this.peerId,
    required this.messages,
    this.unreadCount = 0,
  });

  PrivateMessageModel? get lastMessage =>
      messages.isEmpty ? null : messages.last;

  PrivateConversationModel copyWith({
    List<PrivateMessageModel>? messages,
    int? unreadCount,
  }) {
    return PrivateConversationModel(
      peerId: peerId,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
