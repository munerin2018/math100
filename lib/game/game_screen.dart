// =============================================================
// game_screen.dart
// 100マス計算 本体（画面・進行・採点）。
//   ・10×10のマスを左上から順に入力（現在のマスを強調）
//   ・正しい答えを入れると次のマスへ。間違いはミスとして記録
//   ・全100マスのタイムと正答率を表示
// 計算は logic.dart に分けています。
// =============================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'logic.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();
  final TextEditingController _input = TextEditingController();
  final FocusNode _inputFocus = FocusNode();

  late List<int> _rows; // 行見出し
  late List<int> _cols; // 列見出し
  MathOp _op = MathOp.add;

  final List<int?> _answers = List.filled(100, null); // 入力済みの答え
  int _index = 0; // 現在のマス（0〜99）
  int _mistakes = 0;
  bool _playing = false;
  bool _done = false;

  Timer? _timer;
  double _elapsed = 0;

  @override
  void initState() {
    super.initState();
    _rows = makeHeaders(_random);
    _cols = makeHeaders(_random);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _start() {
    _rows = makeHeaders(_random);
    _cols = makeHeaders(_random);
    for (int i = 0; i < _answers.length; i++) {
      _answers[i] = null;
    }
    _index = 0;
    _mistakes = 0;
    _elapsed = 0;
    _playing = true;
    _done = false;
    _input.clear();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      _elapsed += 0.1;
      setState(() {});
    });
    setState(() {});
    _inputFocus.requestFocus();
  }

  // 現在のマスの正解
  int get _currentAnswer {
    final r = _index ~/ 10;
    final c = _index % 10;
    return compute(_rows[r], _cols[c], _op);
  }

  // 入力が変わるたびに、正解と一致したら次へ
  void _onChanged(String text) {
    if (!_playing) return;
    final v = int.tryParse(text.trim());
    if (v == null) return;
    if (v == _currentAnswer) {
      _answers[_index] = v;
      _input.clear();
      if (_index + 1 >= 100) {
        _finish();
      } else {
        setState(() => _index++);
      }
    }
  }

  // Enterで確定（間違いはミスを数える）
  void _onSubmit(String text) {
    if (!_playing) return;
    final v = int.tryParse(text.trim());
    if (v == null) return;
    if (v == _currentAnswer) {
      _onChanged(text);
    } else {
      setState(() => _mistakes++);
      _input.clear();
    }
  }

  void _finish() {
    _playing = false;
    _done = true;
    _timer?.cancel();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('100マス計算')),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(child: Center(child: FittedBox(child: _buildGrid()))),
            if (_playing) _buildInput(),
            if (!_playing) _buildPanel(),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('⏱ ${_elapsed.toStringAsFixed(1)}秒'),
          Text('ミス：$_mistakes'),
          Text('${_index.clamp(0, 100)} / 100'),
        ],
      ),
    );
  }

  // 11×11 のマス（左上は演算記号、上端＝列見出し、左端＝行見出し）
  Widget _buildGrid() {
    return Column(
      children: [
        // ヘッダ行
        Row(
          children: [
            _cell(_op.symbol, header: true),
            for (final c in _cols) _cell('$c', header: true),
          ],
        ),
        for (int r = 0; r < 10; r++)
          Row(
            children: [
              _cell('${_rows[r]}', header: true),
              for (int c = 0; c < 10; c++) _answerCell(r, c),
            ],
          ),
      ],
    );
  }

  Widget _cell(String text, {bool header = false}) {
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: header ? Colors.indigo.shade100 : Colors.white,
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Text(text,
          style: TextStyle(
              fontWeight: header ? FontWeight.bold : FontWeight.normal)),
    );
  }

  Widget _answerCell(int r, int c) {
    final idx = r * 10 + c;
    final isCurrent = _playing && idx == _index;
    final value = _answers[idx];
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isCurrent ? Colors.amber.shade200 : Colors.white,
        border: Border.all(
          color: isCurrent ? Colors.amber : Colors.grey.shade400,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: Text(value?.toString() ?? '',
          style: const TextStyle(fontSize: 13)),
    );
  }

  Widget _buildInput() {
    final r = _index ~/ 10;
    final c = _index % 10;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text('${_rows[r]} ${_op.symbol} ${_cols[c]} = ',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(
            width: 90,
            child: TextField(
              controller: _input,
              focusNode: _inputFocus,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
              onChanged: _onChanged,
              onSubmitted: _onSubmit,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanel() {
    return Column(
      children: [
        if (_done)
          Text('🎉 完了！ タイム ${_elapsed.toStringAsFixed(1)}秒 / ミス $_mistakes',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        // 演算の選択（プレイ中は変更不可）
        Wrap(
          spacing: 8,
          children: MathOp.values.map((op) {
            return ChoiceChip(
              label: Text(op.symbol),
              selected: _op == op,
              onSelected: _playing ? null : (_) => setState(() => _op = op),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _start,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          child: Text(_done ? 'もう一度' : 'スタート'),
        ),
      ],
    );
  }
}
