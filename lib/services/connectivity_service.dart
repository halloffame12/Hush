import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:logger/logger.dart';

/// Network connectivity state enum
enum ConnectivityState {
  online,
  offline,
  unknown,
}

/// Service for monitoring network connectivity
class ConnectivityService extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  final Logger _logger = Logger();

  ConnectivityState _state = ConnectivityState.unknown;
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;

  ConnectivityState get state => _state;
  bool get isOnline => _state == ConnectivityState.online;

  /// Initialize connectivity monitoring
  Future<void> initialize() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _updateState(result);
    } catch (e) {
      _logger.e('Error checking connectivity: $e');
    }

    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen((result) {
      _updateState(result);
    });
  }

  /// Update connectivity state
  void _updateState(ConnectivityResult result) {
    final newState = _mapConnectivityResult(result);

    if (newState != _state) {
      _state = newState;
      _logger.i('Connectivity state changed to: $_state');
      notifyListeners();
    }
  }

  /// Map connectivity result to state
  ConnectivityState _mapConnectivityResult(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.mobile:
      case ConnectivityResult.wifi:
      case ConnectivityResult.ethernet:
        return ConnectivityState.online;
      case ConnectivityResult.none:
        return ConnectivityState.offline;
      default:
        return ConnectivityState.unknown;
    }
  }

  /// Cancel connectivity subscription
  @override
  Future<void> dispose() async {
    await _connectivitySubscription.cancel();
    super.dispose();
  }
}
