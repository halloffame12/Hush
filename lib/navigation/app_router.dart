import 'package:go_router/go_router.dart';
import 'package:hush/screens/splash_screen.dart';
import 'package:hush/screens/anonymous_entry_screen.dart';
import 'package:hush/screens/lobby_screen.dart';
import 'package:hush/screens/chat_room_screen.dart';

/// Route names for type-safe navigation
class Routes {
  static const String splash = '/';
  static const String entry = '/entry';
  static const String lobby = '/lobby';
  static const String chatRoom = '/chat-room';
}

/// GoRouter configuration for HUSH
final goRouter = GoRouter(
  initialLocation: Routes.splash,
  debugLogDiagnostics: false,
  routes: [
    GoRoute(
      path: Routes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: Routes.entry,
      builder: (context, state) => const AnonymousEntryScreen(),
    ),
    GoRoute(
      path: Routes.lobby,
      builder: (context, state) => const LobbyScreen(),
    ),
    GoRoute(
      path: Routes.chatRoom,
      name: 'chat_room',
      builder: (context, state) {
        final roomId = state.pathParameters['roomId'] ?? '';
        return ChatRoomScreen(roomId: roomId);
      },
    ),
  ],
);
