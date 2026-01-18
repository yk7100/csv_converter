import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:csv/csv.dart';

class CsvGenerator {
  static String generateCsv(List<List<String>> data) {
    try {
      final converter = const ListToCsvConverter();
      return converter.convert(data);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('CSV生成エラー: $e');
      }
      rethrow;
    }
  }

  static Uint8List generateCsvBytes(List<List<String>> data) {
    final csvString = generateCsv(data);
    // UTF-8 BOM付きで出力（Excel対応）
    final bom = [0xEF, 0xBB, 0xBF];
    final csvBytes = utf8.encode(csvString);
    return Uint8List.fromList([...bom, ...csvBytes]);
  }

  static String generateFilename() {
    final now = DateTime.now();
    final timestamp = '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}';
    return 'QCR_$timestamp.csv';
  }
}
