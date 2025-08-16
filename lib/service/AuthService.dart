// ignore: file_names
import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:timevalut/utils/RefreshException.dart';

final backendUrl = dotenv.env['BACKEND_URL']!;

class Authservice {
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  /// Save both tokens
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await storage.write(key: 'accessToken', value: accessToken);
    await storage.write(key: 'refreshToken', value: refreshToken);
  }

  /// Get valid access token (refresh if expired)
  Future<String> getValidAccessToken() async {
    final accessToken = await storage.read(key: 'accessToken');
    if (accessToken == null) {
      throw RefreshTokenFailedException("No access token found");
    }

    if (JwtDecoder.isExpired(accessToken)) {
      print("🔄 Access token expired, refreshing...");
      return await _refreshAccessToken();
    }

    return accessToken;
  }

  /// Refresh only the access token
  Future<String> _refreshAccessToken() async {
    final refreshToken = await storage.read(key: 'refreshToken');
    if (refreshToken == null) {
      await clearTokens();
      throw RefreshTokenFailedException("No refresh token found");
    }

    final url = Uri.parse('$backendUrl/auth/refresh');
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    if (res.statusCode != 200) {
      await clearTokens();
      throw RefreshTokenFailedException("Failed to refresh token: ${res.body}");
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final newAccessToken = data['accessToken'] as String?;
    if (newAccessToken == null) {
      await clearTokens();
      throw RefreshTokenFailedException("No access token in refresh response");
    }

    await storage.write(key: 'accessToken', value: newAccessToken);
    return newAccessToken;
  }

  Future<bool> isLogged() async {
    final token = await getValidAccessToken();
    return token.isNotEmpty;
  }

  Future<void> clearTokens() async {
    await storage.deleteAll();
  }

  /// Sign-up
  Future<String> SignupService({
    String? userName,
    String? email,
    String? password,
    String? gender,
    String? genderPreference,
    int? age,
    String? bio,
    Map<String, dynamic>? location,
    File? profilePic,
  }) async {
    final url = Uri.parse("$backendUrl/auth/sign-up");

    var request = http.MultipartRequest('POST', url);

    request.fields['email'] = email!;
    request.fields['userName'] = userName!;
    request.fields['password'] = password!;
    request.fields['gender'] = gender ?? '';
    request.fields['genderPreference'] = genderPreference ?? '';
    request.fields['age'] = age?.toString() ?? '';
    request.fields['bio'] = bio!;

    if (location != null) {
      request.fields['location'] = jsonEncode(location);
    }

    if (profilePic != null) {
      request.files.add(
        await http.MultipartFile.fromPath('profilePic', profilePic.path),
      );
    }

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      print(responseBody);
      throw jsonDecode(responseBody)['message'] ?? "Something went wrong";
    }

    final data = jsonDecode(responseBody);

    // Save tokens if returned from server
    if (data['accessToken'] != null && data['refreshToken'] != null) {
      await saveTokens(data['accessToken'], data['refreshToken']);
    }

    return data['message'] ?? "Signup successful";
  }

  /// Login
  Future<String?> Login({String? email, String? password}) async {
    final url = Uri.parse("$backendUrl/auth/login");
    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (res.statusCode != 200) {
      print(res.body);
      throw jsonDecode(res.body)['message'] ?? "Something went wrong";
    }

    final data = jsonDecode(res.body);

    // Save tokens if returned from server
    if (data['accessToken'] != null && data['refreshToken'] != null) {
      await saveTokens(data['accessToken'], data['refreshToken']);
    }

    return data['message'] ?? "Login successful";
  }

  Future<Map<String, dynamic>> getUserInfo() async {
    final accessToken = await getValidAccessToken(); // throws if refresh fails

    final response = await http.get(
      Uri.parse("$backendUrl/auth/me"),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body);
      return data['user'] as Map<String, dynamic>;
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      await clearTokens();
      throw RefreshTokenFailedException("Unauthorized access");
    } else {
      throw Exception("Failed to fetch user info: ${response.body}");
    }
  }

  Future<String> UpdateProfileService({
    String? userName,
    int? age,
    String? bio,
    File? profilePic,
  }) async {
    final accessToken = await getValidAccessToken();
    final url = Uri.parse("$backendUrl/auth/update");

    var request = http.MultipartRequest('PATCH', url);
    request.headers['Authorization'] = 'Bearer $accessToken';

    request.fields['userName'] = userName!;
    request.fields['age'] = age?.toString() ?? '';
    request.fields['bio'] = bio!;

    if (profilePic != null) {
      request.files.add(
        await http.MultipartFile.fromPath('profilePic', profilePic.path),
      );
    }

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      print(responseBody);
      throw jsonDecode(responseBody)['message'] ?? "Something went wrong";
    }

    final data = jsonDecode(responseBody);

    return data['message'] ?? "Profile updated successful";
  }
}
