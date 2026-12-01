import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/api_repository.dart';
import '../../../shared/utils/error_handler.dart';

enum AuthStatus { idle, loading, authenticated, unauthenticated, failed }

class AuthState {
  final AuthStatus status;
  final String? token;
  final AdminInfo? admin;
  final int? activeGymId;
  final String? error;
  final bool sessionReplaced;
  final String? sessionReplacedMessage;

  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.token,
    this.admin,
    this.activeGymId,
    this.error,
    this.sessionReplaced = false,
    this.sessionReplacedMessage,
  });

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && token != null;

  AuthState copyWith({
    AuthStatus? status,
    String? token,
    AdminInfo? admin,
    int? activeGymId,
    String? error,
    bool clearError = false,
    bool? sessionReplaced,
    String? sessionReplacedMessage,
    bool clearSessionReplaced = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        token: token ?? this.token,
        admin: admin ?? this.admin,
        activeGymId: activeGymId ?? this.activeGymId,
        error: clearError ? null : (error ?? this.error),
        sessionReplaced: clearSessionReplaced
            ? false
            : (sessionReplaced ?? this.sessionReplaced),
        sessionReplacedMessage: clearSessionReplaced
            ? null
            : (sessionReplacedMessage ?? this.sessionReplacedMessage),
      );
}

class AuthNotifier extends AsyncNotifier<AuthState> {
  static const _tokenKey = 'auth_token';
  static const _gymIdKey = 'active_gym_id';

  @override
  Future<AuthState> build() async {
    // ignore: avoid_print
    print('AuthNotifier build() called');
    final storage = ref.watch(secureStorageProvider);
    final token = await storage.read(key: _tokenKey);
    if (token != null) {
      try {
        final repo = ref.read(apiRepositoryProvider);
        final admin = await repo.getMe();
        final savedGymId = await storage.read(key: _gymIdKey);
        final activeGymId = savedGymId != null
            ? int.tryParse(savedGymId) ?? admin.gymId
            : admin.gymId;
        return AuthState(
          status: AuthStatus.authenticated,
          token: token,
          admin: admin,
          activeGymId: activeGymId,
        );
      } catch (e) {
        final isReplaced = e is DioException &&
            e.response?.data is Map &&
            e.response?.data['code'] == 'SESSION_REPLACED';
        final msg = isReplaced
            ? (e.response?.data['message'] as String?)
            : null;
        // If profile fetch fails, token is likely invalid or expired
        await storage.delete(key: _tokenKey);
        await storage.delete(key: _gymIdKey);
        return AuthState(
          status: AuthStatus.unauthenticated,
          sessionReplaced: isReplaced,
          sessionReplacedMessage: msg,
        );
      }
    }
    return const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(apiRepositoryProvider);
      final data = await repo.login(email, password);

      final token = data['token'] as String;
      final admin = AdminInfo.fromJson(data['admin'] as Map<String, dynamic>);

      final storage = ref.read(secureStorageProvider);
      await storage.write(key: _tokenKey, value: token);

      state = AsyncValue.data(AuthState(
        status: AuthStatus.authenticated,
        token: token,
        admin: admin,
        // gymId may be null for owners who haven't created a gym yet
        activeGymId: admin.gymId,
      ));
    } catch (e, st) {
      final parsedError = ErrorHandler.parse(e);
      // Log the real error so we can debug it
      // ignore: avoid_print
      print('Login error: $e\n$st');
      // ignore: avoid_print
      print('Parsed error: $parsedError');
      state = AsyncValue.data(AuthState(
        status: AuthStatus.failed,
        error: parsedError,
      ));
      throw parsedError;
    }
  }

  Future<void> logout({
    bool sessionReplaced = false,
    String? sessionReplacedMessage,
  }) async {
    final storage = ref.read(secureStorageProvider);
    if (!sessionReplaced) {
      try {
        await ref.read(apiRepositoryProvider).logout();
      } catch (_) {}
    }
    await storage.delete(key: _tokenKey);
    await storage.delete(key: _gymIdKey);
    state = AsyncValue.data(
      AuthState(
        status: AuthStatus.unauthenticated,
        sessionReplaced: sessionReplaced,
        sessionReplacedMessage: sessionReplacedMessage,
      ),
    );
  }

  void setActiveGym(int gymId) {
    ref.read(secureStorageProvider).write(key: _gymIdKey, value: gymId.toString());
    state.whenData((s) {
      state = AsyncValue.data(s.copyWith(activeGymId: gymId));
    });
  }

  void clearError() {
    state.whenData((s) {
      state = AsyncValue.data(s.copyWith(clearError: true));
    });
  }
}

final authProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
