import 'dart:async';

import 'key_value_store.dart';

/// In-memory store used on non-web platforms and in tests.
class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _values = {};
  final StreamController<String> _changes =
      StreamController<String>.broadcast();

  @override
  String? read(String key) => _values[key];

  @override
  void write(String key, String value) {
    _values[key] = value;
  }

  @override
  void remove(String key) {
    _values.remove(key);
  }

  @override
  Stream<String> get changes => _changes.stream;

  /// Simulates the browser `storage` event from another tab.
  void emitExternalChange(String key) {
    _changes.add(key);
  }

  void dispose() {
    _changes.close();
  }
}
