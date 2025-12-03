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

    // If no data, show a message
    if (chartData.isEmpty) {
      return Card(
        child: Container(
          height: 200,
          alignment: Alignment.center,
          child: const Text(
            'No spending data for this month',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 160,
              child: SfCircularChart(
                legend: const Legend(
                  isVisible: false, // Hide built-in legend to save space
                ),
                series: <DoughnutSeries<ChartData, String>>[
                  DoughnutSeries<ChartData, String>(
                    dataSource: chartData,
                    xValueMapper: (ChartData data, _) => data.x,
                    yValueMapper: (ChartData data, _) => data.y,
                    pointColorMapper: (ChartData data, _) => data.color,
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: false,
                    ),
                    radius: '85%',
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

    // Limit to top 6 categories to avoid overflow
    final displayData = chartData.length > 6 ? chartData.take(6).toList() : chartData;

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      alignment: WrapAlignment.center,
      children: displayData.map((item) {
        final percentage = (item.y / total * 100).toStringAsFixed(0);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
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
                  fontSize: 10,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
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

