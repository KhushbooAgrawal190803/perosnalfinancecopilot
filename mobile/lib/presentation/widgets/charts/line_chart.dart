import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';

class LineChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const LineChartWidget({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final chartData = data.map((item) {
      return ChartDataPoint(
        item['date'] as DateTime,
        item['amount'] as double,
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SfCartesianChart(
          primaryXAxis: DateTimeAxis(
            dateFormat: DateFormat('MMM dd'),
            intervalType: DateTimeIntervalType.days,
            interval: 5,
            labelStyle: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
            ),
            majorGridLines: const MajorGridLines(
              color: AppTheme.divider,
            ),
          ),
          primaryYAxis: NumericAxis(
            labelFormat: '\${value}',
            labelStyle: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
            ),
            majorGridLines: const MajorGridLines(
              color: AppTheme.divider,
            ),
          ),
          series: <ChartSeries<ChartDataPoint, DateTime>>[
            LineSeries<ChartDataPoint, DateTime>(
              dataSource: chartData,
              xValueMapper: (ChartDataPoint data, _) => data.x,
              yValueMapper: (ChartDataPoint data, _) => data.y,
              color: AppTheme.accent,
              width: 2,
              markerSettings: const MarkerSettings(
                isVisible: true,
                height: 4,
                width: 4,
                color: AppTheme.accent,
              ),
              animationDuration: 1000,
            ),
          ],
        ),
      ),
    );
  }
}

class ChartDataPoint {
  final DateTime x;
  final double y;

  ChartDataPoint(this.x, this.y);
}

