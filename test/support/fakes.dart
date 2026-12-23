import 'dart:math';

import 'package:grain_stock/domain/clock.dart';
import 'package:grain_stock/domain/pricing.dart';

class FakeClock implements Clock {
  DateTime current;

  FakeClock(this.current);

  @override
  DateTime now() => current;

  void advance(Duration duration) {
    current = current.add(duration);
  }
}

class ScriptedRandom implements RandomSource {
  final List<double> _values;
  int _index = 0;

  ScriptedRandom(this._values);

  @override
  double nextDouble() {
    if (_index >= _values.length) return 0.5;
    return _values[_index++];
  }
}

class SeededRandom implements RandomSource {
  final Random _random;

  SeededRandom(int seed) : _random = Random(seed);

  @override
  double nextDouble() => _random.nextDouble();
}
