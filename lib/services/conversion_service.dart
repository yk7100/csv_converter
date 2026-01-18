import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'pdf_processor.dart';
import 'qcr_data_processor.dart';
import 'csv_generator.dart';

enum ConversionStatus {
  idle,
  processing,
  success,
  error,
}

class ConversionService with ChangeNotifier {
  ConversionStatus _status = ConversionStatus.idle;
  String? _errorMessage;
  List<List<String>>? _csvData;
  String? _filename;
  double _progress = 0.0;

  // パラメータ
  double _yTolerance = 5.0;
  double _xTolerance = 15.0;

  ConversionStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<List<String>>? get csvData => _csvData;
  String? get filename => _filename;
  double get progress => _progress;
  double get yTolerance => _yTolerance;
  double get xTolerance => _xTolerance;

  void setYTolerance(double value) {
    _yTolerance = value;
    notifyListeners();
  }

  void setXTolerance(double value) {
    _xTolerance = value;
    notifyListeners();
  }

  Future<void> pickAndConvertPdf() async {
    try {
      _status = ConversionStatus.processing;
      _progress = 0.0;
      _errorMessage = null;
      _csvData = null;
      notifyListeners();

      // ファイルピッカーを開く
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        _status = ConversionStatus.idle;
        notifyListeners();
        return;
      }

      final file = result.files.first;
      if (file.bytes == null) {
        throw Exception('ファイルの読み込みに失敗しました');
      }

      _filename = file.name;
      _progress = 0.2;
      notifyListeners();

      await _convertPdfToCSV(file.bytes!);
    } catch (e) {
      _status = ConversionStatus.error;
      _errorMessage = e.toString();
      if (kDebugMode) {
        debugPrint('変換エラー: $e');
      }
      notifyListeners();
    }
  }

  Future<void> _convertPdfToCSV(Uint8List pdfBytes) async {
    try {
      // PDF処理
      final pdfProcessor = PdfProcessor(
        yTolerance: _yTolerance,
        xTolerance: _xTolerance,
      );

      _progress = 0.3;
      notifyListeners();

      final words = await pdfProcessor.extractWordsFromPdf(pdfBytes);
      
      _progress = 0.5;
      notifyListeners();

      final lines = pdfProcessor.groupWordsIntoLines(words);
      
      _progress = 0.6;
      notifyListeners();

      // 各行を文字列のリストに変換
      final textLines = lines.map((line) {
        return pdfProcessor.mergeWordsInLine(line);
      }).toList();

      _progress = 0.7;
      notifyListeners();

      // データ処理
      final dataProcessor = QcrDataProcessor();
      _csvData = dataProcessor.processLines(textLines);

      _progress = 0.9;
      notifyListeners();

      _status = ConversionStatus.success;
      _progress = 1.0;
      notifyListeners();
    } catch (e) {
      _status = ConversionStatus.error;
      _errorMessage = 'PDF変換中にエラーが発生しました: $e';
      if (kDebugMode) {
        debugPrint('PDF変換エラー: $e');
      }
      notifyListeners();
      rethrow;
    }
  }

  Uint8List? getCsvBytes() {
    if (_csvData == null) return null;
    return CsvGenerator.generateCsvBytes(_csvData!);
  }

  String getDefaultFilename() {
    return CsvGenerator.generateFilename();
  }

  void reset() {
    _status = ConversionStatus.idle;
    _errorMessage = null;
    _csvData = null;
    _filename = null;
    _progress = 0.0;
    notifyListeners();
  }
}
