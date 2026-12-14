import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

String createPasswordSalt() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (index) => random.nextInt(256));
  return base64Url.encode(bytes);
}

String hashPassword(String password, String salt) {
  return sha256.convert(utf8.encode('$salt:$password')).toString();
}
