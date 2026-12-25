import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/user_profile.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/token_storage.dart';
import 'auth_repository.dart';
import 'google_identity.dart';

/// Work to do just before signing out, while the session still works.
class LogoutHooks {
  final hooks = <Future<void> Function()>[];
}

final logoutHooksProvider = Provider<LogoutHooks>((ref) => LogoutHooks());

class AuthState {
  const AuthState({this.user, this.ready = false});

  final UserProfile? user;
  final bool ready;

  bool get isAuthenticated => user != null && user!.isActive;
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.read(sessionEventsProvider).onExpired = () {
      Future<void>.microtask(sessionExpired);
    };
    return const AuthState();
  }

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  TokenStorage get _storage => ref.read(tokenStorageProvider);

  Future<void> restore() async {
    final refresh = await _storage.readRefresh();
    if (refresh == null || refresh.isEmpty) return;
    try {
      final user = await _repo.me();
      if (user.isActive) {
        state = AuthState(user: user, ready: state.ready);
        return;
      }
      await _storage.clear();
    } on ApiException catch (error) {
      if (error.code == 'NETWORK') {
        final cached = await _storage.readUser();
        if (cached != null && cached.isActive) {
          state = AuthState(user: cached, ready: state.ready);
        }
        return;
      }
      await _storage.clear();
    } catch (_) {
      final cached = await _storage.readUser();
      if (cached != null && cached.isActive) {
        state = AuthState(user: cached, ready: state.ready);
      }
    }
  }

  void markReady() {
    state = AuthState(user: state.user, ready: true);
  }

  /// [onAuthenticated] runs after the server accepts the credentials and
  /// before the session is stored. The login screen uses that gap to finish
  /// its success sequence without the router leaving the page early.
  Future<void> login({
    required String email,
    required String password,
    Future<void> Function()? onAuthenticated,
  }) async {
    final session = await _repo.login(email: email, password: password);
    if (onAuthenticated != null) await onAuthenticated();
    await _adopt(session);
  }

  Future<void> signInWithGoogle(String idToken) async {
    await _adopt(await _repo.signInWithGoogle(idToken));
  }

  Future<void> signInWithApple({
    required String identityToken,
    String? fullName,
  }) async {
    await _adopt(
      await _repo.signInWithApple(
        identityToken: identityToken,
        fullName: fullName,
      ),
    );
  }

  Future<void> _adopt(AuthSession session) async {
    await _storage.saveSession(session);
    state = AuthState(user: session.user, ready: true);
  }

  /// [onRegistered] runs after the server creates the account and before the
  /// session is stored, so the join screen can play its result mark first.
  Future<void> registerClient({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    Future<void> Function()? onRegistered,
  }) async {
    final session = await _repo.registerClient(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
    if (onRegistered != null) await onRegistered();
    await _adopt(session);
  }

  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String address,
    required String mapLink,
    List<String> locationIds = const [],
  }) {
    return _repo.register(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
      address: address,
      mapLink: mapLink,
      locationIds: locationIds,
    );
  }

  Future<void> replaceUser(UserProfile user) async {
    await _storage.saveUser(user);
    state = AuthState(user: user, ready: true);
  }

  Future<void> logout() async {
    // Runs while the access token is still valid, e.g. to stop push.
    for (final hook in ref.read(logoutHooksProvider).hooks) {
      try {
        await hook();
      } catch (_) {}
    }
    final refresh = await _storage.readRefresh();
    try {
      if (refresh != null && refresh.isNotEmpty) {
        await _repo.logout(refresh);
      }
    } catch (_) {}
    await _storage.clear();
    await signOutGoogle();
    state = const AuthState(ready: true);
  }

  Future<void> sessionExpired() async {
    await _storage.clear();
    state = AuthState(ready: state.ready);
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

String homeFor(AuthState auth) {
  if (!auth.isAuthenticated) return '/';
  if (auth.user?.role == 'client') return '/client';
  if (auth.user?.role == 'admin') return '/admin';
  return '/employee';
}
