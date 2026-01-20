import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:hush/config/app_config.dart';

/// Socket state enum for connection status
enum SocketConnectionState {
  disconnected,
  connecting,
  connected,
  error,
}

/// Socket.IO provider for real-time communication
class SocketProvider extends ChangeNotifier {
  late io.Socket _socket;
  final Logger _logger = Logger();

  SocketConnectionState _connectionState = SocketConnectionState.disconnected;
  String _errorMessage = '';
  String _currentRoomId = '';
  String _userId = '';
  String _userAlias = '';

  // Getters
  SocketConnectionState get connectionState => _connectionState;
  String get errorMessage => _errorMessage;
  String get currentRoomId => _currentRoomId;
  String get userId => _userId;
  String get userAlias => _userAlias;
  bool get isConnected => _connectionState == SocketConnectionState.connected;

  /// Initialize socket connection
  Future<void> initialize({required String userId, required String userAlias}) async {
    _userId = userId;
    _userAlias = userAlias;

    try {
      _connectionState = SocketConnectionState.connecting;
      notifyListeners();

      final options = io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setReconnectionDelay(AppConfig.socketReconnectDelay)
          .setReconnectionDelayMax(AppConfig.socketReconnectDelayMax)
          .setReconnectionAttempts(10)
          .setTimeout(AppConfig.socketConnectionTimeout)
          .build();

      _socket = io.io(AppConfig.backendUrl, options);

      _setupListeners();
      _socket.connect();
    } catch (e) {
      _logger.e('Socket initialization error: $e');
      _connectionState = SocketConnectionState.error;
      _errorMessage = 'Failed to initialize connection';
      notifyListeners();
    }
  }

  /// Setup all socket event listeners
  void _setupListeners() {
    // Connection events
    _socket.on('connect', (_) {
      _logger.i('Socket connected');
      _connectionState = SocketConnectionState.connected;
      _errorMessage = '';
      notifyListeners();

      // Emit join event on connection
      _socket.emit('join', {
        'userId': _userId,
        'alias': _userAlias,
      });
    });

    _socket.on('disconnect', (_) {
      _logger.i('Socket disconnected');
      _connectionState = SocketConnectionState.disconnected;
      notifyListeners();
    });

    _socket.on('connect_error', (error) {
      _logger.e('Connection error: $error');
      _connectionState = SocketConnectionState.error;
      _errorMessage = 'Connection error: ${error.toString()}';
      notifyListeners();
    });

    // Application events
    _socket.on('online_count', (data) {
      _logger.i('Online count: ${data['count']}');
      notifyListeners();
    });

    _socket.on('matched', (data) {
      _logger.i('Matched with user: ${data['userId']}');
      _currentRoomId = data['roomId'];
      notifyListeners();
    });

    _socket.on('room_joined', (data) {
      _logger.i('Joined room: ${data['roomId']}');
      _currentRoomId = data['roomId'];
      notifyListeners();
    });

    _socket.on('message', (data) {
      _logger.i('Message received: ${data['content']}');
      notifyListeners();
    });

    _socket.on('private_request', (data) {
      _logger.i('Private request from: ${data['fromAlias']}');
      notifyListeners();
    });

    _socket.on('disconnect_notice', (data) {
      _logger.i('User disconnected: ${data['userId']}');
      notifyListeners();
    });
  }

  /// Send message to current room
  void sendMessage(String content) {
    if (!isConnected || _currentRoomId.isEmpty) {
      _logger.w('Cannot send message: not connected or no room');
      return;
    }

    if (content.isEmpty || content.length > AppConfig.maxMessageLength) {
      _logger.w('Invalid message length');
      return;
    }

    _socket.emit('send_message', {
      'roomId': _currentRoomId,
      'content': content,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Find random match
  void findRandomMatch() {
    if (!isConnected) {
      _logger.w('Cannot find match: not connected');
      return;
    }
    _socket.emit('find_random', {'userId': _userId});
  }

  /// Join specific room
  void joinRoom(String roomId) {
    if (!isConnected) {
      _logger.w('Cannot join room: not connected');
      return;
    }
    _socket.emit('join_room', {
      'roomId': roomId,
      'userId': _userId,
    });
  }

  /// Request private chat
  void requestPrivateChat(String targetUserId) {
    if (!isConnected) {
      _logger.w('Cannot request private chat: not connected');
      return;
    }
    _socket.emit('request_private', {
      'targetUserId': targetUserId,
      'fromAlias': _userAlias,
    });
  }

  /// Leave current room
  void leaveRoom() {
    if (!isConnected || _currentRoomId.isEmpty) {
      return;
    }
    _socket.emit('leave', {
      'roomId': _currentRoomId,
      'userId': _userId,
    });
    _currentRoomId = '';
    notifyListeners();
  }

  /// Gracefully disconnect socket
  Future<void> disconnect() async {
    leaveRoom();
    _socket.disconnect();
    _connectionState = SocketConnectionState.disconnected;
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
