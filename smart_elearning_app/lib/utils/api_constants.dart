class ApiConstants {
  static const String baseUrl = 'http://localhost:5000/api';
  // For web: http://localhost:5000/api
  // For Android emulator: http://10.0.2.2:5000/api
  // For physical device: http://<YOUR_PC_IP>:5000/api

  static const String authRegister = '$baseUrl/auth/register';
  static const String authLogin = '$baseUrl/auth/login';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
}

class StorageKeys {
  static const String authToken = 'auth_token';
  static const String userData = 'user_data';
  static const String isLoggedIn = 'is_logged_in';
}
