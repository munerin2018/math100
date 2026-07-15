// ロジック（logic.dart）の自動テストです。

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:math100/game/logic.dart';

void main() {
  group('見出し生成', () {
    test('1〜10が重複なく並ぶ', () {
      final h = makeHeaders(Random(1));
      expect(h.length, 10);
      expect(h.toSet(), {1, 2, 3, 4, 5, 6, 7, 8, 9, 10});
    });
  });

  group('計算', () {
    test('足し算', () {
      expect(compute(3, 4, MathOp.add), 7);
    });
    test('引き算は絶対値（負にならない）', () {
      expect(compute(3, 8, MathOp.sub), 5);
      expect(compute(8, 3, MathOp.sub), 5);
    });
    test('掛け算', () {
      expect(compute(6, 7, MathOp.mul), 42);
    });
  });
}
