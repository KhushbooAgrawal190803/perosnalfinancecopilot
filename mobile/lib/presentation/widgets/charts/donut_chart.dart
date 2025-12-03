import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';

class DonutChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const DonutChartWidget({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final chartData = data.map((item) {
      return ChartData(
        item['category'] as String,
        item['amount'] as double,
        item['color'] as Color,
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 180,
              child: SfCircularChart(
                legend: Legend(
                  isVisible: true,
                  position: LegendPosition.bottom,
                  textStyle: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                series: <PieSeries<ChartData, String>>[
                  PieSeries<ChartData, String>(
                    dataSource: chartData,
                    xValueMapper: (ChartData data, _) => data.x,
                    yValueMapper: (ChartData data, _) => data.y,
                    pointColorMapper: (ChartData data, _) => data.color,
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: false,
                    ),
                    innerRadius: '60%',
                    animationDuration: 1000,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _buildLegend(chartData),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(List<ChartData> chartData) {
    final total = chartData.fold<double>(0, (sum, item) => sum + item.y);

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: chartData.map((item) {
        final percentage = (item.y / total * 100).toStringAsFixed(1);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: item.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '${item.x}: $percentage%',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}

class ChartData {
  final String x;
  final double y;
  final Color color;

  ChartData(this.x, this.y, this.color);
}

