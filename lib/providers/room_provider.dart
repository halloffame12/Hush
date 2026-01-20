import 'package:flutter/foundation.dart';
import 'package:hush/models/chat_room.dart';
import 'package:hush/models/user.dart';
import 'package:uuid/uuid.dart';

/// Provider for managing chat rooms
class RoomProvider extends ChangeNotifier {
  final Map<String, ChatRoom> _rooms = {};
  int _onlineCount = 0;

  int get onlineCount => _onlineCount;
  Map<String, ChatRoom> get rooms => _rooms;
  List<ChatRoom> get publicRooms =>
      _rooms.values.where((r) => r.isPublic).toList();

  /// Create public rooms (called on app init)
  void initializePublicRooms() {
    _rooms.clear();

    final now = DateTime.now();

    // Create default public rooms
    _rooms['quiet'] = ChatRoom(
      id: 'quiet',
      name: 'Quiet',
      description: 'Peaceful & minimal conversations',
      users: [],
      isPublic: true,
      createdAt: now,
    );

    _rooms['tech'] = ChatRoom(
      id: 'tech',
      name: 'Tech',
      description: 'Discuss technology & code',
      users: [],
      isPublic: true,
      createdAt: now,
    );

    _rooms['music'] = ChatRoom(
      id: 'music',
      name: 'Music',
      description: 'Share & discover sounds',
      users: [],
      isPublic: true,
      createdAt: now,
    );

    _rooms['night'] = ChatRoom(
      id: 'night',
      name: 'Night',
      description: 'Late night thoughts',
      users: [],
      isPublic: true,
      createdAt: now,
    );

    notifyListeners();
  }

  /// Create random match room
  void createRandomRoom(String userId1, String alias1, String userId2,
      String alias2) {
    final roomId = const Uuid().v4();
    _rooms[roomId] = ChatRoom(
      id: roomId,
      name: 'Private Match',
      description: 'Random one-to-one chat',
      users: [
        User(id: userId1, alias: alias1, joinedAt: DateTime.now()),
        User(id: userId2, alias: alias2, joinedAt: DateTime.now()),
      ],
      isPublic: false,
      createdAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Add user to room
  void addUserToRoom(String roomId, String userId, String alias) {
    if (_rooms.containsKey(roomId)) {
      final room = _rooms[roomId]!;
      if (!room.users.any((u) => u.id == userId)) {
        room.users.add(User(id: userId, alias: alias, joinedAt: DateTime.now()));
        notifyListeners();
      }
    }
  }

  /// Remove user from room
  void removeUserFromRoom(String roomId, String userId) {
    if (_rooms.containsKey(roomId)) {
      final room = _rooms[roomId]!;
      room.users.removeWhere((u) => u.id == userId);
      notifyListeners();
    }
  }

  /// Update online count
  void setOnlineCount(int count) {
    _onlineCount = count;
    notifyListeners();
  }

  /// Get room by ID
  ChatRoom? getRoom(String roomId) {
    return _rooms[roomId];
  }

  /// Get user count in room
  int getUserCountForRoom(String roomId) {
    return _rooms[roomId]?.users.length ?? 0;
  }
}
