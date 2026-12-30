import 'package:flutter_test/flutter_test.dart';
import 'package:neda_voice_app/data/models/room_model.dart';
import 'package:neda_voice_app/state/app_controller.dart';

void main() {
  late AppController controller;

  setUp(() {
    controller = AppController(enableDemoTimers: false);
  });

  tearDown(() {
    controller.dispose();
  });

  group('Voice Rooms', () {
    test('join and leave room updates activeRoom and listeners count', () {
      final room = controller.rooms.first;
      final initialListeners = room.listenersCount;

      controller.joinRoom(room.id);
      expect(controller.activeRoomId, room.id);
      expect(controller.roomById(room.id)!.listenersCount, initialListeners + 1);

      controller.leaveActiveRoom();
      expect(controller.activeRoomId, isNull);
      expect(controller.roomById(room.id)!.listenersCount, initialListeners);
    });

    test('take empty seat, toggle mute, and leave seat', () {
      final room = controller.rooms.first;
      controller.joinRoom(room.id);

      final err = controller.takeSeat(room.id, 4);
      expect(err, isNull);
      expect(controller.currentUserSeatIndex(room.id), 4);

      controller.toggleMyMute(room.id);
      expect(controller.roomById(room.id)!.seats[4].isMuted, isTrue);

      controller.leaveSeat(room.id);
      expect(controller.currentUserSeatIndex(room.id), isNull);
    });

    test('cannot take locked seat', () {
      final room = controller.rooms.first;
      final err = controller.takeSeat(room.id, 8);
      expect(err, isNotNull);
    });

    test('createRoom puts current user as host and allows locking empty seat',
        () {
      final created = controller.createRoom(
        title: 'غرفة اختبار',
        category: RoomCategory.games,
        announcement: 'أهلاً بالجميع',
        coverEmoji: '🎮',
      );

      expect(controller.activeRoomId, created.id);
      expect(controller.currentUserSeatIndex(created.id), 0);

      controller.toggleSeatLock(created.id, 3);
      expect(controller.roomById(created.id)!.seats[3].isLocked, isTrue);
    });

    test('sendGiftInRoom deducts coins and appends gift message', () {
      final room = controller.rooms.first;
      final gift = controller.gifts.first; // price 10
      final startCoins = controller.coins;
      final startMessages = room.messages.length;

      final ok = controller.sendGiftInRoom(
        roomId: room.id,
        gift: gift,
        receiverId: room.hostId,
        count: 3,
      );

      expect(ok, isTrue);
      expect(controller.coins, startCoins - (gift.price * 3));
      expect(
        controller.roomById(room.id)!.messages.length,
        startMessages + 1,
      );
      expect(controller.latestGiftEvent?.count, 3);
    });
  });

  group('Store & Profile', () {
    test('buy and equip/unequip avatar frame', () {
      final goldFrame = controller.frames.firstWhere((f) => f.id == 'frame_gold');
      final startCoins = controller.coins;

      final ok = controller.buyFrame(goldFrame);
      expect(ok, isTrue);
      expect(controller.isFrameOwned(goldFrame.id), isTrue);
      expect(controller.isFrameEquipped(goldFrame.id), isTrue);
      expect(controller.coins, startCoins - goldFrame.price);

      controller.unequipFrame();
      expect(controller.currentUser.equippedFrameId, isNull);

      controller.equipFrame(goldFrame.id);
      expect(controller.isFrameEquipped(goldFrame.id), isTrue);
    });

    test('topUpCoins adds package coins and bonus', () {
      final pkg = controller.coinPackages.first;
      final startCoins = controller.coins;

      controller.topUpCoins(pkg);
      expect(controller.coins, startCoins + pkg.totalCoins);
    });

    test('updateProfile changes name and bio', () {
      controller.updateProfile(name: 'أحمد نِدا', bio: 'أحب الغرف الصوتية');
      expect(controller.currentUser.name, 'أحمد نِدا');
      expect(controller.currentUser.bio, 'أحب الغرف الصوتية');
    });
  });

  group('Private Chats', () {
    test('markConversationRead clears unread badge', () {
      expect(controller.totalUnreadMessages, greaterThan(0));
      controller.markConversationRead('u2');
      final convo = controller.conversationForPeer('u2');
      expect(convo.unreadCount, 0);
    });

    test('sendPrivateMessage appends message and moves conversation to top', () {
      controller.sendPrivateMessage('u3', 'أهلاً يا يوسف!');
      expect(controller.conversations.first.peerId, 'u3');
      expect(
        controller.conversations.first.lastMessage?.text,
        'أهلاً يا يوسف!',
      );
    });

    test('sendGiftInChat deducts coins and appends gift message', () {
      final gift = controller.gifts.first;
      final startCoins = controller.coins;

      final ok = controller.sendGiftInChat(peerId: 'u2', gift: gift);
      expect(ok, isTrue);
      expect(controller.coins, startCoins - gift.price);
      expect(controller.conversationForPeer('u2').lastMessage?.isGift, isTrue);
    });
  });
}
