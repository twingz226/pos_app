import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/models.dart';
import 'database_service.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;
  String? _error;
  final bool _biometricAvailable = false;

  static const _storage = FlutterSecureStorage();
  static const int maxAttempts = 5;
  static const int lockDurationMinutes = 15;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get biometricAvailable => _biometricAvailable;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isManager =>
      _currentUser?.role == UserRole.admin ||
      _currentUser?.role == UserRole.manager;

  AuthProvider() {
    _tryAutoLogin();
  }

  Future<void> _tryAutoLogin() async {
    try {
      final savedId = await _storage.read(key: 'logged_in_user_id');
      if (savedId != null) {
        final users = await DatabaseService.instance.getUsers();
        final matches = users.where((u) => u.id == savedId).toList();
        if (matches.isNotEmpty &&
            matches.first.isActive &&
            !matches.first.isLocked) {
          _currentUser = matches.first;
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  Future<String?> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final db = DatabaseService.instance;
      final user = await db.getUserByUsername(username.trim().toLowerCase());
      if (user == null) {
        _error = 'Invalid username or password';
        return _error;
      }
      if (!user.isActive) {
        _error = 'Account is deactivated. Contact admin.';
        return _error;
      }
      if (user.isLocked) {
        final remaining = user.lockUntil!.difference(DateTime.now()).inMinutes;
        _error = 'Account locked. Try again in $remaining minutes.';
        return _error;
      }
      final expectedHash = db.hashPassword(password);
      if (user.passwordHash != expectedHash) {
        user.failedAttempts += 1;
        if (user.failedAttempts >= maxAttempts) {
          user.lockUntil =
              DateTime.now().add(const Duration(minutes: lockDurationMinutes));
        }
        await db.updateUser(user);
        final remaining = maxAttempts - user.failedAttempts;
        _error = remaining <= 0
            ? 'Too many failed attempts. Account locked for $lockDurationMinutes minutes.'
            : 'Invalid password. $remaining attempts remaining.';
        return _error;
      }
      user.failedAttempts = 0;
      user.lockUntil = null;
      user.lastLogin = DateTime.now();
      await db.updateUser(user);
      _currentUser = user;
      await _storage.write(key: 'logged_in_user_id', value: user.id);
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Login failed. Please try again.';
      return _error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithBiometric() async {
    try {
      final savedId = await _storage.read(key: 'logged_in_user_id');
      if (savedId != null) {
        final users = await DatabaseService.instance.getUsers();
        final matches = users.where((u) => u.id == savedId).toList();
        if (matches.isNotEmpty) {
          _currentUser = matches.first;
          notifyListeners();
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'logged_in_user_id');
    _currentUser = null;
    notifyListeners();
  }

  // User management methods for admins
  Future<String?> createUser({
    required String name,
    required String email,
    required String username,
    required String password,
    required UserRole role,
    String? pin,
  }) async {
    if (!isAdmin) return 'Admin access required';

    try {
      final db = DatabaseService.instance;

      // Check if username already exists
      final existingUser =
          await db.getUserByUsername(username.trim().toLowerCase());
      if (existingUser != null) {
        return 'Username already exists';
      }

      final newUser = AppUser(
        id: 'user-${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        email: email.trim(),
        username: username.trim().toLowerCase(),
        passwordHash: db.hashPassword(password),
        role: role,
        pin: pin,
        lastLogin: DateTime.now(),
      );

      await db.insertUser(newUser);
      return null;
    } catch (e) {
      return 'Error creating user: $e';
    }
  }

  Future<String?> updateUser({
    required String userId,
    required String name,
    required String email,
    required UserRole role,
    String? pin,
  }) async {
    if (!isAdmin) return 'Admin access required';

    try {
      final users = await DatabaseService.instance.getUsers();
      final user = users.where((u) => u.id == userId).firstOrNull;

      if (user == null) return 'User not found';
      if (user.role == UserRole.admin && role != UserRole.admin) {
        return 'Cannot change admin role';
      }

      final updatedUser = AppUser(
        id: user.id,
        name: name.trim(),
        email: email.trim(),
        username: user.username,
        passwordHash: user.passwordHash,
        role: user.role == UserRole.admin ? UserRole.admin : role,
        pin: pin?.isEmpty == true ? null : pin,
        isActive: user.isActive,
        lastLogin: user.lastLogin,
        failedAttempts: user.failedAttempts,
        lockUntil: user.lockUntil,
      );

      await DatabaseService.instance.updateUser(updatedUser);
      return null;
    } catch (e) {
      return 'Error updating user: $e';
    }
  }

  Future<String?> toggleUserStatus(String userId) async {
    if (!isAdmin) return 'Admin access required';

    try {
      final users = await DatabaseService.instance.getUsers();
      final user = users.where((u) => u.id == userId).firstOrNull;

      if (user == null) return 'User not found';
      if (user.role == UserRole.admin) return 'Cannot deactivate admin user';

      user.isActive = !user.isActive;
      await DatabaseService.instance.updateUser(user);
      return null;
    } catch (e) {
      return 'Error updating user status: $e';
    }
  }

  Future<String?> deleteUser(String userId) async {
    if (!isAdmin) return 'Admin access required';

    try {
      final users = await DatabaseService.instance.getUsers();
      final user = users.where((u) => u.id == userId).firstOrNull;

      if (user == null) return 'User not found';
      if (user.role == UserRole.admin) return 'Cannot delete admin user';

      // Soft delete by deactivating
      user.isActive = false;
      await DatabaseService.instance.updateUser(user);
      return null;
    } catch (e) {
      return 'Error deactivating user: $e';
    }
  }
}
