import 'package:test/test.dart';
import 'package:truce_core/truce_core.dart';

void main() {
  test('gives two lowercase hex digits per byte', () {
    expect(randomHex(8), matches(RegExp(r'^[0-9a-f]{16}$')));
    expect(randomHex(16), matches(RegExp(r'^[0-9a-f]{32}$')));
  });

  test('gives a new id each time', () {
    expect({
      for (final _ in Iterable<int>.generate(100)) randomHex(8),
    }, hasLength(100));
  });
}
