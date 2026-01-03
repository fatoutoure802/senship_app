import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';

class AuthApi {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  AuthApi()
      : _apiClient = ApiClient(),
        _tokenStorage = TokenStorage();

  Future<Map<String, dynamic>> startAuth(String phone) async {
    return await _apiClient.post('/auth/start', {
      'phone': phone,
    });
  }

  Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    return await _apiClient.post('/auth/verify-otp', {
      'phone': phone,
      'otp': otp,
    });
  }

  Future<Map<String, dynamic>> createProfile(
    String phone,
    String firstName,
    String lastName,
  ) async {
    return await _apiClient.post('/auth/profile', {
      'phone': phone,
      'first_name': firstName,
      'last_name': lastName,
    });
  }

  Future<Map<String, dynamic>> createPin(String phone, String pin) async {
    final response = await _apiClient.post('/auth/create-pin', {
      'phone': phone,
      'pin': pin,
    });

    if (response['success'] == true && response['token'] != null) {
      await _tokenStorage.saveToken(response['token']);
      if (response['user'] != null) {
        await _tokenStorage.saveUser(response['user']);
      }
    }

    return response;
  }

  Future<Map<String, dynamic>> loginPin(String phone, String pin) async {
    final response = await _apiClient.post('/auth/login-pin', {
      'phone': phone,
      'pin': pin,
    });

    if (response['success'] == true && response['token'] != null) {
      await _tokenStorage.saveToken(response['token']);
      if (response['user'] != null) {
        await _tokenStorage.saveUser(response['user']);
      }
    }

    return response;
  }

  Future<void> logout() async {
    await _tokenStorage.clear();
  }
}