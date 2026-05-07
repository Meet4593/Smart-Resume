import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/hive_service.dart';

class AuthNotifier extends StateNotifier<UserModel?> {
  AuthNotifier() : super(null) {
    _loadUser();
  }

  void _loadUser() {
    final user = HiveService.getCurrentUser();
    state = user;
  }

  bool get isLoggedIn => state != null;

  Future<bool> login(String email, String password, String name) async {
    // Local-only login (no Firebase required)
    final user = UserModel(
      uid: 'local_${email.hashCode}',
      email: email,
      name: name.isNotEmpty ? name : email.split('@')[0],
      createdAt: DateTime.now(),
      isLoggedIn: true,
    );
    await HiveService.saveUser(user);
    state = user;
    return true;
  }

  Future<bool> register(String email, String password, String name) async {
    // Local-only registration
    final user = UserModel(
      uid: 'local_${email.hashCode}',
      email: email,
      name: name,
      createdAt: DateTime.now(),
      isLoggedIn: true,
    );
    await HiveService.saveUser(user);
    state = user;
    return true;
  }

  Future<void> logout() async {
    final current = state;
    if (current != null) {
      final loggedOut = current.copyWith(isLoggedIn: false);
      await HiveService.saveUser(loggedOut);
    }
    state = null;
  }

  Future<void> updateName(String name) async {
    if (state == null) return;
    final updated = state!.copyWith(name: name);
    await HiveService.saveUser(updated);
    state = updated;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, UserModel?>((ref) {
  return AuthNotifier();
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(authProvider);
  return user != null;
});
