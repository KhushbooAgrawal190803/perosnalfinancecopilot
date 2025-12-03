import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 30-day Line Chart
            Text(
              '30-Day Spending Trend',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: Card(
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
                    ),
                    primaryYAxis: NumericAxis(
                      labelFormat: '\${value}',
                      labelStyle: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                    series: <CartesianSeries>[
                      LineSeries<ChartData, DateTime>(
                        dataSource: _get30DayData(),
                        xValueMapper: (ChartData data, _) => data.date,
                        yValueMapper: (ChartData data, _) => data.amount,
                        color: AppTheme.accent,
                        width: 2,
                        markerSettings: const MarkerSettings(
                          isVisible: true,
                          height: 4,
                          width: 4,
                          color: AppTheme.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Stacked Bar Chart
            Text(
              'Category Spending (Last 3 Months)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SfCartesianChart(
                    primaryXAxis: CategoryAxis(
                      labelStyle: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                    primaryYAxis: NumericAxis(
                      labelFormat: '\${value}',
                      labelStyle: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                    series: <CartesianSeries>[
                      StackedColumnSeries<CategoryData, String>(
                        dataSource: _getCategoryData(),
                        xValueMapper: (CategoryData data, _) => data.month,
                        yValueMapper: (CategoryData data, _) => data.food,
                        name: 'Food',
                        color: AppTheme.error,
                      ),
                      StackedColumnSeries<CategoryData, String>(
                        dataSource: _getCategoryData(),
                        xValueMapper: (CategoryData data, _) => data.month,
                        yValueMapper: (CategoryData data, _) => data.transport,
                        name: 'Transport',
                        color: AppTheme.accent,
                      ),
                      StackedColumnSeries<CategoryData, String>(
                        dataSource: _getCategoryData(),
                        xValueMapper: (CategoryData data, _) => data.month,
                        yValueMapper: (CategoryData data, _) => data.shopping,
                        name: 'Shopping',
                        color: AppTheme.accentSecondary,
                      ),
                      StackedColumnSeries<CategoryData, String>(
                        dataSource: _getCategoryData(),
                        xValueMapper: (CategoryData data, _) => data.month,
                        yValueMapper: (CategoryData data, _) => data.subscriptions,
                        name: 'Subscriptions',
                        color: AppTheme.success,
                      ),
                    ],
                    legend: Legend(
                      isVisible: true,
                      position: LegendPosition.bottom,
                      textStyle: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Predictions
            Text(
              'Spending Predictions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildPredictionRow('End of Month Total', '\$4,200', '85% confidence'),
                    const Divider(),
                    _buildPredictionRow('Food Category', '\$1,100', '90% confidence'),
                    const Divider(),
                    _buildPredictionRow('Transport Category', '\$550', '75% confidence'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<ChartData> _get30DayData() {
    return List.generate(30, (index) {
      return ChartData(
        DateTime.now().subtract(Duration(days: 29 - index)),
        100.0 + (index * 10.0) + (index % 3) * 20.0,
      );
    });
  }

  List<CategoryData> _getCategoryData() {
    return [
      CategoryData('Jan', 1200, 800, 600, 200),
      CategoryData('Feb', 1100, 750, 700, 200),
      CategoryData('Mar', 1300, 850, 650, 200),
    ];
  }

  Widget _buildPredictionRow(String label, String value, String confidence) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                confidence,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.accent,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class ChartData {
  final DateTime date;
  final double amount;

  ChartData(this.date, this.amount);
}

class CategoryData {
  final String month;
  final double food;
  final double transport;
  final double shopping;
  final double subscriptions;

  CategoryData(this.month, this.food, this.transport, this.shopping, this.subscriptions);
}

