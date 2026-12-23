import 'key_value_store.dart';
import 'memory_key_value_store.dart';

KeyValueStore createPlatformKeyValueStore() => MemoryKeyValueStore();
