class ApiConfig {
  // Change this to your server's IP address when testing on a real device
  // For iOS simulator: use localhost
  // For Android emulator: use 10.0.2.2
  // For real device: use your computer's local IP address
  static const String baseUrl = 'http://localhost:8080';

  static const String menusEndpoint = '$baseUrl/api/menus';
  static const String decideEndpoint = '$baseUrl/api/decide';
  static const String historyEndpoint = '$baseUrl/api/history';
}
