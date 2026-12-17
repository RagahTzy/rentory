import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Teks yang barisnya terputus DI TENGAH KATA (mis. "Pendapata|n").
///
/// Flutter memotong kata per huruf jika satu kata lebih lebar dari kotaknya.
/// Ini tidak memunculkan error/overflow, jadi dicek manual: setiap paragraf
/// yang boleh multi-baris di-layout ulang dengan lebar yang sama, lalu tiap
/// akhir baris dicek: huruf ketemu huruf = kata terpotong.
List<String> midWordBreaks(WidgetTester tester) {
  final problems = <String>[];

  void visit(RenderObject o) {
    if (o is RenderParagraph && o.hasSize && o.maxLines == null) {
      final text = o.text.toPlainText(includeSemanticsLabels: false);
      final maxWidth = o.constraints.maxWidth;
      if (text.trim().isNotEmpty && maxWidth.isFinite) {
        final painter = TextPainter(
          text: o.text,
          textDirection: o.textDirection,
          textScaler: o.textScaler,
          locale: o.locale,
        )..layout(maxWidth: maxWidth);

        var top = 0.0;
        for (final line in painter.computeLineMetrics()) {
          final mid = Offset(painter.width, top + line.height / 2);
          final end = painter.getLineBoundary(painter.getPositionForOffset(mid)).end;
          top += line.height;
          if (end <= 0 || end >= text.length) continue;
          final before = text[end - 1];
          final after = text[end];
          if (_isWordChar(before) && _isWordChar(after)) {
            problems.add('"$text" terpotong setelah "${text.substring(0, end).split(RegExp(r'\s')).last}" '
                '(lebar ${maxWidth.toStringAsFixed(0)} dp)');
            break;
          }
        }
        painter.dispose();
      }
    }
    o.visitChildren(visit);
  }

  for (final view in tester.binding.renderViews) {
    visit(view);
  }
  return problems;
}

bool _isWordChar(String c) => RegExp(r'[0-9A-Za-zÀ-ÿ]').hasMatch(c);
