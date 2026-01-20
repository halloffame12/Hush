/// Application configuration constants
class AppConfig {
  // App Identity
  static const String appName = 'HUSH';
  static const String packageName = 'com.hush.app';
  static const String version = '1.0.0';
  static const String buildNumber = '1';

  // Backend Configuration
  // For development, use local backend
  // For production, use deployed server URL
  static const String backendUrl = 'http://10.0.2.2:3000'; // Android emulator localhost
  // static const String backendUrl = 'https://your-backend.onrender.com'; // Production

  // Socket.IO Configuration
  static const String socketPath = '/socket.io';
  static const int socketReconnectDelay = 1000;
  static const int socketReconnectDelayMax = 5000;
  static const int socketConnectionTimeout = 20000;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;

  // Message Constraints
  static const int maxMessageLength = 500;
  static const int maxUsernameLength = 30;
  static const int typingIndicatorDebounceMs = 300;

  // Feature Flags
  static const bool enableDebugBanner = false;
  static const bool enableLogging = true;
  static const bool enableAnalytics = false;

  // Theme Configuration
  static const bool useMaterialDesign3 = true;
}
