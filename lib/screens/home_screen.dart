import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/conversion_service.dart';
import '../widgets/file_upload_area.dart';
import '../widgets/parameter_settings.dart';
import '../widgets/conversion_result.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QCR PDF→CSV変換ツール'),
        centerTitle: true,
        elevation: 2,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1200),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 説明カード
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '使い方',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            '1. PDFファイルをアップロードしてください\n'
                            '2. 必要に応じてパラメータを調整してください\n'
                            '3. 変換結果をプレビューし、CSVファイルをダウンロードできます',
                            style: TextStyle(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ファイルアップロードエリア
                  const FileUploadArea(),
                  const SizedBox(height: 24),

                  // パラメータ設定
                  Consumer<ConversionService>(
                    builder: (context, service, child) {
                      if (service.status == ConversionStatus.idle) {
                        return const ParameterSettings();
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  // 変換結果
                  Consumer<ConversionService>(
                    builder: (context, service, child) {
                      if (service.status != ConversionStatus.idle) {
                        return const ConversionResult();
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
