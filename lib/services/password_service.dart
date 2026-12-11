import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// Guarda senhas como "salt:hash" (SHA-256 com salt aleatório),
/// assim a senha nunca fica em texto puro no banco.
class PasswordService {
  static String _digest(String password, String salt) =>
      sha256.convert(utf8.encode('$salt$password')).toString();

  static String hash(String password) {
    final rnd = Random.secure();
    final salt = base64UrlEncode(List<int>.generate(16, (_) => rnd.nextInt(256)));
    return '$salt:${_digest(password, salt)}';
  }

  static bool verify(String password, String stored) {
    final i = stored.indexOf(':');
    if (i < 0) return false;
    return _digest(password, stored.substring(0, i)) == stored.substring(i + 1);
  }
}
