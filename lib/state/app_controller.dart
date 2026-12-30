import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../data/mock/mock_data.dart';
import '../data/models/chat_model.dart';
import '../data/models/room_model.dart';
import '../data/models/store_model.dart';
import '../data/models/user_model.dart';

class AppController extends ChangeNotifier {
  final bool enableDemoTimers;
  final Random _random = Random();

  UserModel _currentUser;
  int _coins;
  int _diamonds;
  final Set<String> _ownedFrameIds;
  final List<UserModel> _users;
  final List<RoomModel> _rooms;
  final List<PrivateConversationModel> _conversations;
  final List<GiftModel> gifts;
  final List<AvatarFrameModel> frames;
  final List<CoinPackageModel> coinPackages;

  RoomCategory _selectedCategory = RoomCategory.all;
  String _roomSearchQuery = '';
  String? _activeRoomId;
  GiftEventModel? _latestGiftEvent;
  int _navIndex = 0;

  Timer? _speakingTimer;
  Timer? _giftBannerTimer;
  final List<Timer> _replyTimers = [];
  int _idCounter = 1000;

  AppController({this.enableDemoTimers = true})
      : _currentUser = MockData.currentUser,
        _coins = 2500,
        _diamonds = 340,
        _ownedFrameIds = {'frame_neon'},
        _users = List<UserModel>.from(MockData.users),
        _rooms = MockData.createInitialRooms(),
        _conversations = MockData.createInitialConversations(),
        gifts = MockData.gifts,
        frames = MockData.frames,
        coinPackages = MockData.coinPackages {
    if (enableDemoTimers) {
      _startSpeakingSimulation();
    }
  }

  // --- Getters ---
  UserModel get currentUser => _currentUser;
  int get coins => _coins;
  int get diamonds => _diamonds;
  Set<String> get ownedFrameIds => Set.unmodifiable(_ownedFrameIds);
  List<UserModel> get users => List.unmodifiable(_users);
  List<RoomModel> get rooms => List.unmodifiable(_rooms);
  List<PrivateConversationModel> get conversations =>
      List.unmodifiable(_conversations);
  RoomCategory get selectedCategory => _selectedCategory;
  String get roomSearchQuery => _roomSearchQuery;
  String? get activeRoomId => _activeRoomId;
  GiftEventModel? get latestGiftEvent => _latestGiftEvent;
  int get navIndex => _navIndex;

  int get totalUnreadMessages =>
      _conversations.fold<int>(0, (sum, c) => sum + c.unreadCount);

  RoomModel? get activeRoom {
    if (_activeRoomId == null) return null;
    for (final room in _rooms) {
      if (room.id == _activeRoomId) return room;
    }
    return null;
  }

