import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';

class LineChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final String? currencySymbol;

  const LineChartWidget({
    super.key,
    required this.data,
    this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final chartData = data.map((item) {
      return ChartDataPoint(
        item['date'] as DateTime,
        item['amount'] as double,
      );
    }).toList();

    // Show empty state if no data
    if (chartData.isEmpty || chartData.every((d) => d.y == 0)) {
      return Card(
        child: Container(
          height: 180,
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
        child: SfCartesianChart(
          primaryXAxis: DateTimeAxis(
            dateFormat: DateFormat('MMM dd'),
            intervalType: DateTimeIntervalType.days,
            interval: 5,
            labelStyle: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 9,
            ),
            majorGridLines: const MajorGridLines(
              color: AppTheme.divider,
            ),
          ),
          primaryYAxis: NumericAxis(
            labelFormat: '${currencySymbol ?? '\$'}{value}',
            labelStyle: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 9,
            ),
            majorGridLines: const MajorGridLines(
              color: AppTheme.divider,
            ),
          ),
          series: <CartesianSeries<ChartDataPoint, DateTime>>[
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

