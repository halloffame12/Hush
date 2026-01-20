import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hush/navigation/app_router.dart';
import 'package:hush/theme/hush_theme.dart';
import 'package:hush/config/app_config.dart';
import 'package:hush/providers/socket_provider.dart';
import 'package:hush/providers/user_session_provider.dart';
import 'package:hush/providers/message_provider.dart';
import 'package:hush/providers/room_provider.dart';

void main() {
  // EMERGENCY FIX: Absolute minimal main() - NO connectivity service
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HushApp());
}

class HushApp extends StatefulWidget {
  const HushApp({super.key});

  @override
  State<HushApp> createState() => _HushAppState();
}

class _HushAppState extends State<HushApp> {
  // Create provider ONCE in initState - not on every build
  late final RoomProvider _roomProvider;

  @override
  void initState() {
    super.initState();

    // Only create room provider (connectivity service REMOVED - it was causing ANR)
    _roomProvider = RoomProvider();
    _roomProvider.initializePublicRooms();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // REMOVED: ConnectivityService - this was blocking startup
        ChangeNotifierProvider(create: (_) => UserSessionProvider()),
        ChangeNotifierProvider.value(value: _roomProvider),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
        ChangeNotifierProvider(create: (_) => SocketProvider()),
      ],
      child: MaterialApp.router(
        title: AppConfig.appName,
        theme: HushTheme.lightTheme(),
        routerConfig: goRouter,
        debugShowCheckedModeBanner: AppConfig.enableDebugBanner,
      ),
    );
  }

  @override
  void dispose() {
    _roomProvider.dispose();
    super.dispose();
  }
}