  List<RoomModel> get filteredRooms {
    final query = _roomSearchQuery.trim().toLowerCase();
    return _rooms.where((room) {
      final matchesCategory = _selectedCategory == RoomCategory.all ||
          room.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          room.title.toLowerCase().contains(query) ||
          room.tags.any((t) => t.toLowerCase().contains(query)) ||
          (userById(room.hostId)?.name.toLowerCase().contains(query) ?? false);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  UserModel? userById(String id) {
    if (id == _currentUser.id) return _currentUser;
    for (final u in _users) {
      if (u.id == id) return u;
    }
    return null;
  }

  AvatarFrameModel? frameById(String? id) {
    if (id == null) return null;
    for (final f in frames) {
      if (f.id == id) return f;
    }
    return null;
  }

  RoomModel? roomById(String id) {
    for (final r in _rooms) {
      if (r.id == id) return r;
    }
    return null;
  }

  bool isFrameOwned(String frameId) => _ownedFrameIds.contains(frameId);

  bool isFrameEquipped(String frameId) =>
      _currentUser.equippedFrameId == frameId;

  int? currentUserSeatIndex(String roomId) {
    final room = roomById(roomId);
    if (room == null) return null;
    for (final seat in room.seats) {
      if (seat.userId == _currentUser.id) return seat.index;
    }
    return null;
  }

  // --- Navigation & Filters ---
  void setNavIndex(int index) {
    if (_navIndex == index) return;
    _navIndex = index;
    notifyListeners();
  }

  void selectCategory(RoomCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setRoomSearchQuery(String query) {
    if (_roomSearchQuery == query) return;
    _roomSearchQuery = query;
    notifyListeners();
  }

  // --- Rooms ---
  void joinRoom(String roomId) {
    final index = _rooms.indexWhere((r) => r.id == roomId);
    if (index == -1) return;

    if (_activeRoomId != null && _activeRoomId != roomId) {
      _removeCurrentUserFromRoom(_activeRoomId!);
    }

    final room = _rooms[index];
    final alreadyJoined = _activeRoomId == roomId;
    _activeRoomId = roomId;

    if (!alreadyJoined) {
      final updatedMessages = [
        ...room.messages,
        RoomMessageModel(
          id: _nextId('sys'),
          senderId: 'system',
          senderName: 'النظام',
          text: 'انضم ${_currentUser.name} إلى الغرفة 🎉',
          type: RoomMessageType.system,
          timestamp: DateTime.now(),
        ),
      ];
      _rooms[index] = room.copyWith(
        listenersCount: room.listenersCount + 1,
        messages: updatedMessages,
      );
    }
    notifyListeners();
  }

  void leaveActiveRoom() {
    if (_activeRoomId == null) return;
    final roomId = _activeRoomId!;
    _removeCurrentUserFromRoom(roomId);
    _activeRoomId = null;
    _latestGiftEvent = null;
    notifyListeners();
  }

  void _removeCurrentUserFromRoom(String roomId) {
    final index = _rooms.indexWhere((r) => r.id == roomId);
    if (index == -1) return;
    final room = _rooms[index];
    final updatedSeats = room.seats.map((s) {
      if (s.userId == _currentUser.id) {
        return s.copyWith(clearUser: true, isMuted: false, isSpeaking: false);
      }
      return s;
    }).toList();
    _rooms[index] = room.copyWith(
      seats: updatedSeats,
      listenersCount: max(1, room.listenersCount - 1),
    );
  }

  RoomModel createRoom({
    required String title,
    required RoomCategory category,
    required String announcement,
    required String coverEmoji,
  }) {
    final gradients = <List<Color>>[
      const [Color(0xFF4C1D95), Color(0xFFEC4899)],
      const [Color(0xFF0E7490), Color(0xFF4338CA)],
      const [Color(0xFF9A3412), Color(0xFFBE185D)],
      const [Color(0xFF065F46), Color(0xFF312E81)],
    ];
    final chosenGradient = gradients[_rooms.length % gradients.length];

    final newRoom = RoomModel(
      id: _nextId('room'),
      title: title.trim(),
      announcement: announcement.trim().isEmpty
          ? 'أهلاً بالجميع في غرفتي الجديدة!'
          : announcement.trim(),
      hostId: _currentUser.id,
      category: category == RoomCategory.all ? RoomCategory.chat : category,
      coverEmoji: coverEmoji,
      gradientColors: chosenGradient,
      listenersCount: 1,
      roomLevel: 1,
      tags: [
        category == RoomCategory.all ? 'سوالف' : category.label,
        'جديدة',
      ],
      seats: [
        SeatModel(
          index: 0,
          userId: _currentUser.id,
          isSpeaking: true,
          isMuted: false,
        ),
        for (var i = 1; i < 9; i++) SeatModel(index: i),
      ],
      messages: [
        RoomMessageModel(
          id: _nextId('sys'),
          senderId: 'system',
          senderName: 'النظام',
          text: 'تم إنشاء الغرفة بنجاح! شارك الرابط لدعوة أصدقائك.',
          type: RoomMessageType.system,
          timestamp: DateTime.now(),
        ),
      ],
    );

    _rooms.insert(0, newRoom);
    _activeRoomId = newRoom.id;
    notifyListeners();
    return newRoom;
  }

  /// Moves the current user onto an open seat. Returns a friendly status message.
  String? takeSeat(String roomId, int seatIndex) {
    final roomIdx = _rooms.indexWhere((r) => r.id == roomId);
    if (roomIdx == -1) return 'الغرفة غير موجودة';
    final room = _rooms[roomIdx];
    final target = room.seats[seatIndex];

    if (target.isLocked) return 'هذا المقعد مغلق حالياً من قِبل المضيف';
    if (!target.isEmpty && target.userId != _currentUser.id) {
      return 'المقعد مشغول الآن';
    }

    final updatedSeats = room.seats.map((s) {
      if (s.userId == _currentUser.id && s.index != seatIndex) {
        return s.copyWith(clearUser: true, isMuted: false, isSpeaking: false);
      }
      if (s.index == seatIndex) {
        return s.copyWith(
          userId: _currentUser.id,
          isMuted: false,
          isSpeaking: true,
        );
      }
      return s;
    }).toList();

    final messages = [
      ...room.messages,
      RoomMessageModel(
        id: _nextId('sys'),
        senderId: 'system',
        senderName: 'النظام',
        text: 'صعد ${_currentUser.name} على المايك رقم ${seatIndex + 1} 🎙️',
        type: RoomMessageType.system,
        timestamp: DateTime.now(),
      ),
    ];

    _rooms[roomIdx] = room.copyWith(seats: updatedSeats, messages: messages);
    notifyListeners();
    return null;
  }

  void leaveSeat(String roomId) {
    final roomIdx = _rooms.indexWhere((r) => r.id == roomId);
    if (roomIdx == -1) return;
    final room = _rooms[roomIdx];
    final updatedSeats = room.seats.map((s) {
      if (s.userId == _currentUser.id) {
        return s.copyWith(clearUser: true, isMuted: false, isSpeaking: false);
      }
      return s;
    }).toList();
    _rooms[roomIdx] = room.copyWith(seats: updatedSeats);
    notifyListeners();
  }

  void toggleMyMute(String roomId) {
    final roomIdx = _rooms.indexWhere((r) => r.id == roomId);
    if (roomIdx == -1) return;
    final room = _rooms[roomIdx];
    final updatedSeats = room.seats.map((s) {
      if (s.userId == _currentUser.id) {
        final nextMuted = !s.isMuted;
        return s.copyWith(isMuted: nextMuted, isSpeaking: !nextMuted);
      }
      return s;
    }).toList();
    _rooms[roomIdx] = room.copyWith(seats: updatedSeats);
    notifyListeners();
  }

  void toggleSeatLock(String roomId, int seatIndex) {
    final roomIdx = _rooms.indexWhere((r) => r.id == roomId);
    if (roomIdx == -1) return;
    final room = _rooms[roomIdx];
    if (room.hostId != _currentUser.id || seatIndex == 0) return;

    final updatedSeats = room.seats.map((s) {
      if (s.index == seatIndex && s.isEmpty) {
        return s.copyWith(isLocked: !s.isLocked);
      }
      return s;
    }).toList();
    _rooms[roomIdx] = room.copyWith(seats: updatedSeats);
    notifyListeners();
  }

  void sendRoomMessage(String roomId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final roomIdx = _rooms.indexWhere((r) => r.id == roomId);
    if (roomIdx == -1) return;

    final room = _rooms[roomIdx];
    final updatedMessages = [
      ...room.messages,
      RoomMessageModel(
        id: _nextId('msg'),
        senderId: _currentUser.id,
        senderName: _currentUser.name,
        text: trimmed,
        timestamp: DateTime.now(),
      ),
    ];
    _rooms[roomIdx] = room.copyWith(messages: updatedMessages);
    notifyListeners();
  }

  // --- Gifts ---
  bool sendGiftInRoom({
    required String roomId,
    required GiftModel gift,
    required String receiverId,
    int count = 1,
  }) {
    final totalCost = gift.price * count;
    if (_coins < totalCost) return false;

    final roomIdx = _rooms.indexWhere((r) => r.id == roomId);
    if (roomIdx == -1) return false;

    final receiver = userById(receiverId);
    final receiverName = receiver?.name ?? 'المضيف';

    _coins -= totalCost;

    final room = _rooms[roomIdx];
    final updatedMessages = [
      ...room.messages,
      RoomMessageModel(
        id: _nextId('gift_msg'),
        senderId: _currentUser.id,
        senderName: _currentUser.name,
        text: 'أرسل ${gift.name} إلى $receiverName',
        type: RoomMessageType.gift,
        giftEmoji: gift.emoji,
        giftCount: count,
        timestamp: DateTime.now(),
      ),
    ];
    _rooms[roomIdx] = room.copyWith(messages: updatedMessages);

    _latestGiftEvent = GiftEventModel(
      id: _nextId('ge'),
      senderName: _currentUser.name,
      receiverName: receiverName,
      giftName: gift.name,
      giftEmoji: gift.emoji,
      count: count,
      accentColor: gift.accentColor,
    );

    _giftBannerTimer?.cancel();
    if (enableDemoTimers) {
      _giftBannerTimer = Timer(const Duration(seconds: 3), () {
        _latestGiftEvent = null;
        notifyListeners();
      });
    }

    notifyListeners();
    return true;
  }

  bool sendGiftInChat({
    required String peerId,
    required GiftModel gift,
  }) {
    if (_coins < gift.price) return false;
    _coins -= gift.price;

    final idx = _ensureConversation(peerId);
    final convo = _conversations[idx];
    final updatedMessages = [
      ...convo.messages,
      PrivateMessageModel(
        id: _nextId('pm_gift'),
        senderId: _currentUser.id,
        text: 'أرسل لك هدية ${gift.name}',
        timestamp: DateTime.now(),
        isGift: true,
        giftEmoji: gift.emoji,
      ),
    ];
    _conversations[idx] = convo.copyWith(messages: updatedMessages);
    _moveConversationToTop(idx);
    notifyListeners();

    if (enableDemoTimers) {
      _scheduleDemoReply(peerId, 'يا سلام! تسلم جداً على ${gift.name} ${gift.emoji}');
    }
    return true;
  }

  // --- Store: Frames & Coins ---
  bool buyFrame(AvatarFrameModel frame) {
    if (_ownedFrameIds.contains(frame.id)) return true;
    if (_coins < frame.price) return false;

    _coins -= frame.price;
    _ownedFrameIds.add(frame.id);
    _currentUser = _currentUser.copyWith(equippedFrameId: frame.id);
    _syncCurrentUserInList();
    notifyListeners();
    return true;
  }

  void equipFrame(String frameId) {
    if (!_ownedFrameIds.contains(frameId)) return;
    _currentUser = _currentUser.copyWith(equippedFrameId: frameId);
    _syncCurrentUserInList();
    notifyListeners();
  }

  void unequipFrame() {
    _currentUser = _currentUser.copyWith(clearFrame: true);
    _syncCurrentUserInList();
    notifyListeners();
  }

  void topUpCoins(CoinPackageModel package) {
    _coins += package.totalCoins;
    notifyListeners();
  }

  // --- Profile ---
  void updateProfile({required String name, required String bio}) {
    final trimmedName = name.trim();
    _currentUser = _currentUser.copyWith(
      name: trimmedName.isEmpty ? _currentUser.name : trimmedName,
      bio: bio.trim(),
    );
    _syncCurrentUserInList();
    notifyListeners();
  }

  void _syncCurrentUserInList() {
    final idx = _users.indexWhere((u) => u.id == _currentUser.id);
    if (idx != -1) {
      _users[idx] = _currentUser;
    }
  }

  // --- Private Chats ---
  PrivateConversationModel conversationForPeer(String peerId) {
    final idx = _ensureConversation(peerId);
    return _conversations[idx];
  }

  void markConversationRead(String peerId) {
    final idx = _conversations.indexWhere((c) => c.peerId == peerId);
    if (idx == -1) return;
    if (_conversations[idx].unreadCount == 0) return;
    _conversations[idx] = _conversations[idx].copyWith(unreadCount: 0);
    notifyListeners();
  }

  void sendPrivateMessage(String peerId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final idx = _ensureConversation(peerId);
    final convo = _conversations[idx];
    final updatedMessages = [
      ...convo.messages,
      PrivateMessageModel(
        id: _nextId('pm'),
        senderId: _currentUser.id,
        text: trimmed,
        timestamp: DateTime.now(),
      ),
    ];
    _conversations[idx] = convo.copyWith(
      messages: updatedMessages,
      unreadCount: 0,
    );
    _moveConversationToTop(idx);
    notifyListeners();

    if (enableDemoTimers) {
      final replies = [
        'حلو جداً! أنا موجود لو حابب نطلع غرفة صوتية سوا 🎙️',
        'فعلاً كلامك مظبوط 😂',
        'منور يا صديقي، طمني عنك؟ ✨',
        'ممتاز! هبعتلك دعوة أول ما نفتح السهرة.',
      ];
      final reply = replies[_random.nextInt(replies.length)];
      _scheduleDemoReply(peerId, reply);
    }
  }

  int _ensureConversation(String peerId) {
    final idx = _conversations.indexWhere((c) => c.peerId == peerId);
    if (idx != -1) return idx;
    _conversations.insert(
      0,
      PrivateConversationModel(peerId: peerId, messages: const []),
    );
    return 0;
  }

  void _moveConversationToTop(int index) {
    if (index <= 0 || index >= _conversations.length) return;
    final convo = _conversations.removeAt(index);
    _conversations.insert(0, convo);
  }

  void _scheduleDemoReply(String peerId, String replyText) {
    final timer = Timer(const Duration(milliseconds: 1400), () {
      final idx = _conversations.indexWhere((c) => c.peerId == peerId);
      if (idx == -1) return;
      final convo = _conversations[idx];
      final updated = [
        ...convo.messages,
        PrivateMessageModel(
          id: _nextId('pm_auto'),
          senderId: peerId,
          text: replyText,
          timestamp: DateTime.now(),
        ),
      ];
      _conversations[idx] = convo.copyWith(messages: updated);
      _moveConversationToTop(idx);
      notifyListeners();
    });
    _replyTimers.add(timer);
  }

  void _startSpeakingSimulation() {
    _speakingTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (_activeRoomId == null) return;
      final roomIdx = _rooms.indexWhere((r) => r.id == _activeRoomId);
      if (roomIdx == -1) return;
      final room = _rooms[roomIdx];
      var changed = false;

      final updatedSeats = room.seats.map((s) {
        if (s.isEmpty || s.isMuted || s.userId == _currentUser.id) {
          return s;
        }
        final speaking = _random.nextDouble() < 0.42;
        if (speaking != s.isSpeaking) {
          changed = true;
          return s.copyWith(isSpeaking: speaking);
        }
        return s;
      }).toList();

      if (changed) {
        _rooms[roomIdx] = room.copyWith(seats: updatedSeats);
        notifyListeners();
      }
    });
  }

  String _nextId(String prefix) {
    _idCounter += 1;
    return '${prefix}_$_idCounter';
  }

  @override
  void dispose() {
    _speakingTimer?.cancel();
    _giftBannerTimer?.cancel();
    for (final t in _replyTimers) {
      t.cancel();
    }
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }
}
