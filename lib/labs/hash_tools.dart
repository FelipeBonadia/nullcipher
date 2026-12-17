import 'dart:convert';

import 'package:crypto/crypto.dart';

abstract final class HashTools {
  static String md5Hex(String s) => md5.convert(utf8.encode(s)).toString();

  static String sha1Hex(String s) => sha1.convert(utf8.encode(s)).toString();

  static String sha256Hex(String s) =>
      sha256.convert(utf8.encode(s)).toString();

  static List<int> sha256Bytes(String s) =>
      sha256.convert(utf8.encode(s)).bytes;

  /// Número de bits diferentes entre dois hashes de mesmo tamanho.
  static int bitDiff(List<int> a, List<int> b) {
    var count = 0;
    final n = a.length < b.length ? a.length : b.length;
    for (var i = 0; i < n; i++) {
      var x = a[i] ^ b[i];
      while (x > 0) {
        count += x & 1;
        x = x >> 1;
      }
    }
    return count;
  }
}
