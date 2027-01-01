import 'dart:math';

final Random _random = Random();

/// Creates a device-side ID such as `routine-lx3k9a-8f2c`.
///
/// IDs come from the device so offline work has a stable identity for later
/// cloud sync.
String newId(String prefix) {
  final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final salt = _random.nextInt(1 << 20).toRadixString(36);
  return '$prefix-$time-$salt';
}
