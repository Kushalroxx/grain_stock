import 'key_value_store_stub.dart'
    if (dart.library.js_interop) 'key_value_store_web.dart'
    as platform;

/// Synchronous key-value persistence behind an injectable interface.
abstract interface class KeyValueStore {
  String? read(String key);
  void write(String key, String value);
  void remove(String key);

  /// Emits keys changed by *another* tab/window.
  Stream<String> get changes;
}

KeyValueStore createPlatformKeyValueStore() =>
    platform.createPlatformKeyValueStore();
