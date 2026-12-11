import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// பழைய Python app-ன் password முறையை அப்படியே பின்பற்றுகிறது:
///   hashlib.pbkdf2_hmac("sha256", password, bytes.fromhex(salt), 120000).hex()
/// இதனால் பழைய DB-ஐ import செய்தாலும் பழைய admin password தொடர்ந்து வேலை செய்யும்.
class PasswordHasher {
  PasswordHasher._();

  static const int iterations = 120000;

  /// 16 random bytes -> 32 எழுத்து hex string (Python: secrets.token_hex(16))
  static String generateSalt() {
    final rnd = Random.secure();
    return _toHex(List<int>.generate(16, (_) => rnd.nextInt(256)));
  }

  /// 120000 சுற்று கணக்கு கனமானது; UI உறையாமல் இருக்க தனி isolate-ல் (compute) ஓட்டுகிறோம்.
  static Future<String> hash(String password, String saltHex) {
    return compute(_pbkdf2Hex, <String>[password, saltHex]);
  }

  /// சேமித்த hash-உடன் ஒப்பிடுகிறது. ஒவ்வொரு எழுத்தையும் சோதிக்கும் "constant time" ஒப்பீடு
  /// (Python: secrets.compare_digest).
  static Future<bool> verify(String password, String saltHex, String expectedHex) async {
    final actual = await hash(password, saltHex);
    final expected = expectedHex.toLowerCase();
    if (actual.length != expected.length) return false;
    var diff = 0;
    for (var i = 0; i < actual.length; i++) {
      diff |= actual.codeUnitAt(i) ^ expected.codeUnitAt(i);
    }
    return diff == 0;
  }
}

/// PBKDF2-HMAC-SHA256 (dkLen = 32 bytes = ஒரே block). compute() க்கு top-level function தேவை.
String _pbkdf2Hex(List<String> args) {
  final password = utf8.encode(args[0]);
  final salt = _fromHex(args[1]);
  final hmac = Hmac(sha256, password);

  // முதல் சுற்று: U1 = HMAC(password, salt + 00000001)
  var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
  final t = List<int>.from(u);

  // மீதி சுற்றுகள்: U(n) = HMAC(password, U(n-1)); T = T XOR U(n)
  for (var i = 1; i < PasswordHasher.iterations; i++) {
    u = hmac.convert(u).bytes;
    for (var j = 0; j < t.length; j++) {
      t[j] ^= u[j];
    }
  }
  return _toHex(t);
}

String _toHex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

List<int> _fromHex(String hex) =>
    [for (var i = 0; i < hex.length; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)];
