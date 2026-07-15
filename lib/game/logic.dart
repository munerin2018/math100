// =============================================================
// logic.dart
// 100マス計算の計算部分（純粋なロジック）。
//   ・縦・横の見出し数字の生成（シャッフル）
//   ・縦×横の計算（+ / − / ×）
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'dart:math';

// 計算の種類
enum MathOp { add, sub, mul }

extension MathOpSymbol on MathOp {
  String get symbol {
    switch (this) {
      case MathOp.add:
        return '+';
      case MathOp.sub:
        return '−';
      case MathOp.mul:
        return '×';
    }
  }
}

// 1〜10 をシャッフルした見出しを作る。
List<int> makeHeaders(Random random) {
  final list = List<int>.generate(10, (i) => i + 1);
  list.shuffle(random);
  return list;
}

// 行見出し row と 列見出し col の計算結果。
// 引き算は答えが負にならないよう「大きい方 − 小さい方」にする。
int compute(int row, int col, MathOp op) {
  switch (op) {
    case MathOp.add:
      return row + col;
    case MathOp.sub:
      return (row - col).abs();
    case MathOp.mul:
      return row * col;
  }
}
