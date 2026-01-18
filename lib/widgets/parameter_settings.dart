import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/conversion_service.dart';

class ParameterSettings extends StatelessWidget {
  const ParameterSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<ConversionService>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.settings,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'パラメータ設定',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Y許容値設定
            _buildSliderSetting(
              context: context,
              title: 'Y座標の許容値',
              description: '同じ行とみなすY座標の誤差（ピクセル）',
              value: service.yTolerance,
              min: 1.0,
              max: 20.0,
              divisions: 19,
              onChanged: (value) => service.setYTolerance(value),
            ),
            const SizedBox(height: 24),
            
            // X許容値設定
            _buildSliderSetting(
              context: context,
              title: 'X座標の許容値',
              description: '同じ列（単語）とみなすX座標の距離（ピクセル）',
              value: service.xTolerance,
              min: 5.0,
              max: 30.0,
              divisions: 25,
              onChanged: (value) => service.setXTolerance(value),
            ),
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: Colors.blue.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ヒント: 行がずれる場合はY座標の許容値を調整、'
                      '商品名が分割される場合はX座標の許容値を調整してください',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderSetting({
    required BuildContext context,
    required String title,
    required String description,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                value.toStringAsFixed(1),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: value.toStringAsFixed(1),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
