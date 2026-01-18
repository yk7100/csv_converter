import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:web/web.dart' as web;
import 'dart:js_interop';
import '../services/conversion_service.dart';

class ConversionResult extends StatelessWidget {
  const ConversionResult({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<ConversionService>();

    if (service.status == ConversionStatus.processing) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(48),
          child: Center(
            child: Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('PDFを処理中です...'),
              ],
            ),
          ),
        ),
      );
    }

    if (service.status == ConversionStatus.error) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red.shade700,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'エラーが発生しました',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.red.shade700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                service.errorMessage ?? '不明なエラー',
                style: TextStyle(color: Colors.red.shade700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => service.reset(),
                icon: const Icon(Icons.refresh),
                label: const Text('再試行'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (service.status == ConversionStatus.success && service.csvData != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green.shade700,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '変換完了',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.green.shade700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 統計情報
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      context,
                      Icons.description,
                      'ファイル名',
                      service.filename ?? '不明',
                    ),
                    _buildStatItem(
                      context,
                      Icons.table_rows,
                      '行数',
                      '${service.csvData!.length}',
                    ),
                    _buildStatItem(
                      context,
                      Icons.table_chart,
                      '列数',
                      service.csvData!.isNotEmpty
                          ? '${service.csvData!.first.length}'
                          : '0',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // プレビュー
              Text(
                'データプレビュー (最初の10行)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 400),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: DataTable(
                      columns: service.csvData!.first
                          .map((header) => DataColumn(
                                label: Text(
                                  header,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ))
                          .toList(),
                      rows: service.csvData!
                          .skip(1)
                          .take(10)
                          .map(
                            (row) => DataRow(
                              cells: row
                                  .map((cell) => DataCell(Text(cell)))
                                  .toList(),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // アクションボタン
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _downloadCsv(service),
                    icon: const Icon(Icons.download),
                    label: const Text('CSVをダウンロード'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  OutlinedButton.icon(
                    onPressed: () => service.reset(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('新しいファイルを変換'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildStatItem(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  void _downloadCsv(ConversionService service) {
    final csvBytes = service.getCsvBytes();
    if (csvBytes == null) return;

    // Uint8ListをJSArrayに変換
    final jsArray = csvBytes.toJS;
    final blob = web.Blob([jsArray].toJS);
    final url = web.URL.createObjectURL(blob);
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = url;
    anchor.download = service.getDefaultFilename();
    anchor.click();
    web.URL.revokeObjectURL(url);
  }
}
