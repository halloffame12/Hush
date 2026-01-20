import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hush/navigation/app_router.dart';
import 'package:hush/theme/hush_theme.dart';
import 'package:hush/config/app_config.dart';
import 'package:hush/providers/socket_provider.dart';
import 'package:hush/providers/user_session_provider.dart';
import 'package:hush/providers/message_provider.dart';
import 'package:hush/providers/room_provider.dart';
import 'package:hush/services/connectivity_service.dart';

void main() {
  runApp(const HushApp());
}

class HushApp extends StatelessWidget {
  const HushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConnectivityService()),
        ChangeNotifierProvider(create: (_) => UserSessionProvider()),
        ChangeNotifierProvider(create: (_) => RoomProvider()),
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
}
