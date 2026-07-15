// 画面が表示されることを確認する簡単なテストです。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:math100/main.dart';

void main() {
  testWidgets('スタートボタンと進捗が表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const Math100App());
    await tester.pump();

    expect(find.text('100マス計算'), findsOneWidget);
    expect(find.text('スタート'), findsOneWidget);
    expect(find.text('0 / 100'), findsOneWidget);

    // タイマーが残らないように最後に空フレームを流す
    await tester.pumpWidget(const SizedBox());
  });
}
