import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfWord {
  final double x0;
  final double top;
  final double x1;
  final double bottom;
  final String text;

  PdfWord({
    required this.x0,
    required this.top,
    required this.x1,
    required this.bottom,
    required this.text,
  });

  @override
  String toString() => 'PdfWord(text: $text, x0: $x0, top: $top, x1: $x1, bottom: $bottom)';
}

class PdfProcessor {
  final double yTolerance;
  final double xTolerance;

  PdfProcessor({
    this.yTolerance = 5.0,
    this.xTolerance = 3.0,
  });

  Future<List<PdfWord>> extractWordsFromPdf(Uint8List pdfBytes) async {
    try {
      final document = PdfDocument(inputBytes: pdfBytes);
      final allWords = <PdfWord>[];

      for (int i = 0; i < document.pages.count; i++) {
        // ページからテキストライン（座標情報付き）を抽出
        final textLineCollection = PdfTextExtractor(document).extractTextLines(
          startPageIndex: i,
          endPageIndex: i,
        );

        // 各テキストラインを単語に分割
        for (final line in textLineCollection) {
          final bounds = line.bounds;
          final text = line.text;
          
          if (text.trim().isEmpty) continue;
          
          // テキストを単語に分割（空白、タブ、全角スペースで分割）
          final words = text.split(RegExp(r'[\s\u3000]+'));
          final nonEmptyWords = words.where((w) => w.isNotEmpty).toList();
          
          if (nonEmptyWords.isEmpty) continue;
          
          // 各単語の位置を推定
          // 行の幅を単語数で割って、各単語の位置を計算
          final totalWidth = bounds.width;
          
          // 文字数に基づいて幅を推定
          final totalChars = nonEmptyWords.map((w) => w.length).reduce((a, b) => a + b);
          var currentX = bounds.left;
          
          for (final word in nonEmptyWords) {
            final wordWidth = (word.length / totalChars) * totalWidth;
            
            allWords.add(PdfWord(
              x0: currentX,
              top: bounds.top,
              x1: currentX + wordWidth,
              bottom: bounds.bottom,
              text: word,
            ));
            
            currentX += wordWidth;
          }
        }
      }

      document.dispose();
      
      if (kDebugMode) {
        debugPrint('抽出された単語数: ${allWords.length}');
        if (allWords.isNotEmpty) {
          debugPrint('最初の5単語: ${allWords.take(5).map((w) => w.text).join(", ")}');
        }
      }
      
      return allWords;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('PDF処理エラー: $e');
      }
      rethrow;
    }
  }

  List<List<PdfWord>> groupWordsIntoLines(List<PdfWord> words) {
    if (words.isEmpty) return [];

    // top座標順、次にx0座標順に並べ替え（元のPythonコードと同じ）
    final sortedWords = List<PdfWord>.from(words);
    sortedWords.sort((a, b) {
      final yCompare = a.top.compareTo(b.top);
      if (yCompare != 0) return yCompare;
      return a.x0.compareTo(b.x0);
    });

    // 行ごとにグルーピング
    final lines = <List<PdfWord>>[];
    var currentLine = <PdfWord>[sortedWords[0]];
    var lastY = sortedWords[0].top;

    for (int i = 1; i < sortedWords.length; i++) {
      final word = sortedWords[i];
      // Y座標の差がyTolerance以内なら同じ行
      if ((word.top - lastY).abs() < yTolerance) {
        currentLine.add(word);
      } else {
        lines.add(currentLine);
        currentLine = [word];
        lastY = word.top;
      }
    }
    lines.add(currentLine);

    if (kDebugMode) {
      debugPrint('グルーピングされた行数: ${lines.length}');
    }

    return lines;
  }

  List<String> mergeWordsInLine(List<PdfWord> line) {
    if (line.isEmpty) return [];

    // X座標順にソート
    final sortedLine = List<PdfWord>.from(line);
    sortedLine.sort((a, b) => a.x0.compareTo(b.x0));

    // 元のPythonコードでは単語をそのまま配列に入れているので、
    // ここでも基本的には各単語を個別の要素として扱う
    final items = sortedLine.map((w) => w.text).toList();

    return items;
  }
}
