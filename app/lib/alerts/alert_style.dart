/// How calendar alerts ring on this device, or that they don't.
enum AlertStyle {
  /// A notification that pops up with one sound.
  notification,

  /// A full-screen alarm that rings until dismissed or snoozed (Android).
  alarm,

  /// No alerts on this device: nothing rings, and nothing is planned.
  off;

  /// Whether alerts ring in this style.
  bool get rings => this != off;
}
