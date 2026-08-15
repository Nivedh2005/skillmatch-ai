import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage/secure_storage_service.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../repositories/job_repository.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository());
final jobRepositoryProvider = Provider((ref) => JobRepository());

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final AppUser? user;
  const AuthState({this.status = AuthStatus.unknown, this.user});

  AuthState copyWith({AuthStatus? status, AppUser? user}) =>
      AuthState(status: status ?? this.status, user: user ?? this.user);
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repo) : super(const AuthState()) {
    _bootstrap();
  }

  final AuthRepository _repo;

  Future<void> _bootstrap() async {
    final hasSession = await SecureStorageService.instance.hasSession();
    state = state.copyWith(
      status: hasSession ? AuthStatus.authenticated : AuthStatus.unauthenticated,
    );
  }

  Future<Map<String, dynamic>> requestOtp(String mobile) => _repo.requestOtp(mobile);

  Future<AppUser> verifyOtp({required String mobile, required String otp, required String role}) async {
    final user = await _repo.verifyOtp(mobileNumber: mobile, otp: otp, role: role);
    state = state.copyWith(status: AuthStatus.authenticated, user: user);
    return user;
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.read(authRepositoryProvider)),
);
