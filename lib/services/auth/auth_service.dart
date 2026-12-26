import 'dart:convert';
import 'dart:math';

import '../../models/user_account.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract interface class AuthService {
  Future<UserAccount?> getCurrentUser();
  Future<UserAccount> register({
    required String name,
    required String email,
    required String mobile,
    required String password,
  });
  Future<UserAccount> signIn({
    required String email,
    required String password,
  });
  Future<UserAccount> signInWithGoogle();
  Future<String> issueLocalOtp(String email);
  Future<UserAccount> verifyOtp({
    required String email,
    required String code,
  });
  Future<String> requestPasswordReset(String email);
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
  Future<UserAccount> updateProfile({
    required String name,
    required String mobile,
  });
  Future<void> signOut();
}

/// Offline-first local auth service using per-user random salt and SHA-256 hashing.
/// Swap with a backend/Firebase Auth implementation when cloud credentials are configured.
class LocalAuthService implements AuthService {
  final Map<String, UserAccount> _accountsByEmail = {};
  final Map<String, String> _pendingOtpByEmail = {};
  final Map<String, String> _pendingResetByEmail = {};
  final Random _random = Random.secure();
  UserAccount? _currentUser;

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _generateSixDigitCode() {
    return (100000 + _random.nextInt(900000)).toString();
  }

