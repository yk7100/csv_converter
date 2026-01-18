import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/conversion_service.dart';

class FileUploadArea extends StatefulWidget {
  const FileUploadArea({super.key});

  @override
  State<FileUploadArea> createState() => _FileUploadAreaState();
}

class _FileUploadAreaState extends State<FileUploadArea> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final service = context.watch<ConversionService>();
    final isProcessing = service.status == ConversionStatus.processing;

    return Card(
      elevation: _isHovering ? 8 : 2,
      child: InkWell(
        onTap: isProcessing ? null : () => service.pickAndConvertPdf(),
        onHover: (hovering) {
          setState(() {
            _isHovering = hovering;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(48),
          decoration: BoxDecoration(
            border: Border.all(
              color: _isHovering
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade300,
              width: 2,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isProcessing ? Icons.hourglass_empty : Icons.upload_file,
                size: 64,
                color: isProcessing
                    ? Colors.grey
                    : Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                isProcessing ? 'PDFを処理中...' : 'PDFファイルをアップロード',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: isProcessing ? Colors.grey : null,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                isProcessing
                    ? 'しばらくお待ちください'
                    : 'クリックしてファイルを選択',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
              ),
              if (isProcessing) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: 300,
                  child: LinearProgressIndicator(
                    value: service.progress,
                    backgroundColor: Colors.grey.shade200,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(service.progress * 100).toInt()}%',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
