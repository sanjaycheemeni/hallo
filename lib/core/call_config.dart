abstract final class CallConfig {
  static const ringTimeout = Duration(seconds: 30);
  static const connectTimeout = Duration(seconds: 30);
  static const reconnectTimeout = Duration(seconds: 30);
  static const reconnectRetryEvery = Duration(seconds: 10);

  /// A short drop shorter than this never shows the "Reconnecting" banner.
  static const dropGrace = Duration(seconds: 2);

  /// Ringing calls older than this are ignored. Uses the phone's clock,
  /// so it has some tolerance.
  static const staleRing = Duration(seconds: 45);
}