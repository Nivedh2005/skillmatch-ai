import '../core/network/api_client.dart';
import '../core/storage/secure_storage_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final _api = ApiClient.instance;

  Future<Map<String, dynamic>> requestOtp(String mobileNumber) async {
    final res = await _api.post('/auth/request-otp', data: {'mobile_number': mobileNumber});
    return Map<String, dynamic>.from(res['data'] ?? {});
  }

  Future<AppUser> verifyOtp({
    required String mobileNumber,
    required String otp,
    required String role,
  }) async {
    final res = await _api.post('/auth/verify-otp', data: {
      'mobile_number': mobileNumber,
      'otp': otp,
      'role': role,
    });
    final data = res['data'];
    await SecureStorageService.instance.saveTokens(
      access: data['access_token'],
      refresh: data['refresh_token'],
    );
    final user = AppUser.fromJson(data['user']);
    await SecureStorageService.instance.saveRole(user.primaryRole);
    return user;
  }

  Future<void> logout() async {
    final refresh = await SecureStorageService.instance.getRefreshToken();
    try {
      await _api.post('/auth/logout', data: {'refresh_token': refresh});
    } catch (_) {
      // proceed with local logout even if the network call fails
    }
    await SecureStorageService.instance.clear();
  }
}
