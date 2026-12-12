import 'dart:math';

import 'package:convert/convert.dart';

final _secure = Random.secure();

/// [bytes] random bytes as lowercase hex, two characters each: for ids no
/// two devices make alike.
String randomHex(int bytes) =>
    hex.encode(List.generate(bytes, (_) => _secure.nextInt(256)));
