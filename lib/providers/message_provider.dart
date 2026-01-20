import 'package:flutter/foundation.dart';
import 'package:hush/models/message.dart';

/// Provider for managing chat messages
class MessageProvider extends ChangeNotifier {
  final Map<String, List<Message>> _roomMessages = {};
  String? _currentRoomId;

  List<Message> get currentMessages {
    if (_currentRoomId == null) return [];
    return _roomMessages[_currentRoomId] ?? [];
  }

  int get messageCount => currentMessages.length;

  /// Set current room
  void setCurrentRoom(String roomId) {
    _currentRoomId = roomId;
    if (!_roomMessages.containsKey(roomId)) {
      _roomMessages[roomId] = [];
    }
    notifyListeners();
  }

  /// Add message to current room
  void addMessage(Message message) {
    if (_currentRoomId == null) return;

    final roomId = _currentRoomId!;
    if (!_roomMessages.containsKey(roomId)) {
      _roomMessages[roomId] = [];
    }

    _roomMessages[roomId]!.add(message);
    notifyListeners();
  }

  /// Add multiple messages
  void addMessages(List<Message> messages) {
    if (_currentRoomId == null) return;

    final roomId = _currentRoomId!;
    if (!_roomMessages.containsKey(roomId)) {
      _roomMessages[roomId] = [];
    }

    _roomMessages[roomId]!.addAll(messages);
    notifyListeners();
  }

  /// Clear current room messages
  void clearCurrentRoom() {
    if (_currentRoomId != null) {
      final roomId = _currentRoomId!;
      _roomMessages[roomId] = [];
      _currentRoomId = null;
      notifyListeners();
    }
  }

  /// Clear all messages (reset)
  void clearAll() {
    _roomMessages.clear();
    _currentRoomId = null;
    notifyListeners();
  }

  /// Get message count for specific room
  int getMessageCountForRoom(String roomId) {
    return _roomMessages[roomId]?.length ?? 0;
  }
}
