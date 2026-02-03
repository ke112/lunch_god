class ApiConfig {
  // Change this to your server's IP address when testing on a real device
  // For iOS simulator: use localhost
  // For Android emulator: use 10.0.2.2
  // For real device: use your computer's local IP address
  
  // 当前电脑局域网 IP（真机测试用）
  static const String baseUrl = 'http://10.100.100.170:8080';

  static const String menusEndpoint = '$baseUrl/api/menus';
  static const String decideEndpoint = '$baseUrl/api/decide';
  static const String historyEndpoint = '$baseUrl/api/history';
}
