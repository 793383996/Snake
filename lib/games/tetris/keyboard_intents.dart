import 'package:flutter/material.dart';

// 定义意图类用于键盘快捷键
class MoveLeftIntent extends Intent {
  const MoveLeftIntent();
}

class MoveRightIntent extends Intent {
  const MoveRightIntent();
}

class MoveDownIntent extends Intent {
  const MoveDownIntent();
}

class RotateIntent extends Intent {
  const RotateIntent();
}

class HardDropIntent extends Intent {
  const HardDropIntent();
}

class PauseIntent extends Intent {
  const PauseIntent();
}