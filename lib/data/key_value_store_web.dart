import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'key_value_store.dart';

KeyValueStore createPlatformKeyValueStore() => WebKeyValueStore();

class WebKeyValueStore implements KeyValueStore {
  final StreamController<String> _changes =
      StreamController<String>.broadcast();
  late final JSFunction _listener;

  WebKeyValueStore() {
    _listener = ((web.Event event) {
      final key = (event as web.StorageEvent).key;
      if (key != null) _changes.add(key);
    }).toJS;
    web.window.addEventListener('storage', _listener);
  }

  @override
  String? read(String key) => web.window.localStorage.getItem(key);

  @override
  void write(String key, String value) {
    web.window.localStorage.setItem(key, value);
  }

  @override
  void remove(String key) {
    web.window.localStorage.removeItem(key);
  }

  @override
  Stream<String> get changes => _changes.stream;
}
