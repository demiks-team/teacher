import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../authentication/models/user_model.dart';


class SecureStorage {
  static const _storage = FlutterSecureStorage();

  static const _currentUsername = 'currentUser';

  // iOS errSecDuplicateItem: "The specified item already exists in the keychain."
  static const _keychainDuplicateItem = '-25299';

  // Keychain writes and deletes run one at a time. The 401 handler starts a delete and then a
  // refresh writes the user again, and parallel 401s refresh at the same time; overlapping calls
  // made iOS reject the write with -25299.
  static Future<void> _pending = Future.value();

  static Future<void> _serialized(Future<void> Function() action) {
    final next = _pending.then((_) => action());
    _pending = next.catchError((_) {});
    return next;
  }

  static Future setCurrentUser(String userModelString) {
    return _serialized(() async {
      try {
        await _storage.write(key: _currentUsername, value: userModelString);
      } on PlatformException catch (e) {
        // The plugin reports it as code "Unexpected security result code" with -25299 in
        // message and details.
        final isDuplicate = '${e.details}' == _keychainDuplicateItem ||
            (e.message?.contains(_keychainDuplicateItem) ?? false);
        if (!isDuplicate) rethrow;
        // The existing entry can't be updated in place (e.g. it was saved with other access
        // settings); replace it.
        await _storage.delete(key: _currentUsername);
        await _storage.write(key: _currentUsername, value: userModelString);
      }
    });
  }

  static Future<UserModel?> getCurrentUser() async {
    var getCurrentUser = await _storage.read(key: _currentUsername);
    if (getCurrentUser != null) {
      return UserModel.fromJson(json.decode(getCurrentUser));
    } else {
      return null;
    }
  }

  /// Callers fire and forget this, so a failure here is never seen by anyone but the error log. iOS can briefly
  /// refuse keychain access (-25291 "No keychain is available", -25308 while the device is locked); the user is
  /// being signed out either way, and the stale entry is overwritten by the next sign-in or refresh.
  static Future<void> removeCurrentUser() {
    return _serialized(() async {
      try {
        await _storage.delete(key: _currentUsername);
      } on PlatformException catch (_) {
        // Keychain temporarily unavailable; nothing useful to do.
      }
    });
  }
}
