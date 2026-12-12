import 'package:truce_core/truce_core.dart';

/// A new event's `UID`: random, so no two devices make the same one.
String newUid() => '${randomHex(16)}@truce';
