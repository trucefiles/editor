import 'dart:math';

final _secure = Random.secure();

/// [bytes] random bytes as lowercase hex, two characters each: for ids no
/// two devices make alike.
String randomHex(int bytes) => [
  for (final _ in Iterable<int>.generate(bytes))
    _secure.nextInt(256).toRadixString(16).padLeft(2, '0'),
].join();
