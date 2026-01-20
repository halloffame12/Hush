import 'package:flutter/foundation.dart';
import 'package:hush/models/user_session.dart';
import 'package:uuid/uuid.dart';

/// Provider for managing user session state
class UserSessionProvider extends ChangeNotifier {
  UserSession? _session;

  UserSession? get session => _session;
  bool get isLoggedIn => _session != null;
  String? get userId => _session?.userId;
  String? get alias => _session?.alias;

  /// Create new user session
  void createSession(String alias) {
    _session = UserSession(
      userId: const Uuid().v4(),
      alias: alias,
      createdAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Update current room
  void updateCurrentRoom(String roomId) {
    if (_session != null) {
      _session = _session!.copyWith(currentRoomId: roomId);
      notifyListeners();
    }
  }

  /// Clear current room
  void clearCurrentRoom() {
    if (_session != null) {
      _session = _session!.copyWith(currentRoomId: null);
      notifyListeners();
    }
  }

  /// End session
  void endSession() {
    _session = null;
    notifyListeners();
  }
}
