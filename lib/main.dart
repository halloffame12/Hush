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
  // CRITICAL: Minimal main() - NO blocking operations
  WidgetsFlutterBinding.ensureInitialized();

  // Launch immediately - defer everything else
  runApp(const HushApp());
}

class HushApp extends StatelessWidget {
  const HushApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create providers WITHOUT initialization
    // Initialization happens AFTER first frame
    final connectivityService = ConnectivityService();
    final roomProvider = RoomProvider();

    // Initialize rooms synchronously (safe - just Map operations)
    roomProvider.initializePublicRooms();

    // Schedule async initialization AFTER first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeServicesAsync(connectivityService);
    });

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: connectivityService),
        ChangeNotifierProvider(create: (_) => UserSessionProvider()),
        ChangeNotifierProvider.value(value: roomProvider),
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

  /// Initialize services AFTER UI is rendered
  /// This prevents ANR on app startup
  void _initializeServicesAsync(ConnectivityService connectivityService) {
    // Use Future.microtask to run after current event loop
    Future.microtask(() async {
      try {
        // Initialize with timeout to prevent hanging
        await connectivityService.initialize().timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            debugPrint('Connectivity initialization timeout - continuing anyway');
          },
        );
      } catch (e) {
        debugPrint('Connectivity initialization failed: $e - app continues');
      }
    });
  }
}
