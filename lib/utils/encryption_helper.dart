import 'package:encrypt/encrypt.dart' as encrypt;

class EncryptionHelper {
  static final _key = encrypt.Key.fromUtf8('16CharSecretKey!');
  static final _iv = encrypt.IV.fromLength(16);
  static final _encrypter =
      encrypt.Encrypter(encrypt.AES(_key));

  static String encryptText(String text) {
    return _encrypter.encrypt(text, iv: _iv).base64;
  }

  static String decryptText(String value) {
    try {
      return _encrypter.decrypt64(value, iv: _iv);
    } catch (_) {
      return value;
    }
  }
}
