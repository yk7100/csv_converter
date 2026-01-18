import 'package:flutter/foundation.dart';

class QcrDataProcessor {
  // 元のPythonコードのignore_keywordsに合わせる
  static const List<String> ignoreKeywords = [
    'ＱＣＲ',
    'QCR',
    '業務日付',
    '作業者',
    '期間',
    '店舗',
    '←',
    '→',
    '実   績',
    '標   準',
    '差',
    '原価',
    '売価',
    '売上数',
    '商品名',
    '商品ｺｰﾄﾞ',
    '月曜日',
    '火曜日',
    '水曜日',
    '木曜日',
    '金曜日',
    '土曜日',
    '日曜日',
  ];

  static const List<String> header = [
    '商品コード',
    '商品名',
    '売価',
    '売上数',
    '原価_実績',
    '原価率_実績',
    '原価金額_実績',
    '原価_標準',
    '原価率_標準',
    '原価金額_標準',
    '原価差',
    '金額差'
  ];

  String lastCode = '';

  List<List<String>> processLines(List<List<String>> lines) {
    final rows = <List<String>>[header];
    lastCode = '';

    for (final rowTexts in lines) {
      if (rowTexts.isEmpty) continue;

      final joinedText = rowTexts.join('');
      
      // 無視するキーワードを含む行をスキップ
      if (_shouldIgnoreLine(joinedText)) continue;
      
      // 日付と時刻を含む行をスキップ（例: 24/10/01 12:34）
      if (RegExp(r'\d{2}/\d{2}/\d{2}').hasMatch(joinedText) && 
          joinedText.contains(':')) {
        continue;
      }
      
      // 数字が全く含まれない行をスキップ
      if (!rowTexts.any((t) => RegExp(r'\d').hasMatch(t))) {
        continue;
      }
      
      // 要素数が3未満の行は特別処理
      if (rowTexts.length < 3) {
        // 商品コードだけの行（3〜5桁の数字）の場合のみ保持
        if (rowTexts.length == 1 && _isProductCode(rowTexts[0])) {
          lastCode = rowTexts[0];
          continue;
        } else {
          // それ以外はスキップ
          continue;
        }
      }

      final firstText = rowTexts[0];

      // 先頭が商品コード（3〜5桁の数字）の場合
      if (_isProductCode(firstText)) {
        lastCode = firstText;
        // 要素数が6以上ならデータ行として追加
        if (rowTexts.length > 5) {
          rows.add(rowTexts);
        }
        continue;
      } else {
        // 先頭が商品コードでない場合、直前のコードを先頭に挿入
        if (lastCode.isNotEmpty) {
          final newRow = [lastCode, ...rowTexts];
          rows.add(newRow);
        }
      }
    }

    if (kDebugMode) {
      debugPrint('処理結果: ${rows.length}行のデータ');
    }

    return rows;
  }

  bool _shouldIgnoreLine(String text) {
    return ignoreKeywords.any((keyword) => text.contains(keyword));
  }

  bool _isProductCode(String text) {
    return RegExp(r'^\d{3,5}$').hasMatch(text);
  }

  void reset() {
    lastCode = '';
  }
}
