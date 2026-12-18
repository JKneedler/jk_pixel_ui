import 'package:flutter/material.dart';

/// The app's four-step text scale. The typeface has a single weight, so
/// hierarchy comes from these sizes and from colour (full-strength text,
/// muted text, or the accent) — never weight. Colour isn't set here, since
/// it varies by theme: apply it with `.copyWith(color: ...)` at the call
/// site. The font family comes from the consuming app's ThemeData.
class QvType {
  QvType._();

  /// 30px — one big number per screen (the AP count).
  static const TextStyle display = TextStyle(fontSize: 30, height: 1);

  /// 24px — page, sheet and dialog titles; a title text field.
  static const TextStyle title = TextStyle(fontSize: 24, height: 1.1);

  /// 18px — the default: item titles, row labels and values, buttons,
  /// section labels, timers.
  static const TextStyle body = TextStyle(fontSize: 18, height: 1.1);

  /// 14px — supporting text: descriptions, chips, captions, column
  /// headers, numbers inside bars.
  static const TextStyle small = TextStyle(fontSize: 14, height: 1.1);
}
