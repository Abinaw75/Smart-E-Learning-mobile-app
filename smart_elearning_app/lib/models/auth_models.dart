class LoginRequest {
  LoginRequest({
    required this.email,
    required this.password,
  });
  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
}

class RegisterRequest {
  RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    this.role = 'Student',
  });
  final String name;
  final String email;
  final String password;
  final String role;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      };
}

class AuthResponse {
  AuthResponse({
    required this.success,
    required this.message,
    this.token,
    this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        token: json['token'],
        user: json['user'] != null ? User.fromJson(json['user']) : null,
      );
  final bool success;
  final String message;
  final String? token;
  final User? user;
}

class User {
  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] ?? json['_id'] ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        role: json['role'] ?? 'Student',
      );
  final String id;
  final String name;
  final String email;
  final String role;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
      };
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