  static String hashPassword(String password, String salt) {
    var digest = '$salt:$password';
    for (var i = 0; i < 1000; i++) {
      digest = _sha256Hex(digest);
    }
    return digest;
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  @override
  Future<UserAccount?> getCurrentUser() async => _currentUser;

  @override
  Future<UserAccount> register({
    required String name,
    required String email,
    required String mobile,
    required String password,
  }) async {
    final key = _normalizeEmail(email);
    if (_accountsByEmail.containsKey(key)) {
      throw const AuthException('An account with this email already exists.');
    }
    final salt = _generateSalt();
    final account = UserAccount(
      id: 'usr_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: key,
      mobile: mobile.trim(),
      passwordHash: hashPassword(password, salt),
      salt: salt,
      createdAt: DateTime.now(),
      isVerified: false,
    );
    _accountsByEmail[key] = account;
    _currentUser = account;
    return account;
  }

  @override
  Future<UserAccount> signIn({
    required String email,
    required String password,
  }) async {
    final key = _normalizeEmail(email);
    final account = _accountsByEmail[key];
    if (account == null) {
      throw const AuthException('Invalid email or password.');
    }
    final candidateHash = hashPassword(password, account.salt);
    if (!_constantTimeEquals(candidateHash, account.passwordHash)) {
      throw const AuthException('Invalid email or password.');
    }
    _currentUser = account;
    return account;
  }

  @override
  Future<UserAccount> signInWithGoogle() async {
    throw const AuthException(
      'Google Sign-In is unavailable in offline mode. Configure Firebase OAuth credentials to enable it.',
    );
  }

  @override
  Future<String> issueLocalOtp(String email) async {
    final key = _normalizeEmail(email);
    if (!_accountsByEmail.containsKey(key)) {
      throw const AuthException('No local account found for this email.');
    }
    final code = _generateSixDigitCode();
    _pendingOtpByEmail[key] = code;
    return code;
  }

  @override
  Future<UserAccount> verifyOtp({
    required String email,
    required String code,
  }) async {
    final key = _normalizeEmail(email);
    final expected = _pendingOtpByEmail[key];
    final account = _accountsByEmail[key];
    if (account == null || expected == null || !_constantTimeEquals(code.trim(), expected)) {
      throw const AuthException('Invalid or expired verification code.');
    }
    _pendingOtpByEmail.remove(key);
    final updated = account.copyWith(isVerified: true);
    _accountsByEmail[key] = updated;
    _currentUser = updated;
    return updated;
  }

  @override
  Future<String> requestPasswordReset(String email) async {
    final key = _normalizeEmail(email);
    if (!_accountsByEmail.containsKey(key)) {
      throw const AuthException('No local account found for this email.');
    }
    final code = _generateSixDigitCode();
    _pendingResetByEmail[key] = code;
    return code;
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final key = _normalizeEmail(email);
    final expected = _pendingResetByEmail[key];
    final account = _accountsByEmail[key];
    if (account == null || expected == null || !_constantTimeEquals(code.trim(), expected)) {
      throw const AuthException('Invalid or expired reset code.');
    }
    final newSalt = _generateSalt();
    final updated = account.copyWith(
      salt: newSalt,
      passwordHash: hashPassword(newPassword, newSalt),
    );
    _pendingResetByEmail.remove(key);
    _accountsByEmail[key] = updated;
    if (_currentUser?.email == key) {
      _currentUser = updated;
    }
  }

  @override
  Future<UserAccount> updateProfile({
    required String name,
    required String mobile,
  }) async {
    final current = _currentUser;
    if (current == null) {
      throw const AuthException('Sign in first to update your profile.');
    }
    final updated = current.copyWith(
      name: name.trim(),
      mobile: mobile.trim(),
    );
    _accountsByEmail[current.email] = updated;
    _currentUser = updated;
    return updated;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }

  // Standard FIPS 180-4 SHA-256 implementation (no external package dependency).
  static String _sha256Hex(String input) {
    final bytes = utf8.encode(input);
    final bitLength = bytes.length * 8;
    final padded = <int>[...bytes, 0x80];
    while ((padded.length % 64) != 56) {
      padded.add(0);
    }
    for (var i = 7; i >= 0; i--) {
      padded.add((bitLength >> (i * 8)) & 0xFF);
    }

    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    const k = <int>[
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
      0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
      0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
      0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
      0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
      0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ];

    int ror(int value, int shift) =>
        ((value >> shift) | (value << (32 - shift))) & 0xFFFFFFFF;

    final w = List<int>.filled(64, 0);
    for (var offset = 0; offset < padded.length; offset += 64) {
      for (var i = 0; i < 16; i++) {
        final j = offset + i * 4;
        w[i] = ((padded[j] << 24) |
                (padded[j + 1] << 16) |
                (padded[j + 2] << 8) |
                padded[j + 3]) &
            0xFFFFFFFF;
      }
      for (var i = 16; i < 64; i++) {
        final s0 = ror(w[i - 15], 7) ^ ror(w[i - 15], 18) ^ (w[i - 15] >> 3);
        final s1 = ror(w[i - 2], 17) ^ ror(w[i - 2], 19) ^ (w[i - 2] >> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xFFFFFFFF;
      }

      var a = h0;
      var b = h1;
      var c = h2;
      var d = h3;
      var e = h4;
      var f = h5;
      var g = h6;
      var h = h7;

      for (var i = 0; i < 64; i++) {
        final s1 = ror(e, 6) ^ ror(e, 11) ^ ror(e, 25);
        final ch = (e & f) ^ ((~e & 0xFFFFFFFF) & g);
        final temp1 = (h + s1 + ch + k[i] + w[i]) & 0xFFFFFFFF;
        final s0 = ror(a, 2) ^ ror(a, 13) ^ ror(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xFFFFFFFF;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xFFFFFFFF;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xFFFFFFFF;
      }

      h0 = (h0 + a) & 0xFFFFFFFF;
      h1 = (h1 + b) & 0xFFFFFFFF;
      h2 = (h2 + c) & 0xFFFFFFFF;
      h3 = (h3 + d) & 0xFFFFFFFF;
      h4 = (h4 + e) & 0xFFFFFFFF;
      h5 = (h5 + f) & 0xFFFFFFFF;
      h6 = (h6 + g) & 0xFFFFFFFF;
      h7 = (h7 + h) & 0xFFFFFFFF;
    }

    String hex8(int v) => v.toRadixString(16).padLeft(8, '0');
    return '${hex8(h0)}${hex8(h1)}${hex8(h2)}${hex8(h3)}'
        '${hex8(h4)}${hex8(h5)}${hex8(h6)}${hex8(h7)}';
  }
}
